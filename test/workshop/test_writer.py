import json
import sys
import unittest
from pathlib import Path
from functools import partial as bind

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
from constellation import write_scene
from constellation_clients import LauncherModel, ModelReplyError, TEXT, object_type


def scripted_model(responses):
    frames = []
    answers = iter(responses)

    def send(frame):
        frames.append(frame)
        model.receive({'modelResponse': frame['modelRequest'], 'text': next(answers)})

    model = LauncherModel(send)
    return model, frames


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

    def test_free_cast_complete_reply_needs_one_turn(self):
        free = {'prompt':'a crowd','negative':'','framing':'square',
                'characters':[{'prompt':'short hair','negative_prompt':'hat'}]}
        model, frames = scripted_model([json.dumps(free)])
        self.assertEqual(write_scene({'characters':[]}, model.ask), free)
        self.assertEqual(len(frames), 1)
