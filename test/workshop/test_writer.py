import json
import sys
import tempfile
import unittest
from pathlib import Path
from functools import partial as bind

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
from constellation import Studio, scene_request, write_scene, writer_context
from constellation_clients import LauncherModel, ModelReplyError, TEXT, object_type


def scripted_model(responses):
    frames = []
    answers = iter(responses)

    def send(frame):
        frames.append(frame)
        model.receive({'modelResponse': frame['modelRequest'], 'text': next(answers)})

    model = LauncherModel(send)
    return model, frames


class WriterPreviewTest(unittest.TestCase):
    def test_preview_only_reads_the_selected_card_and_current_draft(self):
        with tempfile.TemporaryDirectory() as folder:
            studio = Studio(Path(folder), self.fail, self.fail, self.fail)
            studio.update(phase='ready', cards=[
                dict(id='one', brief='另一张牌', characters=[]),
                dict(id='two', brief='旧委托', title='不发送的标题', materials=[{'label':'原始素材'}],
                     characters=[dict(id='private', displayName='月', prompt='silver hair'),
                                 dict(id='private2', displayName='星', prompt='braid, "blue"')])])
            saved = studio.path.read_bytes()
            body = dict(id='two', brief='  月向星招手。  ', writerPreset=dict(name='水彩', text='当前预设'))
            preview = studio.start('preview-writer', body)
            self.assertFalse(preview['reuse'])
            self.assertEqual(set(preview), {'input', 'reuse'})
            self.assertEqual(preview['input'], {'brief':'月向星招手。', 'characters':[
                {'displayName':'月', 'prompt':'silver hair'}, {'displayName':'星', 'prompt':'braid, "blue"'}]})
            free = studio.start('preview-writer', dict(body, id='one', writerPreset=dict(name='未启用预设', text='')))
            self.assertEqual(free['input'], {'brief':'月向星招手。'})
            self.assertEqual(set(free), {'input', 'reuse'})
            for bad in [dict(id='missing'), dict(brief='   ')]:
                with self.assertRaisesRegex(ValueError, '填写创作要求'):
                    studio.start('preview-writer', {**body, **bad})
            self.assertEqual(studio.path.read_bytes(), saved)
            self.assertEqual(studio.state, json.loads(saved))


class WriterRecoveryTest(unittest.TestCase):
    def test_unambiguous_replies_use_one_request_and_still_obey_the_schema(self):
        choice = object_type(B=object_type(candidate={'type':'integer','enum':[2,3,4]}))
        framing = object_type(framing={'type':'string','enum':['portrait','landscape','square']})
        for schema, text, expected in [
            (choice, '我选第 3 组。', {'B':{'candidate':3}}),
            (framing, '横图', {'framing':'landscape'}),
            (framing, '<think>other</think>\n答复如下：\n```json\n{"framing":"portrait"}\n```', {'framing':'portrait'}),
        ]:
            model, frames = scripted_model([text])
            self.assertEqual(model.ask('',{},schema), expected)
            self.assertEqual(len(frames), 1)
        for text in ['选第2组或第3组', '我选第9组', '']:
            model, _ = scripted_model([text])
            with self.assertRaises(ModelReplyError):
                model.ask('',{},choice,attempts=1)

    def test_known_roles_and_completed_fields_survive_unterminated_scene(self):
        original = 'white hair, TEXT:"star", ' + 'long ribbon, ' * 48
        cast = [{'prompt':original}, {'prompt':'cat ears, 1.2::braid::,'}]
        roles = {'Character 2': {'direction':'turning in midair, mutual#eye contact,', 'negative_prompt':'hat'},
                 'Character 1': {'direction':'jumping, mutual#eye contact,', 'negative_prompt':''}}
        complete = {'framing':'landscape', 'negative':'blurry, "logo", \\sign', 'role_details':roles}
        partial = json.dumps(complete)[:-1] + ', "prompt":"unfinished scene'
        fixed = ['2girls, treehouse,', 'eye level, afternoon light,']
        model, frames = scripted_model(['```json\n' + partial, json.dumps({'lines':fixed})])
        words = write_scene({'characters':cast}, bind(model.ask,stage='writer',model='test-channel-B'))
        self.assertTrue(all((f['stage'],f['model'])==('writer','test-channel-B') for f in frames))
        self.assertEqual(len(frames), 2)
        self.assertEqual(frames[1]['input']['本次字段'], 'prompt')
        self.assertEqual(frames[1]['input']['已完成字段'], complete)
        self.assertNotIn('characters', frames[0]['schema']['properties'])
        self.assertEqual(words['characters'], [
            dict(prompt=original+'\njumping, mutual#eye contact,', negative_prompt=''),
            dict(prompt=cast[1]['prompt']+'\nturning in midair, mutual#eye contact,', negative_prompt='hat')])
        self.assertEqual(words['negative'], complete['negative'])
        self.assertEqual(words['prompt'], '\n'.join(fixed))

    def test_incomplete_first_field_is_replaced_without_guessing(self):
        model, frames = scripted_model(['{"negative":"wat', '{"lines":[]}', '{"lines":["intact"]}'])
        result = model.ask('',{},object_type(negative=TEXT, prompt=TEXT),recover_fields=True)
        self.assertEqual(result, {'negative':'','prompt':'intact'})
        self.assertEqual([f['input'].get('本次字段') for f in frames], [None, 'negative', 'prompt'])

    def test_repeated_incomplete_field_reports_its_name(self):
        model, frames = scripted_model(['{"prompt":"a', '{"lines":["b', '{"lines":["c'])
        with self.assertRaisesRegex(ModelReplyError, '补写「prompt」.*未闭合'):
            model.ask('', {}, object_type(prompt=TEXT), recover_fields=True)
        self.assertEqual(len(frames),3)

    def test_writer_sees_named_originals_in_order_and_repair_keeps_the_same_boundary(self):
        cast = [dict(id='oc1', entryId='a', displayName='晴', prompt='1girl, braid,', owner='private'),
                dict(id='oc2', displayName='宵', prompt='1boy, glasses', preview='file.png')]
        roles = {'Character 2':dict(direction='waving', negative_prompt=''),
                 'Character 1':dict(direction='smiling', negative_prompt='')}
        model, frames = scripted_model([json.dumps(dict(framing='portrait', negative='',
            role_details=roles, prompt='artist:sample')), json.dumps({'画面正向':'street'})])
        expected = {'brief':'宵挥手，晴微笑。', 'characters':[
            {'displayName':'晴','prompt':'1girl, braid,'}, {'displayName':'宵','prompt':'1boy, glasses'}]}
        context = writer_context(expected['brief'], cast)
        result = scene_request(context, cast, model.ask, None)
        self.assertEqual(frames[0]['input'], expected)
        self.assertEqual(frames[1]['input']['委托'], expected)
        self.assertNotIn('private', str(frames))
        self.assertEqual([c['formId'] for c in result['characters']], ['a', 'oc2'])
        self.assertEqual([c['positive'] for c in result['characters']], ['smiling', 'waving'])
        self.assertEqual(result['prompt'], 'street')

    def test_empty_duplicate_array_does_not_erase_free_characters(self):
        role = {'prompt':'grey hair, silver horns', 'negative_prompt':'hat'}
        free = dict(framing='portrait', prompt='traveler', negative='', characters=[role])
        original = json.dumps(free)
        for reply in (original[:-1] + ', "characters":[]}', '{"characters":[],' + original[1:]):
            model, frames = scripted_model([reply])
            result = write_scene({'brief':'旅行者。'}, bind(model.ask,stage='writer'))
            self.assertEqual(result, free)
            self.assertEqual(len(frames), 1)
        conflict = original[:-1] + ', "characters":[{"prompt":"other","negative_prompt":""}]}'
        model, frames = scripted_model([conflict, original])
        self.assertEqual(write_scene({'brief':'旅行者。'}, bind(model.ask, stage='writer')), free)
        self.assertIn('characters 重复', frames[1]['instruction'])

    def test_free_cast_complete_reply_needs_one_turn(self):
        free = {'prompt':'a crowd','negative':'','framing':'square',
                'characters':[{'prompt':'short hair','negative_prompt':'hat'}]}
        model, frames = scripted_model([json.dumps(free)])
        self.assertEqual(write_scene(writer_context('夜市。', []), model.ask), free)
        self.assertEqual(frames[0]['input'], {'brief':'夜市。'})
        self.assertEqual(len(frames), 1)
