"""Exercise rerolls against the real sampler with a tiny local catalog."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
from constellation import engine
from idea_native import signature
from idea_store import DEFAULT_PRESETS, SCHEMA, encoded
from worker import LauncherModel, Workspace


class VariantConstraintsTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.workspace = Workspace(self.root, LauncherModel(self.fail))
        categories = [dict(id='format', name='画幅', group='visual', family='构图'),
                      dict(id='color', name='配色', group='visual', family='构图'),
                      dict(id='prop', name='道具', group='theme', family='物品')]
        rows = [dict(id='bookmark', label='书签', categoryIds=['format']),
                dict(id='poster', label='海报', categoryIds=['format']),
                dict(id='blue', label='蓝色', categoryIds=['color'])]
        rows.extend(dict(id=str(i), label=f'物件{i}', categoryIds=['prop']) for i in range(10))
        review = {m['id']: [signature(m), 'common'] for m in rows}
        (self.root/'idea-reviewed-data.json').write_bytes(encoded(dict(items=review)))
        self.settings = dict(useOC=False, count=1, mode='mixed', batchCount=1,
                             themeCount=1, visualCount=1, distinctCategories=True, categories={
                                 'format':dict(enabled=True, required=True, materialIds=['bookmark']),
                                 'color':dict(enabled=False), 'prop':dict(enabled=True)})
        self.workspace.store.commit(dict(
            schema=SCHEMA, revision=0, materials=rows, presets=DEFAULT_PRESETS, categories=categories,
            settings=self.settings, favorites=[], lastResults=[], rulePresets=[]))

    def save(self):
        store = self.workspace.store
        store.mutate('rule-preset-save', dict(revision=store.read()['revision'],
                     preset=dict(id='r', name='书签', settings=self.settings)))

    def draw(self):
        self.save()
        result = engine(self.root, dict(batches=[dict(rule='r', scope='common', size=3)],
                                        cast=[], noCast=True, records=[]))
        return result['cards'][0]

    def test_second_batch_excludes_signatures_accepted_in_the_same_request(self):
        self.settings['categories']['prop']['materialIds'] = ['0']
        self.save()
        batches = [dict(rule='r', scope=scope, size=1) for scope in ('common', 'reviewed')]
        result = engine(self.root, dict(batches=batches, cast=[], noCast=True, records=[]))
        draws = [e['count'] for e in result['events'] if e['kind'] == 'draw']
        self.assertEqual(draws, [1, 0])
        self.assertEqual(len(result['cards']), 1)

    def test_small_first_batch_and_exhausted_refill(self):
        self.settings['categories']['prop']['materialIds'] = ['0', '1']
        self.save()
        request = dict(batches=[dict(rule='r', scope='common', size=24)], cast=[], noCast=True, records=[])
        pair = engine(self.root, request)['cards']
        self.assertEqual(len(pair), 2)
        remaining = engine(self.root, dict(request, seen=[pair[0]['signature']]))['cards']
        self.assertEqual([c['signature'] for c in remaining], [pair[1]['signature']])
        exhausted = engine(self.root, dict(request, seen=[v['signature'] for v in pair]))
        self.assertEqual(exhausted['cards'], [])
        self.settings['categories']['prop']['materialIds'] = ['0']
        self.save()
        self.assertEqual(len(engine(self.root, request)['cards']), 1)
        self.settings['categories']['prop']['materialIds'] = ['missing']
        self.save()
        self.assertIn('error', engine(self.root, request))

    def test_rule_ranges_share_the_real_scope_limits_and_active_categories(self):
        self.settings['categories']['color']['enabled'] = True  # Mandatory format fills the visual quota.
        self.settings['categories']['prop'].update(required=True, materialIds=['1', '3', '5', '7', '9'])
        self.save()
        data = self.workspace.store.read()
        review = {m['id']:[signature(m), 'reviewed' if m['id']=='9' else 'common'] for m in data['materials']}
        (self.root/'idea-reviewed-data.json').write_bytes(encoded(dict(items=review)))
        batches = [dict(rule='r', scope=s, size=2) for s in ('common','reviewed','reviewed')]
        result = engine(self.root, dict(batches=batches, cast=[], noCast=True, records=[], note='物件9'))
        self.assertEqual(result['ranges'], {
            'r:common':['固定画幅「书签」','必抽道具4项'],
            'r:reviewed':['必抽道具5项（含物件9）','固定画幅「书签」'],
        })
        base = result['cards'][0]
        refill = engine(self.root, dict(base=base, mode='redraw', locks=[], associate=False,
                                        seen=[base['signature']], cast=[], noCast=True, records=[]))
        self.assertEqual(refill['ranges'], {'r:common':result['ranges']['r:common']})

    def test_family_requirement_and_fixed_categories_survive_range_summary(self):
        self.settings['families'] = {'物品':dict(required=True)}
        self.settings['direction'] = '把物件7放在桌沿。'
        self.save()
        result = engine(self.root, dict(batches=[dict(rule='r', scope='common', size=2)],
                                        cast=[], noCast=True, records=[]))
        summary = result['ranges']['r:common']
        self.assertIn('大类物品至少一项（道具）', summary)
        self.assertIn('固定画幅「书签」', summary)
        self.assertIn('道具10项（含物件7）', summary)

    def variants(self, base, mode='redraw', locks=()):
        result = engine(self.root, dict(base=base, mode=mode, locks=locks, associate=False,
                                        seen=[base['signature']], cast=[], noCast=True, records=[]))
        self.assertGreater(len(result['variants']), 1, result['events'])
        return [v['card']['tokens'] for v in result['variants'][1:]]

    def test_redraw_and_fresh_replace_props_while_keeping_only_allowed_format(self):
        base = self.draw()
        original = {t['id'] for t in base['card']['tokens']}
        for mode in ('redraw', 'fresh'):
            for tokens in self.variants(base, mode):
                self.assertEqual(original.intersection(t['id'] for t in tokens), {'bookmark'})
                self.assertFalse(any(t['locked'] for t in tokens))

    def test_required_category_with_alternatives_changes_material(self):
        del self.settings['categories']['format']['materialIds']
        base = self.draw()
        original = {t['id'] for t in base['card']['tokens']}
        for tokens in self.variants(base):
            self.assertTrue(original.isdisjoint(t['id'] for t in tokens))

    def test_fixed_count_and_required_family_with_one_possible_material(self):
        self.settings['categories']['format']['required'] = False
        self.settings.update(mode='category')
        self.variants(self.draw())
        self.settings.update(mode='mixed', families={'构图': dict(required=True)})
        self.variants(self.draw())

    def test_optional_singleton_can_change_and_explicit_lock_stays(self):
        base = self.draw()
        self.settings['categories']['format']['required'] = False
        self.settings['categories']['color']['enabled'] = True
        self.save()
        prop = next(t['id'] for t in base['card']['tokens'] if t['categoryId'] == 'prop')
        for tokens in self.variants(base, locks=[prop]):
            self.assertEqual({t['id'] for t in tokens}, {prop, 'blue'})
            self.assertEqual([t['id'] for t in tokens if t['locked']], [prop])

    def test_manual_reroll_keeps_required_format(self):
        card = self.workspace.manual('deal', dict(revision=1))['cards'][0]
        rerolled = self.workspace.manual('reroll', dict(revision=2, id=card['id']))['cards'][0]
        self.assertIn('bookmark', [t['id'] for t in rerolled['tokens']])
        self.assertEqual(len(rerolled['tokens']), 2)
