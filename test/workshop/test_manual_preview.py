"""Exercise the real Python/Node bridge without touching the user's library."""
from copy import deepcopy
from pathlib import Path
import json
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
from idea_native import signature
from idea_store import DEFAULT_PRESETS, IdeaInvalid, encoded, validate_material, validate_settings, validate_snapshot
from worker import LauncherModel, Workspace


class ManualPreviewTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        categories = [
            dict(id='action', name='动作', group='theme', family='人物'),
            dict(id='outfit', name='服装', group='theme', family='人物'),
            dict(id='things', name='物品', group='theme', family='道具'),
            dict(id='color', name='配色', group='visual', family='表现'),
            dict(id='format', name='画幅', group='visual', family='构图'),
            dict(id='only', name='仅查阅', group='visual', randomizable=False),
            dict(id='restricted', name='限制题材', group='theme', defaultEnabled=False),
        ]
        rows = [
            dict(id='a', label='run', aliases=['奔跑'], categoryIds=['action']),
            dict(id='b', label='牵手', minPeople=2, categoryIds=['action']),
            dict(id='c', label='典故', drawGroup='sceneMeme', categoryIds=['action']),
            dict(id='d', label='回头', categoryIds=['action']),
            dict(id='e', label='跳跃', categoryIds=['action']),
            dict(id='f', label='衬衫', categoryIds=['outfit']),
            dict(id='g', label='鲜红', categoryIds=['color']),
            dict(id='h', label='横图', categoryIds=['format']),
            dict(id='i', label='仅查阅', categoryIds=['only']),
            dict(id='shared', label='穿雨衣', categoryIds=['action','outfit']),
            dict(id='opt-in', label='测试专用', categoryIds=['restricted']),
        ] + [dict(id=f'p{i}', label=f'玩具{i}', categoryIds=['things']) for i in range(44)]
        file = 'idea-catalog-' + '0'*20 + '.json'
        self.settings = dict(
            useOC=False, count=1, themeCount=1, visualCount=1, batchCount=1, sceneMemeMode='off',
            categories={c['id']:dict(enabled=c['id'] not in ('only','things','restricted')) for c in categories},
            rulePresetId='r', mode='mixed', distinctCategories=True, materialScope='common')
        self.data = dict(revision=1, catalogFile=file, categories=categories, presets=DEFAULT_PRESETS,
                         settings=self.settings, lastResults=[], rulePresets=[])
        self.path = self.root/'idea-library.json'
        self.path.write_bytes(encoded(self.data))
        (self.root/file).write_bytes(encoded(rows))
        status = {'d':'reviewed', 'e':'archived', 'opt-in':'reviewed'}
        reviews = {m['id']:[signature(m), status.get(m['id'], 'common')] for m in rows}
        (self.root/'idea-reviewed-data.json').write_bytes(encoded(dict(items=reviews)))
        self.workspace = Workspace(self.root, LauncherModel(self.fail))

    def manual(self, action, oc_entries=None, **args):
        revision = self.workspace.store.read()['revision']
        return self.workspace.dispatch(dict(path='manual/'+action, ocEntries=oc_entries,
                                            body=dict(revision=revision, **args)))

    def test_find_active_categories_merge_memberships_and_respect_rule_limits(self):
        result = self.manual('find', activeOnly=True)
        self.assertEqual(result['total'], 5)
        by_id = {m['id']:m['categoryIds'] for m in result['rows']}
        self.assertEqual(set(by_id), {'a','shared','f','g','h'})
        self.assertEqual(by_id['shared'], ['action','outfit'])
        self.assertEqual(self.manual('find', category='things', activeOnly=True)['total'], 0)
        outfit = self.manual('find', category='outfit', q='雨')
        self.assertEqual(outfit['rows'], [dict(id='shared', label='穿雨衣', categoryIds=['outfit'])])
        self.settings['categories']['action']['materialIds'] = ['a']
        self.path.write_bytes(encoded(self.data))
        self.assertEqual(self.manual('find', activeOnly=True, q='雨')['rows'], outfit['rows'])
        self.assertEqual(self.manual('find', category='action', q='R_UN')['rows'][0]['label'], '奔跑')

    def test_find_family_before_paging_and_random_selection(self):
        family = dict(family='人物', group='theme')
        result = self.manual('find', **family)
        self.assertEqual(result['total'], 3)
        rows = {m['id']:m for m in result['rows']}
        self.assertEqual(rows['shared']['categoryIds'], ['action', 'outfit'])
        self.assertEqual(rows['a']['aliases'], ['run'])
        self.assertEqual(self.manual('find', family='人物', group='visual')['total'], 0)
        self.assertEqual(self.manual('find', **family, random=True, q='雨')['picked'], 'shared')
        page = self.manual('find', family='道具', group='theme', offset=40)
        self.assertEqual((page['total'], len(page['rows'])), (44, 4))

    def test_find_random_uses_all_filtered_results_skips_previous_and_is_read_only(self):
        before = self.path.read_bytes()
        page = self.manual('find', category='things', offset=40)
        self.assertEqual((page['total'], page['offset'], len(page['rows'])), (44, 40, 4))
        chosen = self.manual('find', category='things', q='玩具43', random=True, skip='p43')
        self.assertEqual((chosen['total'], chosen['picked'], chosen['offset']), (1, 'p43', 0))
        self.assertEqual(chosen['rows'], page['rows'][-1:])
        for skip, expected in [('a','shared'), ('shared','a')]:
            result = self.manual('find', category='action', random=True, skip=skip)
            self.assertEqual((result['total'], result['picked']), (2, expected))
        empty = self.manual('find', category='things', q='不存在', random=True)
        self.assertEqual(empty, dict(total=0, offset=0, rows=[]))
        self.assertEqual(self.path.read_bytes(), before)

    def test_random_pick_prefers_materials_not_already_on_this_card(self):
        self.data['lastResults'] = [dict(id='card', count=1, useOC=False,
            tokens=[dict(id='a', label='奔跑', group='theme', categoryId='action')])]
        self.path.write_bytes(encoded(self.data))
        result = self.manual('find', category='action', id='card', random=True)
        self.assertEqual((result['total'],result['picked']), (2,'shared'))

    def test_find_uses_card_headcount_and_hides_restricted_until_explicitly_requested(self):
        self.assertEqual(self.manual('find', category='restricted')['total'], 0)
        self.settings['materialScope'] = 'reviewed'
        self.data['lastResults'] = [dict(id='pair', count=2, useOC=False, tokens=[])]
        self.path.write_bytes(encoded(self.data))
        before = self.path.read_bytes()
        one = self.manual('find', category='action')
        pair = self.manual('find', id='pair', category='action')
        self.assertEqual({m['id'] for m in one['rows']}, {'a','d','shared'})
        self.assertEqual({m['id'] for m in pair['rows']}, {'a','b','d','shared'})
        self.assertEqual(self.manual('find', q='测试专用', random=True)['total'], 0)
        self.assertEqual(self.manual('find', category='restricted', random=True)['picked'], 'opt-in')
        self.assertEqual(self.path.read_bytes(), before)

    def test_purpose_applies_to_preview_draw_and_pins_without_replacing_review_scope(self):
        file = self.root/self.data['catalogFile']
        rows = json.loads(file.read_bytes())
        for row in rows:
            if row['id'] in ('a','d','e'):
                row['uses'] = ['随拍']
            if row['id'] == 'd':
                row['freeCastOnly'] = True
        file.write_bytes(encoded(rows))
        self.settings.update(mode='category', categories={**self.settings['categories'],
            'action':dict(enabled=True, purpose='随拍'), 'outfit':dict(enabled=False)})
        self.path.write_bytes(encoded(self.data))
        catalog = self.workspace.library.catalog()
        self.assertEqual(catalog['categories'][0]['purposes'], ['随拍'])
        self.assertEqual(self.workspace.library.search(dict(q='随拍'))['total'], 3)
        for scope, use_oc, ids in [('common',False,{'a'}), ('reviewed',False,{'a','d'}), ('reviewed',True,{'a'})]:
            settings = dict(materialScope=scope, useOC=use_oc)
            preview = self.manual('check', settings=settings)
            self.assertEqual(preview['available']['action']['count'], len(ids))
            result = self.manual('candidates', settings=settings, category='action')
            self.assertEqual({m['id'] for m in result['rows']}, ids)
        tokens = self.manual('deal')['cards'][0]['tokens']
        self.assertEqual([t['id'] for t in tokens if t['categoryId']=='action'], ['a'])
        with self.assertRaisesRegex(ValueError,'限定'):
            self.manual('pin', target='new', material=dict(id='shared', categoryId='action'))
        draft = dict(categories=dict(action=dict(enabled=True)))
        self.assertEqual(self.manual('candidates', settings=draft, category='action')['total'], 2)
        self.assertEqual(self.manual('find', category='action')['total'], 1)

    def test_reference_rules_do_not_leak_into_free_search_or_an_existing_oc_card(self):
        file = self.root/self.data['catalogFile']
        rows = json.loads(file.read_bytes())
        self.data['categories'].append(dict(id='cosplay', name='服装参考', group='theme', defaultEnabled=False))
        for row in rows:
            if row['id'] == 'f':
                row.update(categoryIds=['cosplay'], freeCastOnly=True)
                self.settings['materialReviews'] = {'f':[signature(row),'common']}
        file.write_bytes(encoded(rows))
        self.data['lastResults'] = [dict(id='old', count=1, useOC=True,
            characters=[dict(name='甲', displayName='甲', prompt='blue eyes')],
            tokens=[dict(id='a', categoryId='action', group='theme', label='奔跑')])]
        self.path.write_bytes(encoded(self.data))
        self.assertEqual(self.manual('find', q='衬衫', random=True)['total'], 0)
        self.assertEqual(self.manual('find', category='cosplay')['total'], 1)
        self.assertEqual(self.manual('find', id='old', category='cosplay')['total'], 0)
        with self.assertRaisesRegex(ValueError, '限定'):
            self.manual('pin', id='old', material=dict(id='f',categoryId='cosplay'), replace='a')
        self.manual('settings', settings=dict(categories=dict(cosplay=dict(enabled=True)), visualCount=0))
        card = self.manual('deal')['cards'][0]
        self.manual('lock', id=card['id'], token='f')
        with self.assertRaisesRegex(ValueError, '先解锁.*服装参考'):
            self.manual('settings', settings=dict(categories=dict(action=dict(enabled=True))))

    def test_shared_materials_keep_each_preset_purpose_in_its_own_category(self):
        file = self.root/self.data['catalogFile']
        rows = json.loads(file.read_bytes())
        shared = next(m for m in rows if m['id'] == 'shared')
        shared['uses'] = ['雨中动作', '外套', '雨天']
        file.write_bytes(encoded(rows))
        rules = dict(action=dict(enabled=True,purpose='雨中动作'), outfit=dict(enabled=True,purpose='外套'))
        self.data['rulePresets'] = [dict(id='r', name='雨天', settings=dict(categories=rules))]
        self.path.write_bytes(encoded(self.data))
        categories = {c['id']:c for c in self.workspace.library.catalog()['categories']}
        self.assertEqual(set(categories['action']['purposes']), {'雨中动作','雨天'})
        self.assertEqual(set(categories['outfit']['purposes']), {'外套','雨天'})

    def test_purpose_and_manual_selection_are_alternatives(self):
        with self.assertRaisesRegex(IdeaInvalid, '手选清单'):
            validate_settings(dict(categories=dict(action=dict(enabled=True, purpose='随拍', materialIds=['a']))))
        for bad in [dict(uses='随拍'), dict(uses=['']), dict(freeCastOnly='false')]:
            with self.assertRaises(IdeaInvalid):
                validate_material(dict(id='a', label='奔跑',categoryIds=['action'], **bad), {'action'})

    def test_batch_pins_keep_the_required_family_and_visual_slot(self):
        self.settings['families'] = {'人物':dict(required=True)}
        self.data['lastResults'] = [dict(id='one', count=1, useOC=False, tokens=[
            dict(id='a', label='奔跑', group='theme', categoryName='动作', categoryId='action', requiredBy=['人物']),
            dict(id='g', label='鲜红', group='visual', categoryName='配色', categoryId='color')])]
        self.path.write_bytes(encoded(self.data))

        def pin(mid, category):
            return self.manual('pin', target='all', material=dict(id=mid, categoryId=category))['cards'][0]['tokens']

        self.assertEqual([t['id'] for t in pin('h','format')], ['a','h'])
        self.assertEqual([t['id'] for t in pin('p1','things')], ['a','h'])
        changed = pin('f','outfit')
        self.assertEqual([t['id'] for t in changed], ['f','h'])
        self.assertEqual(changed[0]['requiredBy'], ['人物'])
        self.assertTrue(all(t['locked'] for t in changed))

    def test_batch_pins_prefer_the_matching_slot_without_duplicating_a_locked_category(self):
        self.settings.update(themeCount=2,visualCount=0)
        self.data['lastResults'] = [dict(id='one', count=1, useOC=False, tokens=[
            dict(id='f', label='衬衫', group='theme', categoryName='服装', categoryId='outfit'),
            dict(id='a', label='奔跑', group='theme', categoryName='动作', categoryId='action')])]
        self.path.write_bytes(encoded(self.data))
        for mid in ('shared','a'):
            result = self.manual('pin', target='all', material=dict(id=mid, categoryId='action'))
            tokens = result['cards'][0]['tokens']
            self.assertEqual([t['id'] for t in tokens], ['f','shared'])
            self.assertTrue(tokens[1]['locked'])

    def test_fixed_people_material_can_only_be_picked_or_locked_for_its_size(self):
        row = dict(id='pair', label='隔窗对望', categoryIds=['action'], minPeople=2, exactPeople=True)
        self.workspace.store.mutate('material-save', dict(material=row, revision=1, status='common'))
        self.assertTrue(self.workspace.library.search(dict(q='隔窗对望',status='common'))['rows'][0]['exactPeople'])
        for n in (1, 2, 3):
            settings = dict(count=n)
            self.manual('settings', settings=settings)
            self.assertEqual(self.manual('find', q='隔窗对望')['total'], int(n==2))
            self.assertEqual(self.manual('find', q='牵手')['total'], int(n>=2))
            self.assertEqual(self.manual('candidates', category='action', q='隔窗对望', settings=settings)['total'], int(n==2))
        material = dict(id='pair',categoryId='action')
        with self.assertRaisesRegex(ValueError,'人数|人设置'):
            self.manual('pin', target='new', material=material)
        self.manual('settings',settings=dict(count=2))
        card = self.manual('pin',target='new',material=material)['cards'][0]
        self.assertEqual(card['tokens'][0]['id'],'pair')
        self.assertTrue(card['tokens'][0]['locked'])
        self.assertIn('隔窗对望',self.manual('preview', id=card['id']))
        view = self.manual('settings',settings=dict(count=3))
        self.assertTrue(any('人数' in msg for msg in view['problems']))
        with self.assertRaisesRegex(ValueError,'人数'):
            self.manual('reroll', id=card['id'])

    def test_fixed_people_import_and_review_preserve_legacy_signatures(self):
        row = dict(id='pair',label='隔窗对望',categoryIds=['action'],minPeople=2)
        self.assertEqual(signature(row),'["隔窗对望",["action"],2,[]]')
        fixed = dict(row,exactPeople=True)
        self.assertNotEqual(signature(row),signature(fixed))
        store = self.workspace.store
        data = store.read()
        with self.assertRaisesRegex(IdeaInvalid, '布尔'):
            store.merge(data,dict(materials=[dict(row,exactPeople="false")]))
        for item in [row, fixed, row]:
            store.merge(data,dict(materials=[item]))
        self.assertTrue(data['materials'][-1]['exactPeople'])
        with self.assertRaisesRegex(IdeaInvalid,'人数要求冲突'):
            store.merge(data,dict(materials=[dict(fixed,minPeople=3)]))

    def test_short_names_search_without_changing_review_or_scope(self):
        query = dict(q='雨披', alsoMatch='穿雨衣\n回头')
        self.assertEqual(self.manual('find', **query)['total'], 1)
        rows = self.manual('candidates', category='action', **query)['rows']
        self.assertEqual([r['id'] for r in rows], ['shared'])
        library = self.workspace.library.search(dict(query, status='common'))
        self.assertEqual([r['label'] for r in library['rows']], ['穿雨衣'])
        self.assertEqual(self.manual('find', q='穿雨衣')['rows'][0]['id'], 'shared')

    def test_rule_retains_current_scope_and_existing_cards(self):
        rule = dict(mode='category', categories={'action': dict(enabled=True, materialIds=['a', 'd'])})
        self.data['rulePresets'] = [dict(id='test', name='限定动作', settings=rule)]
        self.path.write_bytes(encoded(self.data))
        cards = self.manual('deal')['cards']
        self.assertEqual(self.workspace.library.catalog()['ruleMaterials'], {'a':'run', 'd':'回头'})
        applied = self.manual('rule', rule='test')
        self.assertEqual(applied['eligible'], 1)
        self.assertEqual(applied['settings']['materialScope'], 'common')
        self.assertEqual(applied['cards'], cards)

    def test_scope_switch_intersects_preset_limits_for_preview_deal_and_reroll(self):
        # a is common, d reviewed, e archived. The common 'shared' is outside the rule.
        limit = ['a', 'd', 'e']
        rule = dict(mode='category', categories={'action': dict(enabled=True, materialIds=limit)})
        self.data['rulePresets'] = [dict(id='r', name='限定动作', settings=rule)]
        self.path.write_bytes(encoded(self.data))
        self.manual('rule', rule='r')
        for scope, expected in [('common', {'a'}), ('reviewed', {'a', 'd'}), ('common', {'a'})]:
            with self.subTest(scope=scope):
                view = self.manual('settings', settings=dict(materialScope=scope, batchCount=len(expected),
                                                             varyBatch=True))
                self.assertEqual(view['settings']['rulePresetId'], 'r')
                self.assertEqual(view['settings']['categories']['action']['materialIds'], limit)
                self.assertEqual(view['eligible'], len(expected))
                self.assertFalse(view['problems'])
                rows = self.manual('candidates', category='action')['rows']
                self.assertEqual({m['id'] for m in rows}, expected)
                cards = self.manual('deal')['cards']
                self.assertEqual({c['tokens'][0]['id'] for c in cards}, expected)
                card = self.manual('reroll', id=cards[0]['id'])['cards'][0]
                self.assertIn(card['tokens'][0]['id'], expected)

    def test_reviewed_expands_only_marked_lists_and_restores_common_selection(self):
        # e is archived, b requires two people and c is blocked by sceneMemeMode.
        action = dict(enabled=True, materialIds=['a'], expandReviewed=True)
        outfit = dict(enabled=True, materialIds=['f'])
        rule = dict(mode='category', sceneMemeMode='off', categories={'action': action, 'outfit': outfit})
        self.data['rulePresets'] = [dict(id='r', name='动作与衬衫', settings=rule)]
        self.path.write_bytes(encoded(self.data))
        self.manual('rule', rule='r')
        for scope, expected in [('common', {'a'}), ('reviewed', {'a', 'd', 'shared'}), ('common', {'a'})]:
            with self.subTest(scope=scope):
                view = self.manual('settings', settings=dict(materialScope=scope, batchCount=len(expected),
                                                            varyBatch=True))
                self.assertEqual(view['settings']['rulePresetId'], 'r')
                self.assertEqual(view['settings']['categories']['action']['materialIds'], ['a'])
                self.assertEqual('action' in view['limits'], scope == 'common')
                self.assertIn('outfit', view['limits'])
                self.assertEqual(view['available']['action']['count'], len(expected))
                self.assertEqual(view['available']['outfit']['count'], 1)
                self.assertEqual(view['eligible'], len(expected) + 1)
                self.assertFalse(view['problems'])
                for op in ('find', 'candidates'):
                    rows = self.manual(op, category='action')['rows']
                    self.assertEqual({m['id'] for m in rows}, expected)
                cards = self.manual('deal')['cards']
                self.assertEqual({t['id'] for c in cards for t in c['tokens']}, expected | {'f'})
                self.assertTrue(all(any(t['id'] == 'f' for t in c['tokens']) for c in cards))

    def test_reroll_uses_new_rule_headcount_but_keeps_the_original_note(self):
        rule = dict(count=2, mode='category', categories={'action': dict(enabled=True, materialIds=['b'])})
        self.data['rulePresets'] = [dict(id='pair', name='双人互动', settings=rule)]
        self.settings['note'] = '原卡备注'
        self.path.write_bytes(encoded(self.data))
        card = self.manual('deal')['cards'][0]
        self.manual('rule', rule='pair')
        self.manual('settings', settings=dict(note='新备注'))
        new = self.manual('reroll', id=card['id'])['cards'][0]
        self.assertEqual((new['count'], new['tokens'][0]['id'], new['note']), (2, 'b', '原卡备注'))

    def test_reroll_does_not_resize_a_locked_cast(self):
        roster = [dict(id=k, name=k, content='girl', tags=[]) for k in ('A', 'B')]
        self.manual('settings', settings=dict(useOC=True, selected=['A']))
        card = self.manual('deal', oc_entries=roster)['cards'][0]
        self.manual('cast-lock', id=card['id'])
        self.manual('settings', settings=dict(count=2, selected=['B']))
        with self.assertRaisesRegex(ValueError, '锁定角色数量'):
            self.manual('reroll', id=card['id'], oc_entries=roster)
        self.manual('settings', settings=dict(count=1))
        new = self.manual('reroll', id=card['id'], oc_entries=roster)['cards'][0]
        self.assertTrue(new['castLocked'])
        self.assertEqual(new['characters'][0]['id'], 'A')

    def test_draft_and_pages_are_read_only_and_follow_sampling_filters(self):
        before = self.path.read_bytes()
        state = self.manual('state')
        self.assertEqual(state['eligible'],5)  # Shared material counted once.
        self.assertEqual(state['available']['action']['examples'],['奔跑','穿雨衣'])
        self.assertNotIn('only', state['available'])
        self.assertFalse(state['available']['things']['active'])
        draft = dict(deepcopy(state['settings']), count=2, materialScope='reviewed')
        plan = self.manual('check', settings=draft)
        self.assertEqual(plan['available']['action']['count'],4)
        self.assertEqual(plan['eligible'],7)
        self.assertEqual(plan['problems'],[])
        last = self.manual('candidates', settings=draft, category='things', q='玩具', offset=40)
        self.assertEqual((last['total'],len(last['rows'])),(44,4))
        result = self.manual('candidates', settings=draft, category='action', q='RUN')
        self.assertEqual(result['rows'][0]['label'],'奔跑')
        draft['categories']['action']['materialIds'] = ['a','c','b','e']
        limited = self.manual('check', settings=draft)
        self.assertEqual(limited['available']['action']['examples'],['奔跑','牵手'])
        rows = self.manual('candidates', settings=draft, category='action')['rows']
        self.assertEqual([r['id'] for r in rows], ['a','b'])
        self.assertEqual(self.path.read_bytes(), before)
        self.assertEqual(self.manual('recall'), state)
        with self.assertRaisesRegex(ValueError,'已更新'):
            self.workspace.manual('check', dict(revision=0,settings=draft))

    def test_required_family_and_child_consume_one_slot_and_match_deal(self):
        draft = self.manual('state')['settings']
        draft['categories']['action']['required']=True
        draft['families']={k:dict(required=True) for k in ('人物','构图与表现','构图')}
        saved = self.manual('settings', settings=draft)
        self.assertFalse(saved['problems'])
        self.assertEqual(saved['eligible'],3)
        self.assertEqual([k for k,row in saved['available'].items() if row['active']],['action','format'])
        card = self.manual('deal')['cards'][0]
        self.assertEqual({t['categoryId'] for t in card['tokens']},{'action','format'})
        draft['categories']['outfit']['required']=True
        self.assertIn('必抽需要 2', self.manual('check',settings=draft)['problems'][0])

    def test_fixed_slots_ignore_random_priorities_and_flag_shortages(self):
        draft = self.manual('state')['settings']
        draft.update(mode='category',families={'人物':dict(required=True)})
        for k,r in draft['categories'].items():
            r.update(enabled=k=='color',count=1,required=True)
        saved = self.manual('settings',settings=draft)
        self.assertEqual(saved['eligible'],1)
        self.assertFalse(saved['problems'])
        self.assertEqual(self.manual('deal')['cards'][0]['tokens'][0]['id'],'g')
        draft['categories']['color']['count']=2
        self.assertIn('只有 1 项', self.manual('check', settings=draft)['problems'][0])

    def test_locked_cards_warn_when_scope_or_batch_excludes_them(self):
        token = dict(id='b',categoryId='action',group='theme',label='牵手',locked=True)
        card = dict(id='one',count=2,useOC=False,tokens=[token])
        self.data['lastResults'] = [card,dict(card,id='two')]
        self.path.write_bytes(encoded(self.data))
        warnings = self.manual('state')['problems']
        self.assertIn('牵手',warnings[0])
        self.assertIn('至少 2 张',warnings[1])
        self.assertFalse(self.manual('unlock')['problems'])

    def test_preset_round_trip_includes_scope_and_batch_but_not_commission(self):
        draft = self.manual('state')['settings']
        draft.update(materialScope='reviewed', varyBatch=True, note='委托原文')
        self.workspace.store.mutate('rule-preset-save',dict(revision=1,preset=dict(id='r',name='规则',settings=draft)))
        applied = self.manual('rule',rule='r')['settings']
        self.assertEqual((applied['materialScope'],applied['varyBatch'],applied['note']),('reviewed',True,''))
        edited = self.manual('settings',settings=dict(applied,note='只改委托'))['settings']
        self.assertEqual(edited['rulePresetId'],'r')
        changed = self.manual('settings',settings=dict(edited,themeCount=2))['settings']
        self.assertEqual(changed['rulePresetId'],'')
        recipe = self.manual('settings',settings=dict(changed,themeCount=1,rulePresetId='@general/x'))['settings']
        self.assertEqual(recipe['rulePresetId'],'@general/x')

    def test_editor_rule_without_distinct_flag_allows_two_items_from_one_category(self):
        settings = dict(mode='mixed', themeCount=2, visualCount=0, count=1, useOC=False,
                        categories={'action':dict(enabled=True, materialIds=['a', 'shared'])})
        self.data['rulePresets'] = [dict(id='custom', name='两个动作', settings=settings)]
        self.path.write_bytes(encoded(self.data))
        applied = self.manual('rule', rule='custom')
        self.assertFalse(applied['settings']['distinctCategories'])
        self.assertFalse(applied['problems'])
        card = self.manual('deal')['cards'][0]
        self.assertEqual({t['id'] for t in card['tokens']}, {'a', 'shared'})

    def test_sparse_rule_defaults_match_editor_and_keep_inherited_cast(self):
        self.settings.update(count=2, useOC=False, mode='category', distinctCategories=False)
        rule = dict(distinctCategories=True, categories=self.settings['categories'])
        self.data['rulePresets'] = [dict(id='sparse', name='旧预设', settings=rule)]
        self.path.write_bytes(encoded(self.data))
        applied = self.manual('rule', rule='sparse')['settings']
        self.assertEqual((applied['mode'], applied['themeCount'], applied['visualCount']), ('mixed', 2, 2))
        self.assertTrue(applied['distinctCategories'])
        self.assertEqual((applied['count'], applied['useOC']), (2, False))

    def test_sparse_recipe_survives_reopening_and_editing_a_note(self):
        settings = dict(mode='category', rulePresetId='@general/action',
                        categories={'action':dict(enabled=True, count=1)})
        selected = self.manual('settings',settings=settings)['settings']
        self.assertEqual(self.manual('state')['settings'], selected)
        self.assertEqual(self.manual('settings',settings=dict(selected,note='备注'))['settings']['rulePresetId'],
                         '@general/action')
        self.assertEqual(self.manual('state')['eligible'],2)

    def test_same_material_in_two_required_categories_cannot_fill_two_slots(self):
        draft = self.manual('state')['settings']
        draft.update(themeCount=2)
        for k in ['action','outfit']:
            draft['categories'][k].update(required=True, materialIds=['shared'])
        self.assertTrue(self.manual('check',settings=draft)['problems'])

    def test_locked_item_still_occupies_a_slot_after_disabling_its_category(self):
        token = dict(id='a',categoryId='action',group='theme',label='run',locked=True)
        self.data['lastResults'] = [dict(id='one',count=1,useOC=False,tokens=[token])]
        self.path.write_bytes(encoded(self.data))
        draft = self.manual('state')['settings']
        draft['categories']['action']['enabled']=False
        draft['categories']['outfit']['enabled']=False
        self.assertFalse(self.manual('settings',settings=draft)['problems'])
        dealt = self.manual('deal')['cards'][0]
        self.assertTrue(any(t['id']=='a' and t['locked'] for t in dealt['tokens']))
        self.assertTrue(self.manual('unlock')['problems'])

    def prepare_scenes(self, count=8):
        self.data['categories'].append(dict(id='scene_ideas', name='画面构思', group='theme'))
        self.settings.update(varyBatch=True, batchCount=2,
                             categories={'scene_ideas':dict(enabled=True, required=True),
                                         'color':dict(enabled=True)})
        self.path.write_bytes(encoded(self.data))
        rows = [dict(id=f's{i}', label=f'场景{i}', aliases=[], categoryIds=['scene_ideas']) for i in range(count)]
        rows += [dict(id=f'l{i}', label=f'灯光{i}', aliases=[], categoryIds=['color']) for i in range(6)]
        (self.root/self.data['catalogFile']).write_bytes(encoded(rows))
        reviews = {m['id']:[signature(m), 'common'] for m in rows}
        (self.root/'idea-reviewed-data.json').write_bytes(encoded(dict(items=reviews)))

    def test_scene_rotation_survives_settings_and_is_separate_from_cast_and_light(self):
        self.prepare_scenes()
        def drawn():
            result = self.manual('deal')
            self.assertNotIn('sceneHistory', result['settings'])
            return [card['tokens'][0]['id'] for card in result['cards']]
        first = drawn() + drawn()
        self.manual('settings', settings=dict(materialScope='reviewed'))
        drawn()
        self.manual('settings', settings=dict(count=2, materialScope='common'))
        drawn()
        self.manual('settings', settings=dict(count=1))
        last = drawn() + drawn()
        self.assertEqual(len(set(first + last)), 8)
        self.assertFalse(set(last[-2:]) & set(drawn()))
        db = self.workspace.store.read()
        self.assertNotIn('sceneHistory', db['settings'])
        self.assertEqual(set(db['sceneHistory']), {'1/common', '1/reviewed', '2/common'})

    def test_reroll_and_lock_do_not_consume_extra_scenes(self):
        self.prepare_scenes(5)
        a, b = self.manual('deal')['cards']
        held = a['tokens'][0]['id']
        self.manual('lock', id=a['id'], token=held)
        self.manual('reroll', id=a['id'])
        old = [held, b['tokens'][0]['id']]
        for _ in range(3):
            a, b = self.manual('reroll', id=b['id'])['cards']
            self.assertEqual(a['tokens'][0]['id'], held)
            old.append(b['tokens'][0]['id'])
        self.assertEqual(len(set(old)), 5)
        for _ in range(5):
            a, b = self.manual('deal')['cards']
            self.assertEqual(a['tokens'][0]['id'], held)
            self.assertNotEqual(b['tokens'][0]['id'], held)

    def test_leaving_restricted_rule_with_a_lock_keeps_the_old_state_until_unlocked(self):
        ordinary = dict(themeCount=1, visualCount=1,
                        categories={'action':dict(enabled=True), 'color':dict(enabled=True)})
        self.data['rulePresets'] = [dict(id='ordinary', name='普通', settings=ordinary)]
        self.settings.update(materialScope='reviewed', categories={'restricted':dict(enabled=True, required=True),
                                                                  'color':dict(enabled=True)})
        self.path.write_bytes(encoded(self.data))
        card = self.manual('deal')['cards'][0]
        self.manual('lock', id=card['id'], token='opt-in')
        saved = self.path.read_bytes()
        with self.assertRaisesRegex(ValueError, '先解锁'):
            self.manual('rule', rule='ordinary')
        with self.assertRaisesRegex(ValueError, '先解锁'):
            self.manual('settings', settings=ordinary)
        self.assertEqual(self.path.read_bytes(), saved)
        self.manual('unlock')
        self.manual('rule', rule='ordinary')
        tokens = self.manual('deal')['cards'][0]['tokens']
        self.assertNotIn('restricted', [t['categoryId'] for t in tokens])

    def test_restricted_rotation_uses_the_preset_and_excludes_custom_pools(self):
        decks = {k:[f'db-{k}', *(f'r18c-{k}-{i}' for i in range(3))] for k in ('nude', 'solo', 'pair')}
        rows = [dict(id=mid, label=mid, aliases=[], categoryIds=['restricted'],
                     minPeople=2 if k == 'pair' else 1, exactPeople=True)
                for k, ids in decks.items() for mid in ids]
        (self.root/self.data['catalogFile']).write_bytes(encoded(rows))
        reviews = {m['id']:[signature(m), 'reviewed'] for m in rows}
        (self.root/'idea-reviewed-data.json').write_bytes(encoded(dict(items=reviews)))
        for k, ids in decks.items():
            rule = dict(enabled=True, required=True, materialIds=ids)
            cfg = dict(count=2 if k == 'pair' else 1, materialScope='reviewed', varyBatch=True,
                       batchCount=2, themeCount=1, visualCount=0, categories={'restricted':rule})
            self.data['rulePresets'].append(dict(id='plana-r18-'+k, name=k, settings=cfg))
        self.path.write_bytes(encoded(self.data))

        def draw(k):
            self.manual('rule', rule='plana-r18-'+k)
            return [c['tokens'][0]['id'] for c in self.manual('deal')['cards']]

        first = {k:draw(k) for k in decks}
        custom = dict(enabled=True, required=True, materialIds=decks['nude']+decks['solo'])
        self.manual('settings', settings=dict(count=1, categories={'restricted':custom}))
        self.manual('deal')
        for k, ids in decks.items():
            self.assertCountEqual(first[k] + draw(k), ids)
        history = self.workspace.store.read()['sceneHistory']
        self.assertEqual(set(history), {'r18/nude/1', 'r18/solo/1', 'r18/pair/2'})
        self.assertTrue(all(len(values) == 4 for values in history.values()))

    def test_material_and_snapshot_keep_multirole_aliases_intact(self):
        alias = 'A: source#holding hands, target#hug from behind | B: target#holding hands, source#hug from behind | C: sitting on a bench'
        self.assertGreater(len(alias), 120)
        material = dict(label='三人动作', aliases=[alias], categoryIds=['action'])
        self.assertEqual(validate_material(material, {'action'})['aliases'], [alias])
        card = self.manual('deal')['cards'][0]
        row = dict(id='people', label='三人动作', tag=alias, sourceId=card['tokens'][0]['id'])
        validate_snapshot(dict(card, related=[row], supplements=[row]))
        with self.assertRaises(IdeaInvalid):
            validate_material(dict(material, aliases=['a'*241]), {'action'})

    def test_scene_rotation_respects_a_small_explicit_pool(self):
        self.prepare_scenes()
        self.settings['categories']['scene_ideas']['materialIds'] = ['s1','s4']
        self.path.write_bytes(encoded(self.data))
        for _ in range(4):
            cards = self.manual('deal')['cards']
            self.assertEqual({c['tokens'][0]['id'] for c in cards}, {'s1', 's4'})

    def test_small_manual_pool_can_be_reused_across_batches(self):
        s = self.manual('state')['settings']
        s.update(mode='category', batchCount=3)
        for key, item in s['categories'].items():
            item['enabled'] = key == 'action'
        s['categories']['action']['materialIds'] = ['a','shared']
        self.assertIn('每批张数', self.manual('check', settings=s)['problems'][0])
        s['batchCount'] = 2
        self.assertFalse(self.manual('settings',settings=s)['problems'])
        first = self.manual('deal')['cards']
        self.assertEqual({c['tokens'][0]['id'] for c in first}, {'a','shared'})
        self.assertIn('复用', self.manual('deal')['message'])
        card = self.manual('state')['cards'][0]
        token = card['tokens'][0]['id']
        self.manual('lock', id=card['id'], token=token)
        next_batch = self.manual('deal')['cards']
        self.assertEqual(next_batch[0]['tokens'][0]['id'], token)
        self.assertNotEqual(next_batch[1]['tokens'][0]['id'], token)
