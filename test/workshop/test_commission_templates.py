import json
from pathlib import Path
import subprocess
import tempfile
import sys
import unittest

WORKSHOP = Path(__file__).resolve().parents[2] / 'windows/workshop'
sys.path.insert(0, str(WORKSHOP))
from idea_store import DEFAULT_PRESETS, IdeaStore, validate_preset


class CommissionTemplatesTest(unittest.TestCase):
    def test_assistant_uses_ordered_names_without_changing_materials_or_saved_copy(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            catalog = 'idea-catalog-' + '0' * 20 + '.json'
            (root/catalog).write_text('[]', 'utf8')
            (root/'idea-reviewed-data.json').write_text('{}', 'utf8')
            roles = [dict(name='小雨', displayName='小雨（春装）', prompt='1girl, solo, sky blue eyes\nwhite hat'),
                     dict(name='夏', displayName='夏', prompt='black hair, green eyes')]
            token = dict(id='rain', group='theme', label='小雨天', names={'zh':'小雨天', 'en':'light rain'})
            card = dict(id='a', count=2, useOC=True, characters=roles, tokens=[token], note='保留 green eyes 这个词')
            plain = dict(id='b', count=1, useOC=False, characters=[], tokens=[token])
            presets = DEFAULT_PRESETS + [dict(id='user', name='自定义', template='天气 {themes}\n{note}')]
            db = dict(revision=1, catalogFile=catalog, categories=[], presets=presets,
                      settings={'presetId':'user', 'materialLanguage':'zh-en'}, lastResults=[card, plain])
            def preview(assistant, ident='a'):
                (root/'idea-library.json').write_text(json.dumps(db), 'utf8')
                body = {'revision':1, 'id':ident, 'assistant':assistant}
                out = subprocess.run(['node', str(WORKSHOP/'manual_engine.cjs'), folder],
                                     input=json.dumps({'action':'preview','body':body}),
                                     encoding='utf-8', capture_output=True, check=True)
                return json.loads(out.stdout)['data']
            for preset in ['brief', 'material-composition', 'user']:
                db['settings']['presetId'] = preset
                copied = preview(False)
                sent = preview(True)
                self.assertIn('sky blue eyes', copied)
                self.assertIn('角色 1：小雨（春装）\n角色 2：夏', sent)
                self.assertIn('保留 green eyes 这个词', sent)
                self.assertIn('light rain', sent)
                self.assertNotIn('sky blue eyes', sent)
                self.assertNotIn('black hair', sent)
            card['customBrief'] = '自定义说明\r\n' + copied.replace('\n', '\r\n') + '\r\n补充说明'
            edited = preview(True)
            self.assertIn('自定义说明', edited)
            self.assertIn('补充说明', edited)
            self.assertIn('角色 2：夏', edited)
            self.assertNotIn('white hat', edited)
            self.assertNotIn('black hair', edited)
            self.assertEqual(preview(False), card['customBrief'])
            self.assertEqual(preview(True, 'b'), preview(False, 'b'))

    def test_templates_expand_with_and_without_a_cast_and_note(self):
        presets = [validate_preset(p) for p in DEFAULT_PRESETS]
        script = """
const {exportText} = require('./idea-engine.js');
const presets = JSON.parse(require('fs').readFileSync(0, 'utf8'));
const cast = [{displayName:'阿青',prompt:'green eyes'}];
const render = (p, n, characters, note) => exportText({count:n, tokens:[{categoryId:'cosplay'}], characters}, p, note);
console.log(JSON.stringify(presets.map(p => [render(p,1,cast,'只用自然光。'), render(p,3,[],'')])));
"""
        result = subprocess.run(
            ['node', '-e', script], cwd=WORKSHOP, input=json.dumps(presets),
            encoding='utf-8', capture_output=True, check=True,
        )
        for preset, (named, unnamed) in zip(presets, json.loads(result.stdout), strict=True):
            if preset['id'] == 'material-composition':
                self.assertTrue(named.startswith('请结合以下素材自由构思插画并绘制。'))
                self.assertIn('使用角色：阿青', named)
                self.assertNotIn('使用角色', unnamed)
                self.assertIn('人数：3 人\n补充要求：无', unnamed)
                self.assertIn('角色动作放进角色框里和主提示词分开写。', named)
            else:
                self.assertIn('阿青的单人插画', named)
                self.assertIn('3 人插画', unnamed)
                self.assertNotIn('无', unnamed)
            for phrase in ('保留角色的外貌特征', '保留角色资料里的外貌和原服装', '保留指定角色的外貌和服装'):
                self.assertNotIn(phrase, unnamed)
                if phrase in preset['template']:
                    self.assertIn(phrase, named)
            self.assertNotIn('{oc:', named + unnamed)
            self.assertIn('green eyes', named)
            self.assertIn('只用自然光。', named)
            self.assertIn('保留所选 OC', named)
            self.assertIn('角色身份自由设定', unnamed)
            self.assertNotIn('OC', unnamed)
            for text in (named, unnamed):
                for forbidden in ('skill', '写词预设', '先别出图', '不要出图', '只给我提示词', '不要生成图片'):
                    self.assertNotIn(forbidden, text.lower())
                self.assertNotRegex(text, r'\{[a-z_]+\}')

    def test_oc_clause_only_applies_to_the_template(self):
        preset = validate_preset(dict(id='custom', name='自定义', template='{scene}。{oc:照原服装画。}{note}'))
        script = """
const {exportText} = require('./idea-engine.js');
const preset = JSON.parse(require('fs').readFileSync(0, 'utf8'));
const card = {count:1, tokens:[], useOC:false, characters:[{displayName:'已取消',prompt:'old'}]};
console.log(exportText(card, preset, '原文 {oc:保留}'));
"""
        result = subprocess.run(['node', '-e', script], cwd=WORKSHOP, input=json.dumps(preset),
                                encoding='utf-8', capture_output=True, check=True)
        self.assertEqual(result.stdout.strip(), '单人插画。原文 {oc:保留}')

    def test_saved_edit_only_changes_one_card_in_single_and_batch_exports(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            catalog = 'idea-catalog-' + '0' * 20 + '.json'
            (root/catalog).write_text('[]', 'utf8')
            (root/'idea-reviewed-data.json').write_text('{}', 'utf8')
            cards = [dict(id=k, count=1, useOC=False, characters=[], tokens=[]) for k in ['a', 'b']]
            db = dict(revision=1, catalogFile=catalog, categories=[], presets=DEFAULT_PRESETS,
                      settings={'presetId':'sentence'}, lastResults=cards)
            (root/'idea-library.json').write_text(json.dumps(db), 'utf8')
            store = IdeaStore(root)

            def preview(card=None):
                frame = {'action':'preview','body':{'revision':store.read()['revision'], 'id':card}}
                out = subprocess.run(['node', str(WORKSHOP/'manual_engine.cjs'), folder],
                                     input=json.dumps(frame), encoding='utf-8', capture_output=True, check=True)
                return json.loads(out.stdout)['data']

            original = preview('a')
            def save(text):
                store.mutate('card-brief', {'revision':store.read()['revision'], 'id':'a', 'brief':text})
            save('画雨后的石桥。')
            self.assertEqual(preview('a'), '画雨后的石桥。')
            self.assertEqual(preview('b'), original)
            self.assertEqual(store.read()['presets'], DEFAULT_PRESETS)
            self.assertIn('【Idea 1】\n画雨后的石桥。', preview())
            save(None)
            self.assertEqual(preview('a'), original)
