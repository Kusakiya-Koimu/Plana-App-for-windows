"""Star casting against the packaged library. Stop just before any model call."""
from collections import Counter
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
import constellation as cs
from idea_store import IdeaStore
from migrate import migrate


class InitialPool(Exception):
    pass


class StarCastingTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        cls.root = Path(temp.name) / 'workshop'
        migrate(cls.root, builtin=True)
        cls.roles = [
            dict(id=str(i), name=name, tags=['OC', name],
                 content=('1girl' if i < 4 else '1boy') + ', green eyes')
            for i, name in enumerate('甲乙丙丁戊己')
        ]
        cls.roles += [dict(cls.roles[0], id=f'form{i}', name=f'甲（衣装{i}）') for i in range(8)]
        cls.options = dict(preset='recommended-open-everyday', scope='', note='',
                           cast=[], noCast=False, randomCast=True, randomCount=1, randomGirls=False)

    def pool(self, **changes):
        options = {**self.options, **changes}
        with self.assertRaises(InitialPool) as caught:
            cs.plan(self.root, options, lambda _: None, lambda _: None, self.stop, self.roles)
        return caught.exception.args[0]

    @staticmethod
    def stop(instruction, data, schema, **kwargs):
        raise InitialPool(data)

    def groups(self, **changes):
        data = self.pool(**changes)
        names = data['角色资料']
        groups = [[names[k][0].partition('（')[0] for k in row[-1]] for row in data['候选']['共用']]
        self.assertEqual(len(groups), 24)
        self.assertTrue(all(len(g) == len(set(g)) for g in groups))
        return groups

    def test_rotation_by_identity_across_scopes_respects_preset_size_and_filter(self):
        groups = self.groups(preset='recommended-company', randomGirls=True)
        self.assertTrue(all(len(g) == 2 for g in groups))
        self.assertEqual(Counter(n for g in groups for n in g), dict.fromkeys('甲乙丙丁', 12))
        with self.assertRaisesRegex(ValueError, '只有 4 位'):
            self.pool(randomGirls=True, randomCount=5)

    def test_recast_avoids_original_and_other_cards_while_fresh_preserves_people(self):
        people = IdeaStore(self.root).ocs(self.roles)['records']
        card = dict(rule='日常动作', count=1, materials=[], characters=people[:1],
                    origin=dict(scope='common', rule=self.options['preset'], randomGirls=True))
        keep = cs.exploration_options(card, dict(mode='fresh'), self.options)
        self.assertEqual(self.groups(**keep), [['甲']] * 24)
        swap = cs.exploration_options(card, dict(mode='recast'), self.options)
        self.assertEqual(self.groups(**swap, otherCast=['乙','丙']), [['丁']] * 24)
        del card['origin']['randomGirls']
        with self.assertRaisesRegex(ValueError, '随机出场'):
            cs.exploration_options(card, dict(mode='recast'), self.options)

    def test_small_roster_reuses_only_the_minimum_and_never_claims_a_fake_swap(self):
        groups = self.groups(randomGirls=True, randomCount=3, swapCast=list('甲乙丙'))
        self.assertTrue(all('丁' in g and len(g) == 3 for g in groups))
        with self.assertRaisesRegex(ValueError, '没有其他可换'):
            self.pool(randomGirls=True, randomCount=4, swapCast=list('甲乙丙丁'))

    def test_design_is_explicit_and_never_uses_saved_oc_forms(self):
        for mode in [dict(cast=['0'], randomCast=False), dict(randomCount=3)]:
            data = self.pool(preset=cs.DESIGN_RULE, **mode)
            self.assertNotIn('角色资料', data)
            self.assertNotIn('角色编号', data['每组各栏'])
            self.assertEqual({c['出镜人数'] for c in data['抽取配置'].values()}, {1})
            self.assertTrue(all(any('外观' in t or '外形' in t for t in row[2])
                                for row in data['候选']['共用']))
        data = self.pool(preset='', note='原创角色设计')
        self.assertNotIn('人物 · 原创角色设计', [c['预设'] for c in data['抽取配置'].values()])
        self.assertNotIn('角色资料', self.pool(noCast=True, randomCast=False))
