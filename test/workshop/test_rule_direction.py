"""Rule directions stay with the draw, independent of the active rule and personal brief."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
from constellation import engine
from constellation_selection import selection_view
from idea_native import signature
from idea_store import DEFAULT_PRESETS, SCHEMA, IdeaInvalid, encoded
from worker import LauncherModel, Workspace


class RuleDirectionTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.workspace = Workspace(self.root, LauncherModel(self.fail))
        rows = [dict(id=str(i), label=f'物件{i}', categoryIds=['prop']) for i in range(12)]
        review = {m['id']: [signature(m), 'common'] for m in rows}
        (self.root/'idea-reviewed-data.json').write_bytes(encoded(dict(items=review)))
        settings = dict(useOC=False, count=1, mode='mixed', themeCount=1, visualCount=0,
                        batchCount=1, categories={'prop': dict(enabled=True, required=True)})
        self.direction = '用物件的倒影暗示画外的事。'
        self.note = '请画白天。'
        self.workspace.store.commit(dict(
            schema=SCHEMA, revision=0, materials=rows, presets=DEFAULT_PRESETS,
            categories=[dict(id='prop', name='道具', group='theme'),
                        dict(id='other', name='其他', group='theme')],
            settings=dict(settings, note=self.note), favorites=[], lastResults=[],
            rulePresets=[dict(id='r', name='倒影', settings=dict(settings, direction=self.direction)),
                         dict(id='old', name='旧规则', settings=settings)]))

    def call(self, path, **body):
        revision = self.workspace.store.read()['revision']
        return self.workspace.dispatch(dict(path=path, body=dict(revision=revision, **body)))

    def test_draw_snapshot_custom_brief_and_reroll(self):
        self.call('manual/rule', rule='r')
        card = self.call('manual/deal')['cards'][0]
        self.assertEqual(card['direction'], self.direction)
        self.assertEqual(card['note'], self.note)
        self.call('manual/rule', rule='old')
        preview = self.call('manual/preview', id=card['id'])
        self.assertEqual(preview.count(self.direction), 1)
        self.assertNotIn('创作思路（可选，以用户要求为准）', preview)
        self.assertTrue(preview.endswith('\n\n' + self.direction))
        self.assertIn(self.note, preview)
        self.call('ideas/card-brief', id=card['id'], brief='我的委托')
        self.assertEqual(self.call('manual/preview', id=card['id']), '我的委托')
        self.assertEqual(self.call('manual/template-text', id=card['id']), preview)
        new = self.call('manual/reroll', id=card['id'])['cards'][0]
        self.assertFalse(new['direction'])
        self.assertEqual(new['note'], self.note)
        self.assertNotIn(self.direction, self.call('manual/preview', id=new['id']))

    def test_clearing_or_changing_rule_drops_only_the_active_direction(self):
        for change in (dict(rulePresetId=''), dict(rulePresetId='@general/a'), dict(themeCount=2)):
            self.call('manual/rule', rule='r')
            saved = self.call('manual/settings', settings=dict(note='天光', batchCount=2, count=2, varyBatch=True))['settings']
            self.assertEqual(saved['direction'], self.direction)
            changed = self.call('manual/settings', settings={**saved, **change})['settings']
            self.assertFalse(changed['direction'])
            self.assertEqual(changed['note'], '天光')
        self.call('manual/rule', rule='r')
        self.call('ideas/rule-preset-delete', id='r')
        self.assertFalse(self.call('manual/state')['settings']['direction'])

    def test_save_and_restore(self):
        settings = self.call('manual/rule', rule='r')['settings']
        self.call('manual/deal')
        self.call('ideas/rule-preset-save', preset=dict(id='copy', name='另存', settings=settings))
        backup = self.workspace.store.read()
        restored = self.call('ideas/import', mode='restore', payload=backup)
        saved = restored['rulePresets'][-1]['settings']
        self.assertEqual(saved['direction'], self.direction)
        self.assertNotIn('note', saved)
        self.assertEqual(restored['lastResults'][0]['direction'], self.direction)
        for direction in (42, '光'*161):
            with self.assertRaises(IdeaInvalid):
                self.call('ideas/rule-preset-save', preset=dict(name='错误', settings=dict(direction=direction)))

    def test_editing_active_rule_updates_candidates_but_not_existing_cards(self):
        self.call('manual/rule', rule='r')
        previous = self.call('manual/deal')['cards']
        self.call('manual/settings', settings=dict(count=2, materialScope='reviewed'))
        preset = self.workspace.store.read()['rulePresets'][0]
        preset['settings']['categories']['prop']['materialIds'] = ['3']
        preset['settings']['direction'] = '用物件投下的影子构图。'
        self.call('ideas/rule-preset-save', preset=preset)
        view = self.call('manual/state')
        self.assertEqual(view['cards'], previous)
        self.assertEqual(view['settings']['direction'], preset['settings']['direction'])
        self.assertEqual(view['settings']['count'], 2)
        self.assertEqual(view['settings']['materialScope'], 'reviewed')
        self.assertFalse(view['settings']['categories']['other']['enabled'])
        self.assertEqual(view['eligible'], 1)
        self.assertEqual(view['limits'], {'prop':['物件3']})
        self.assertEqual(self.call('manual/deal')['cards'][0]['tokens'][0]['id'], '3')

    def test_editing_only_direction_preserves_manual_overrides(self):
        preset = self.workspace.store.read()['rulePresets'][0]
        preset['settings']['materialScope'] = 'common'
        self.call('ideas/rule-preset-save', preset=preset)
        self.call('manual/rule', rule='r')
        manual = self.call('manual/settings', settings=dict(
            materialScope='reviewed', count=2, batchCount=4, varyBatch=True, note='保留我的构图'))['settings']
        preset['settings']['direction'] = '让影子刚好穿过桌角。'
        self.call('ideas/rule-preset-save', preset=preset)
        self.assertEqual(self.workspace.store.read()['settings']['direction'], preset['settings']['direction'])
        self.assertEqual(self.call('manual/state')['settings'],
                         dict(manual, direction=preset['settings']['direction']))

    def test_editing_other_rule_leaves_active_settings_unchanged(self):
        manual = self.call('manual/rule', rule='r')['settings']
        other = self.workspace.store.read()['rulePresets'][1]
        other['settings']['categories']['prop']['materialIds'] = ['2']
        other['settings']['direction'] = '换个角度。'
        self.call('ideas/rule-preset-save', preset=other)
        self.assertEqual(self.call('manual/state')['settings'], manual)

    def test_constellation_receives_suggestion_separately_from_required_material(self):
        self.call('manual/rule', rule='r')
        for rule in ('r', 'old'):
            result = engine(self.root, dict(batches=[dict(rule=rule, scope='common', size=5)],
                                            cast=[], noCast=True, records=[]))
            groups = result['cards']
            self.assertTrue(all(v['card']['tokens'][0]['requiredBy'] for v in groups))
            request = selection_view({'A':groups}, dict(note=self.note, cast=[]), {rule:rule})
            self.assertEqual(request['用户要求'], self.note)
            self.assertEqual(request.get('各配置的预设参考', {}),
                             {1:self.direction} if rule == 'r' else {})

    def test_same_material_can_serve_two_different_rules_but_not_repeat_across_scopes(self):
        data = self.workspace.store.read()
        for rule in data['rulePresets']:
            rule['settings']['categories']['prop']['materialIds'] = ['0']
        self.workspace.store.commit(data, False)
        batches = [dict(rule=r, scope=s, size=2) for r in ('r','old') for s in ('common','reviewed')]
        options = dict(batches=batches, cast=[], noCast=True, records=[])
        cards = engine(self.root, options)['cards']
        self.assertEqual([c['rule'] for c in cards], ['r','old'])
        self.assertEqual([c['rule'] for c in engine(self.root, dict(options, seen=[cards[0]['signature']]))['cards']], ['old'])

    def test_changing_oc_does_not_repeat_or_mix_rule_instructions(self):
        variants = []
        for i in range(3):
            actor = dict(id=str(i), displayName=f'角色{i}', prompt='adult')
            card = dict(count=1, characters=[actor], tokens=[dict(label='信封')],
                        direction=self.direction if i < 2 else '递给画外的人。')
            variants.append(dict(card=card, rule='r' if i < 2 else 'old', scope='common', related=[]))
        data = selection_view({'共用':variants}, dict(note=''), {'r':'倒影','old':'告别'})
        self.assertEqual(data['用户要求'], '')
        self.assertEqual(data['各配置的预设参考'], {1:self.direction, 2:'递给画外的人。'})
        self.assertEqual([row[1] for row in data['候选']['共用']], [1,1,2])
        refs = [row[-1] for row in data['候选']['共用']]
        self.assertEqual(refs, [['1·角色0'],['2·角色1'],['3·角色2']])
        self.assertEqual([data['角色资料'][key][0] for key, in refs], ['角色0','角色1','角色2'])


if __name__ == '__main__':
    unittest.main()
