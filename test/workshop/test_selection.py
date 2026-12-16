import json
import sys
import tempfile
import threading
import time
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
import constellation as studio
from constellation_clients import LauncherModel


class PlanBudgetTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        (self.root / 'idea-library.json').write_text(json.dumps(
            {'rulePresets':[{'id':'r','name':'规则'}]}), encoding='utf-8')
        self.enterContext(patch.object(studio, 'engine', side_effect=self.engine))
        self.shuffle = self.enterContext(patch('constellation_selection.shuffle'))
        self.options = dict(note='', cast=[], noCast=True, preset='', scope='', style='')
        self.attempts = []
        self.log = []
        self.invalid = set()
        self.blank = set()
        self.batch_size = 24
        self.omitted = set()
        self.retry = False
        self.actions = {}
        self.final_actions = {}
        self.choose_rival = set()
        self.group_actions = {}
        self.redraw = dict(locks=[1], associate=True)
        self.rivals = {}
        self.calls = []
        self.cast = []
        self.absent_once = set()
        self.incomplete_rendering = set()
        self.omit_visual = False
        self.unused_topics = set()
        self.no_proof = set()
        self.no_impression = set()
        self.proposals = {}
        self.cast_edit = True
        self.scene_detail = ''
        self.dependencies = {}
        self.changes = {}
        self.joins = set()
        self.named_effects = {}
        self.no_focus = set()
        self.wrong_group_once = set()
        self.incompatible_once = set()
        self.cast_quotes = {}
        self.titles = {}
        self.direction = ''
        self.opening = '风从窗口吹进来。'
        self.brief = '一人靠在窗边。窗外的光照在她脸上。'
        self.usage = dict(inputTokens=120, outputTokens=55)

    def variant(self, name):
        return {'card':{'count':len(self.cast) or 1, 'characters':self.cast, 'direction':self.direction,
                        'tokens':[dict(id='核心'+name, label='核心'+name, group='theme'),
                                  dict(id='待换'+name, label='待换'+name, group='visual')]},
                'signature':name,'related':[], 'scope':'common', 'rule':'r'}

    def engine(self, root, op):
        if 'batches' in op:
            self.assertEqual(sum(batch['size'] for batch in op['batches']), 24)
            offset = len(op.get('seen', []))
            return dict(cards=[self.variant(str(offset+i)) for i in range(self.batch_size)],
                        ranges={'r:common': ['必抽户外 3项']},
                        events=[dict(kind='draw', count=24, unique=self.batch_size)])
        base = op['base']
        self.calls.append(op)
        self.assertIn(base['signature'],op['seen'])
        batch = []
        if base['signature'] not in self.blank:
            for i in range(32):
                v = self.variant(f'{len(self.calls)}/{i}')
                v['card']['tokens'] = [t for t in base['card']['tokens'] if t['id'] in op['locks']] + v['card']['tokens'][:1]
                if op['associate']:
                    v['related'] = [dict(id='rel', label='联想')]
                batch.append(v)
        return dict(variants=[base,*batch], ranges={'r:common': ['必抽户外 3项']},
                    events=[dict(kind='draw',count=len(batch),unique=len(batch))])

    def send(self, frame):
        self.assertEqual((frame['stage'],frame['model']),('planner','test-channel-A'))
        self.attempts.append(frame)
        data = frame['input']
        if len(self.attempts) in self.invalid:
            text = '{"A":'
        elif '原画面' in data:
            text = json.dumps(dict(used='趴在窗边', theme='雨天难得的安静'))
        elif '待核角色' in data:
            reviews = {k: dict(edit=self.cast_edit, note='把道具交给乙', materials={
                f'素材{i}': dict(how='角色与素材核对', fits=k not in self.incompatible_once or i != 2,
                             **({'conflict':self.cast_quotes.pop((k, i), '')} if data['用户要求'] else {}))
                for i in range(1, len(v['素材']) + 1)
            }) for k, v in data['待核角色'].items()}
            self.incompatible_once.difference_update(reviews)
            text = json.dumps(reviews)
        elif '已选定' in data:
            self.assertNotIn('画风',data)
            self.assertNotIn('style',str(frame['schema']))
            text = json.dumps({k:dict(title=self.titles.get(k,k),shortTitle='余晖',
                                      **({'opening':self.opening} if data['用户要求'] else {}),
                                      **({'look':self.look} if 'look' in frame['schema']['properties'][k]['properties'] else {}),
                                      brief=self.brief,
                                      reason='校订后的选择依据' if '角色校订' in v else '判断'+k)
                               for k,v in data['已选定'].items()})
        elif '待选方向' in data:
            picks = {k: [] for k in data['待选方向']}
            self.nominated = {}
            for number, key in enumerate(data['待选方向'], 1):
                if '最后一次补抽' not in data and key in self.omitted:
                    continue
                if '共用' in data['候选']:
                    size = len(data['候选']['共用'])
                    if number > size:
                        continue
                    candidate, rival = number, number + 3 if number + 3 <= size else 0
                else:
                    size = len(data['候选'][key])
                    candidate, rival = size, 1 if size > 1 else 0
                if '共用' in data['候选']:
                    rival = self.rivals.get(key, rival)
                picks[key] = self.proposals.get(key, [
                    dict(candidate=n, aim=f'初衷{n}', sketch=f'草案{n}')
                    for n in (candidate, rival) if n
                ])
                prefix = '' if '共用' in data['候选'] else key
                for index, p in enumerate(picks[key]):
                    n = p['candidate']
                    self.nominated.setdefault(f'{prefix}组{n}', (key, n, bool(index)))
            text = json.dumps(dict(picks=picks, reason='其他组合不合主题', retry=self.retry))
        else:
            self.assertNotIn('试排', data)
            decisions = {}
            last = '最后一次补抽' in data
            actions = self.final_actions if last else self.actions
            for row in data['候选']:
                group = row[0]
                key, number, rival = self.nominated[group]
                action = self.group_actions.get(group, actions.get(key, 'accept'))
                if action == 'accept' and rival and key in self.choose_rival:
                    action = 'prefer'
                props = frame['schema']['properties'][group]['properties']
                item = dict(action=action, join=group in self.joins,
                            dependency=self.dependencies.get(group, '画面本身'),
                            focus='评估'+str(number) if number not in self.no_focus else '',
                            impression=f'读到的意味{number}' if number not in self.no_impression else '',
                            proof='关键画面'+key if key not in self.no_proof else '',
                            rendering=dict(zip(props['rendering']['required'], row[2])),
                            staging=dict(zip(props['staging']['required'],
                                ['扶住车门','抬手接住滑落的包'] + ['看向窗外'] * 4 if self.cast else ['侧身靠窗'])))
                if 'repeats' in props:
                    item['repeats'] = self.changes.get(group) == '表面变化'
                    item['onTheme'] = self.changes.get(group) != '偏题'
                if 'inSketch' in props:
                    item['inSketch'] = {name: name not in self.unused_topics
                                        for name in props['inSketch']['required']}
                if 'namedEffect' in props:
                    item['namedEffect'] = self.named_effects.get(group, '')
                if self.scene_detail:
                    self.assertIn('构思原案', row[2][0])
                    item['rendering'][next(iter(item['rendering']))] = self.scene_detail
                if not last:
                    item.update(self.redraw if action == 'redraw' else dict(locks=[], associate=False))
                if '可选联想' in data['每组各栏']:
                    item['related'] = [1] if row[3] else []
                if key in self.incomplete_rendering:
                    item['rendering'][next(iter(item['rendering']))] = ''
                if self.omit_visual:
                    item['rendering'][list(item['rendering'])[-1]] = ''
                if key in self.absent_once:
                    item['staging']['角色1' if self.cast else '人物1'] = ''
                    self.absent_once.remove(key)
                if key in self.wrong_group_once:
                    group = '组99'
                    self.wrong_group_once.remove(key)
                decisions[group] = item
            text = json.dumps(decisions)
        self.model.receive(dict(modelResponse=frame['modelRequest'], text=text, usage=self.usage))

    def plan(self, check_stop=lambda:None):
        self.model = LauncherModel(self.send)
        return studio.plan(self.root,self.options,lambda _:None,lambda e:self.log.append(e),lambda *a,**kw:self.model.ask(*a,model='test-channel-A',**kw),
                           oc_entries=[],check_stop=check_stop)

    def test_large_roster_keeps_names_in_scout_and_checks_full_selected_profiles_by_material(self):
        def group_deal(root, op):
            result = self.engine(root, op)
            for i, variant in enumerate(result['cards']):
                variant['card'].update(count=6, characters=[
                    dict(id=f'f{n}',name=f'演员{n}',displayName=f'演员{n}',prompt='短发'*100+f'标记{n}')
                    for n in range(6*i, 6*i+6)])
            return result
        studio.engine.side_effect = group_deal
        self.cast = [dict(id='f', displayName='演员', prompt='短发')]
        cards = self.plan()
        scout, review, check, brief = (f['input'] for f in self.attempts)
        self.assertEqual(len(scout['候选']['共用']), 24)
        self.assertIn('角色姓名', scout['每组各栏'])
        self.assertNotIn('短发', str(scout))
        self.assertIn('演员143', str(scout))
        self.assertEqual(len(review['候选']), 3)
        self.assertEqual(len(check['角色原词']), 18)
        self.assertIn('标记17', str(check))
        self.assertNotIn('标记17', str(brief))
        self.assertEqual(len(cards), 3)
        for k in studio.KEYS:
            self.assertEqual(set(check['待核角色'][k]['素材']), {'素材1','素材2'})
            self.assertEqual(len(brief['已选定'][k]['角色']), 6)

    def test_equal_rank_favors_distinct_identities_but_never_lower_rank(self):
        # Two different forms belong to the same OC, including across A and B.
        self.cast = [dict(id='a',name='青',displayName='青',prompt='短发')]
        def deal(root, op):
            draw = self.engine(root, op)
            for i, name in enumerate(['青','青','白','赤','青','白']):
                draw['cards'][i]['card']['characters'] = [
                    dict(id=str(i), name=name, displayName=name+'（形态'+str(i)+'）', prompt='短发')]
            return draw
        studio.engine.side_effect = deal
        cards = self.plan()
        self.assertEqual([c['characters'][0]['name'] for c in cards], ['赤','青','白'])
        for label, row in zip(studio.KEYS, cards):
            writing = self.attempts[-1]['input']['已选定'][label]
            self.assertEqual(writing['角色'], [row['characters'][0]['displayName']])
        self.group_actions['组1'] = 'prefer'
        self.assertEqual([c['characters'][0]['name'] for c in self.plan()], ['青','青','白'])

    def test_only_unfinished_branch_goes_back_for_a_smaller_batch(self):
        self.actions = {'B': 'redraw'}
        cards = self.plan()
        self.assertTrue(all('style' not in c and 'styleName' not in c for c in cards))
        self.assertEqual(list(self.attempts[0]['input']['候选']), ['共用'])
        self.assertEqual(list(self.attempts[2]['input']['候选']), ['B'])
        refill = self.attempts[3]['input']
        self.assertEqual([row[0] for row in refill['候选']], ['B组9', 'B组1'])
        self.assertNotIn('避开已定画面', refill)
        self.assertNotIn('需要改善', refill)
        self.assertEqual([c['audit']['approvedRound'] for c in cards], [1, 2, 1])
        self.assertEqual(len(self.attempts), 5)
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(self.calls[0]['locks'], ['核心1'])
        self.assertTrue(self.calls[0]['associate'])
        self.assertEqual(set(self.calls[0]['seen']), {str(i) for i in range(24)})
        retry = self.attempts[2]['input']
        self.assertEqual(retry['待选方向'], ['B'])
        self.assertEqual(retry['避开已定画面'], ['关键画面A', '关键画面C'])
        shown = retry['候选']['B']
        self.assertLess(len(shown), 33)
        self.assertEqual(cards[1]['audit']['variant'], len(shown))
        self.assertEqual(cards[1]['supplements'], ['联想'])
        self.assertEqual([m['label'] for m in cards[1]['materials']], shown[-1][2])
        self.assertEqual(cards[1]['materials'][0]['label'], '核心1')
        self.assertEqual(set(self.attempts[-1]['input']['已选定']), set('ABC'))
        self.assertNotIn('候选', self.attempts[-1]['input'])
        self.assertTrue(all(c['reason'].startswith('判断') for c in cards))

    def test_exhausted_branch_does_not_force_weak_card_or_discard_finished_ones(self):
        self.actions = {'B': 'redraw'}
        self.blank = {'1'}
        cards = self.plan()
        self.assertEqual([c['title'] for c in cards], ['A','C'])
        self.assertEqual(set(self.attempts[-1]['input']['已选定']), {'A','C'})
        self.assertTrue(any(e.get('action') == 'exhausted' for e in self.log[-1]))

    def test_empty_shortlist_may_stop_before_review_and_writing(self):
        self.omitted = set(studio.KEYS)
        with self.assertRaisesRegex(ValueError, '其他组合不合主题'):
            self.plan()
        self.assertEqual(len(self.attempts), 1)
        self.assertEqual(studio.engine.call_count, 1)

    def test_empty_shortlist_can_request_one_more_shared_batch(self):
        self.omitted = set(studio.KEYS)
        self.retry = True
        cards = self.plan()
        self.assertEqual(len(self.attempts), 4)
        self.assertEqual(studio.engine.call_count, 2)
        self.assertEqual(self.attempts[1]['input']['需要改善'], {'共用':'其他组合不合主题'})
        self.assertEqual(set(studio.engine.call_args.args[1]['seen']), {str(i) for i in range(24)})
        self.assertEqual([c['audit']['approvedRound'] for c in cards], [2, 2, 2])
        self.assertEqual(cards[0]['materials'][0]['label'], '核心24')

    def test_review_may_reject_every_nomination_without_writing(self):
        self.actions = dict.fromkeys(studio.KEYS, 'skip')
        with self.assertRaisesRegex(ValueError, '没有选出满意组合'):
            self.plan()
        self.assertEqual(len(self.attempts), 2)
        self.assertFalse(self.calls)

    def test_first_round_can_finish_without_reroll_or_lock(self):
        cards = self.plan()
        self.assertEqual(self.calls, [])
        self.assertEqual([c['audit']['approvedRound'] for c in cards], [1, 1, 1])
        self.assertEqual(len(self.attempts), 3)
        scout, review, writer = (f['input'] for f in self.attempts)
        self.assertEqual(scout['抽取配置'][1], {'预设':'规则','范围':'common','出镜人数':1})
        self.assertEqual(scout['可抽范围'], {'规则/common': ['必抽户外 3项']})
        self.assertNotIn('可抽范围', review)
        self.assertNotIn('可抽范围', writer)
        self.assertEqual(len(scout['候选']['共用']), 24)
        self.assertEqual({row[0] for row in review['候选']}, {f'组{n}' for n in range(1,7)})
        self.assertNotIn('待选方向', review)
        self.assertNotIn('rival', str(self.attempts[1]['schema']))
        nominated = self.attempts[0]['schema']['properties']['picks']['properties']
        self.assertEqual(list(nominated), ['A','B','C'])
        self.assertEqual(list(nominated['A']['items']['properties']), ['candidate','aim','sketch'])
        self.assertNotIn('试排', review)
        writing = writer['已选定']['A']
        self.assertNotIn('试排参考', writing)
        self.assertEqual(review['画面草案']['组1'], ['草案1'])
        self.assertEqual(review['画面草案']['组4'], ['草案4'])
        self.assertNotIn('草案', str(writing))
        self.assertEqual(writing['关键画面'], '关键画面A')
        self.assertEqual(writing['采用的素材和画法'], [['核心0', '核心0'], ['待换0', '待换0']])
        self.assertEqual(writing['角色位置'], ['侧身靠窗'])
        self.assertEqual(writing['预设'], '规则')
        self.assertNotIn('角色资料', writer)
        self.assertNotIn('来源', writing)
        self.assertNotIn('预设参考', writing)

    def test_only_the_reviewers_inferred_impression_reaches_writing(self):
        self.choose_rival = {'B'}
        cards = self.plan()
        _, review, commission = (f['input'] for f in self.attempts)
        self.assertNotIn('初衷', str([review, commission]))
        self.assertIn('初衷5', str(cards[1]['audit']['events']))
        self.assertEqual(commission['已选定']['B']['看画时的感受'], '读到的意味5')
        self.assertNotIn('读到的意味2', str(commission))

    def test_two_readings_of_the_same_material_are_reviewed_together(self):
        self.proposals['A'] = [dict(candidate=2, aim='初衷', sketch=sketch)
                               for sketch in ('草案甲', '草案乙')]
        self.omitted = {'B','C'}
        self.plan()
        self.assertEqual(self.attempts[1]['input']['画面草案'], {'组2':['草案甲','草案乙']})

    def test_repeated_shared_nomination_merges_sketch_and_keeps_other_options(self):
        self.proposals = {
            'A': [dict(candidate=1, aim='初衷', sketch='近景')],
            'B': [dict(candidate=1, aim='初衷', sketch='远景')],
            'C': [dict(candidate=1, aim='初衷', sketch='俯拍'),
                  dict(candidate=3, aim='初衷', sketch='另一种画面')],
        }
        cards = self.plan()
        self.assertEqual(len(self.attempts), 3)
        self.assertEqual(self.attempts[1]['input']['画面草案'],
                         {'组1':['近景', '远景', '俯拍'], '组3':['另一种画面']})
        self.assertEqual([c['audit']['variant'] for c in cards], [1, 3])

    def test_empty_aim_or_unreadable_winner_cannot_reach_writing(self):
        self.proposals['A'] = [dict(candidate=1, aim=' ', sketch='草案甲')]
        with self.assertRaisesRegex(ValueError, '创作意图'):
            self.plan()
        self.proposals.clear()
        self.no_impression = {1}
        with self.assertRaisesRegex(ValueError, 'impression'):
            self.plan()
        self.assertFalse(any('已选定' in f['input'] for f in self.attempts))

    def test_fragile_or_explanation_only_preference_loses_to_a_readable_alternative(self):
        self.group_actions = {'组1':'prefer', '组5':'prefer'}
        self.dependencies = {'组1':'精确机关', '组5':'画外解释'}
        cards = self.plan()
        self.assertEqual([c['audit']['variant'] for c in cards], [4,2,3])
        self.assertFalse(self.calls)
        self.assertNotIn('精确机关', str(self.attempts[-1]['input']))
        self.assertIn('画外解释', str(cards[1]['audit']['events']))

    def test_physical_join_outweighs_the_reviewers_preference_without_forcing_a_winner(self):
        self.joins = {'组1', '组2', '组5'}
        self.group_actions = {'组1':'prefer', '组2':'prefer', '组5':'skip'}
        cards = self.plan()
        self.assertEqual(cards[0]['audit']['variant'], 4)
        self.assertEqual(cards[1]['audit']['approvedRound'], 2)
        self.assertEqual(self.calls[0]['mode'], 'fresh')
        self.assertIn('画内外穿越', str(cards[0]['audit']['events']))

    def test_requested_effect_is_preserved_only_when_grounded_in_the_note(self):
        self.options['note'] = '保留手伸出画框的效果，右上留白。'
        self.joins = {'组1', '组2', '组3'}
        self.dependencies = {'组1':'精确机关'}
        self.named_effects = {'组1':'手伸出画框', '组2':'两只手连成一个圆'}
        cards = self.plan()
        self.assertEqual([c['audit']['variant'] for c in cards], [1, 5, 6])
        self.assertNotIn('两只手连成一个圆', str(self.attempts[-1]['input']))

    def test_matching_a_requested_effect_breaks_a_preference_but_never_revives_a_rejection(self):
        self.options['note'] = '希望琴弓伸出画框。'
        self.named_effects = {'组4':'琴弓伸出画框', '组5':'琴弓伸出画框', '组6':'越过纸面'}
        self.group_actions = {'组1':'prefer', '组5':'skip', '组3':'prefer'}
        self.joins = {'组4', '组5', '组6'}
        cards = self.plan()
        self.assertEqual([c['audit']['variant'] for c in cards], [4, 2, 3])
        self.assertNotIn('同档', str(cards[0]['audit']['events']))

    def test_a_pinned_scene_can_retain_its_deliberate_effect(self):
        variant = self.variant
        def pinned(name):
            v = variant(name)
            v['card']['tokens'][0].update(categoryId='scene_ideas', pinned=True)
            return v
        self.variant = pinned
        self.joins = {'组1', '组2', '组3'}
        self.dependencies = {'组2':'精确机关', '组3':'动作勉强'}
        self.assertEqual([c['audit']['variant'] for c in self.plan()], [1,2,6])

    def test_a_weak_refill_does_not_displace_an_approved_card(self):
        self.dependencies = dict.fromkeys(['组1','组4','A组1','A组9'], '画外解释')
        cards = self.plan()
        self.assertEqual([c['audit']['branch'] for c in cards], [2,3])
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(self.calls[0]['mode'], 'fresh')

    def test_a_failed_premise_cannot_be_locked_by_the_model_but_user_pins_stay(self):
        self.dependencies = {'组1':'精确机关'}
        self.group_actions = {'组1':'redraw','组4':'skip'}
        variant = self.variant
        def pinned(name):
            v = variant(name)
            v['card']['tokens'][1]['pinned'] = True
            return v
        self.variant = pinned
        self.plan()
        self.assertEqual(self.calls[0]['mode'], 'fresh')
        self.assertEqual(self.calls[0]['locks'], ['待换0'])

    def test_only_unpinned_originals_use_the_edited_starting_point(self):
        from constellation_selection import OPEN_SCENES, caption
        label, cue = next(iter(OPEN_SCENES.items()))
        token = dict(categoryId='scene_ideas', label=label)
        self.assertIn(cue, caption(dict(token, sceneSeed=True), {}))
        self.assertIn(label, caption(dict(token, pinned=True), {}))
        self.assertIn(label, caption(token, {}))
        renamed = dict(token, sceneSeed=True, label=label + '，补充自己的动作')
        self.assertIn(renamed['label'], caption(renamed, {}))

    def test_the_reviewer_does_not_reintroduce_unused_optional_objects(self):
        variant = self.variant
        def props(name):
            v = variant(name)
            core, extra = v['card']['tokens']
            core['requiredBy'] = ['内容']
            extra.update(group='theme', label='备用道具' + name, pinned=name == '1')
            return v
        self.variant = props
        self.cast = [dict(id='actor', displayName='小安', prompt='黑发')]
        self.unused_topics = {'备用道具0', '备用道具1'}
        cards = self.plan()
        review = self.attempts[1]['schema']['properties']
        self.assertNotIn('inSketch', review['组2']['properties'])
        self.assertEqual([len(c['materials']) for c in cards], [1, 2, 2])
        self.assertNotIn('备用道具0', str([f['input'] for f in self.attempts[2:]]))
        self.assertIn('备用道具1', str(self.attempts[-1]['input']))
        self.assertIn('备用道具2', str(self.attempts[-1]['input']))

    def test_optional_topic_check_excludes_visuals_and_free_choice_of_subject(self):
        from constellation_selection import optional_topics
        prop = dict(group='theme', label='伞')
        self.assertEqual(optional_topics([prop, dict(group='theme', label='雨')]), {})
        self.assertEqual(optional_topics([dict(prop, pinned=True), dict(group='visual', label='俯拍')]), {})

    def test_ambiguous_terms_are_clarified_only_for_unlocked_draws(self):
        from constellation_selection import caption
        for category, label, cue in [('interactions', '间接接吻', '先后'),
                                     ('viewpoint', '垂直俯拍', '竖直朝下'),
                                     ('outfit_ideas', '黑色滚边', '黑色缝边饰条')]:
            token = dict(categoryId=category, label=label)
            self.assertIn(cue, caption(token, {}))
            self.assertEqual(token['label'], label)
            self.assertEqual(caption(dict(token, pinned=True), {}), '★' + label)

    def test_mentioning_a_satisfied_requirement_does_not_veto_the_card(self):
        self.cast = [dict(id='actor', displayName='小安', prompt='黑发，白西装')]
        self.options['note'] = '衣服照常，可以加犬耳。'
        self.cast_quotes = {('A', 2):'衣服照常', ('B', 2):'衣服照常'}
        self.incompatible_once = {'B'}
        cards = self.plan()
        self.assertEqual([c['audit']['approvedRound'] for c in cards], [1, 2, 1])
        self.assertEqual([op['locks'] for op in self.calls], [['核心1']])
        self.assertNotIn('conflict', str(self.attempts[-1]['input']))
        self.assertEqual(self.attempts[-1]['input']['用户要求'], self.options['note'])

    def test_wrong_nomination_gets_the_actual_range_in_its_only_repair(self):
        self.batch_size = 8
        self.proposals['C'] = [dict(candidate=9, aim='初衷', sketch='草案')]
        with self.assertRaisesRegex(ValueError, '没有组号 9'):
            self.plan()
        self.assertEqual(len(self.attempts), 2)
        correction = self.attempts[-1]['instruction']
        self.assertIn('1 到 8', correction)
        self.assertIn('picks 只填 A, B, C', correction)

    def test_rendering_uses_stable_indices_even_when_category_names_overlap(self):
        self.plan()
        review = self.attempts[1]['schema']['properties']
        self.assertEqual(review['组1']['properties']['rendering']['required'], ['1', '2'])

    def test_adopted_scene_reaches_cast_check_card_and_exploration(self):
        variant = self.variant
        def scene(name):
            v = variant(name)
            v['card']['tokens'][0].update(categoryId='scene_ideas', sceneSeed=True, label='动作和多余装饰')
            return v
        self.variant = scene
        self.cast = [dict(id='actor', displayName='小安', prompt='外貌')]
        self.scene_detail = '保留动作'
        card = self.plan()[0]
        self.assertEqual(card['origin']['sceneSources'], {'核心0':'动作和多余装饰'})
        self.assertEqual(card['materials'][0], dict(id='核心0', label='保留动作'))
        for f in self.attempts[-2:]:
            self.assertIn('保留动作', str(f['input']))
            self.assertNotIn('多余装饰', str(f['input']))
        opts = studio.exploration_options(card, dict(mode='keep', keep=['核心0']), self.options)
        self.assertEqual(opts['exploring']['scenes'], {'核心0':'保留动作'})

    def test_single_candidate_needs_neither_a_rival_nor_extra_directions(self):
        self.batch_size = 1
        cards = self.plan()
        self.assertEqual(len(cards), 1)
        self.assertEqual(len(self.attempts[1]['input']['候选']), 1)
        self.assertEqual(list(self.attempts[-1]['input']['已选定']), ['A'])
        self.assertFalse(self.calls)

    def test_only_nominated_direction_reaches_review_and_writer(self):
        self.omitted = {'A', 'C'}
        cards = self.plan()
        self.assertEqual([row[0] for row in self.attempts[1]['input']['候选']], ['组2','组5'])
        self.assertEqual(list(self.attempts[-1]['input']['已选定']), ['B'])
        self.assertEqual([c['audit']['branch'] for c in cards], [2])
        self.assertFalse(self.calls)

    def test_each_final_brief_keeps_its_rule_direction_and_chosen_supplements(self):
        variant = self.variant('a')
        variant['card']['direction'] = '把风景装进容器里。'
        variant['related'] = [dict(id='rel', label='夕阳')]
        variant['card']['tokens'] = [dict(id='sea', label='海景'),
                                     dict(id='line', categoryName='表现技法', label='彩色线稿')]
        chosen = dict(variant=variant, reading='宁静', proof='海面落日', rendering=['海面','光线'], staging=['远处'])
        request = studio.writing_context(chosen, {'r':'创意 · 掌中世界'}, use_preset_hint=True)
        self.assertEqual(request['预设'], '创意 · 掌中世界')
        self.assertEqual(request['预设参考'], '把风景装进容器里。')
        self.assertEqual(request['已采用的联想'], ['夕阳'])
        self.assertEqual(request['人数'], 1)
        self.assertEqual(request['采用的素材和画法'], [['海景','海面'], ['表现技法·彩色线稿','光线']])
        self.assertNotIn('用户要求', request)

    def test_short_tag_is_a_translation_hint_only_while_drafting_the_commission(self):
        term = dict(categoryName='镜位', label='荷兰角', names={'zh':'荷兰角','en':'dutch_angle'})
        self.assertEqual(studio.material_caption(term), '镜位·荷兰角（dutch angle）')
        self.assertEqual(studio.material_caption(dict(term, label='改写后的画面')), '镜位·改写后的画面')
        for en in ['long details ' * 5, 'first, second']:
            self.assertEqual(studio.material_caption(dict(term, names={'zh':'荷兰角','en':en})), '镜位·荷兰角')
        self.assertEqual(studio.material_caption(dict(term, sceneSeed=True)), '镜位')

    def test_reviews_use_original_numbers_and_retain_the_other_assessment(self):
        self.choose_rival = {'B'}
        cards = self.plan()
        rows = self.attempts[1]['input']['候选']
        self.assertEqual([row[0] for row in rows], ['组1','组4','组2','组5','组3','组6'])
        decision = next(e for e in cards[1]['audit']['events'] if e.get('action') == 'accept')
        self.assertEqual(decision['candidate'], 5)
        self.assertIn('评估2', decision['rejected'])
        self.assertNotIn('评估5', decision['rejected'])
        self.assertNotIn('评估', str(self.attempts[-1]['input']))

    def test_missing_comparison_cannot_silently_pass(self):
        self.no_focus = {5}
        with self.assertRaisesRegex(ValueError, '组5'):
            self.plan()
        self.assertEqual(len(self.attempts), 3)

    def test_unknown_review_reference_is_corrected_before_writing(self):
        self.wrong_group_once = {'B'}
        cards = self.plan()
        self.assertIn('原组号', self.attempts[2]['instruction'])
        self.assertEqual(cards[1]['audit']['variant'], 2)

    def test_independent_review_can_choose_a_rival(self):
        self.choose_rival = {'B'}
        cards = self.plan()
        self.assertEqual(cards[1]['audit']['variant'], 5)
        self.assertEqual(cards[1]['materials'][0]['label'], '核心4')
        self.assertEqual(self.attempts[1]['input']['候选'][3][2][0], '核心4')
        self.assertIn('核心4', self.attempts[-1]['input']['已选定']['B']['采用的素材和画法'][0])
        self.assertFalse(self.calls)

    def test_same_ratings_keep_the_same_choices_after_reversing_display_order(self):
        self.shuffle.side_effect = lambda rows: rows.reverse()
        self.choose_rival = {'B'}
        cards = self.plan()
        self.assertEqual(self.attempts[1]['input']['候选'][0][0], '组6')
        self.assertEqual([c['audit']['variant'] for c in cards], [1,5,3])
        self.assertEqual([c['materials'][0]['label'] for c in cards], ['核心0','核心4','核心2'])
        self.assertIn('核心0', self.attempts[-1]['input']['已选定']['A']['采用的素材和画法'][0])
        decision = next(e for e in cards[0]['audit']['events'] if e.get('action') == 'accept')
        self.assertIn('同档', decision['rejected'])

    def test_user_requirements_but_no_comparison_prose_reach_commission(self):
        self.options['note'] = '竖版无字，画面上方三分之一留白。'
        self.brief = '竖版无字，顶部三分之一留白，甲站在窗边。'
        self.cast = [dict(id='actor', displayName='甲', prompt='人类')]
        cards = self.plan()
        scout, review, check, commission = (f['input'] for f in self.attempts)
        for request in (scout, review, check, commission):
            self.assertEqual(request['用户要求'], self.options['note'])
        self.assertEqual(set(commission), {'用户要求', '已选定'})
        self.assertEqual(len(cards), 3)
        for k in studio.KEYS:
            self.assertEqual(check['待核角色'][k]['关键画面'], '关键画面'+k)
            self.assertNotIn('用户要求', commission['已选定'][k])
            self.assertEqual(commission['已选定'][k]['关键画面'], '关键画面'+k)
            self.assertNotIn('草案', str(commission))
        for f in (review, check, commission):
            self.assertNotIn('其他组合不合主题', str(f))
            self.assertNotIn('试排', str(f))
        for f in (check, commission):
            self.assertNotIn('核心3', str(f))

    def test_user_note_replaces_default_hint_only_for_the_commission(self):
        self.options['note'] = '左上角写「潮汐来信」。'
        self.brief = '竖版封面，左上角写上「潮汐来信」。'
        self.direction = '给标题留出空位。'
        self.plan()
        scout, review, commission = (f['input'] for f in self.attempts)
        for request in (scout, review):
            self.assertEqual(request['各配置的预设参考'], {1:self.direction})
        self.assertEqual(commission['用户要求'], self.options['note'])
        self.assertNotIn(self.direction, str(commission))

    def test_commission_is_one_editable_paragraph_without_appending_the_note(self):
        self.options['note'] = '画里只有一个人，留在窗边，请别画文字。'
        self.opening = ' 一位女子独自靠窗。 '
        self.brief = ' 窗外的光照亮了她的脸。\n画面无字。 '
        for c in self.plan():
            self.assertEqual(c['brief'], '一位女子独自靠窗。窗外的光照亮了她的脸。画面无字。')
            self.assertEqual(c['brief'], c['sourceBrief'])
            self.assertNotIn(self.options['note'], c['brief'])
        self.assertEqual(len(self.attempts), 3)

    def test_each_commission_incorporates_its_own_first_sentence_when_requested(self):
        self.options['note'] = '画个无字的圣诞贺图。'
        self.opening = '一张没有文字的圣诞贺图。'
        cards = self.plan()
        for card in cards:
            self.assertEqual(card['brief'], self.opening + self.brief)
            self.assertNotIn('opening', card)
        self.assertEqual(len(self.attempts), 3)

    def test_missing_requested_opening_is_repaired_before_approving_the_card(self):
        self.options['note'] = '沿用原造型。'
        self.opening = ' '
        with self.assertRaisesRegex(ValueError, '融入用户要求'):
            self.plan()
        self.assertEqual(len(self.attempts), 4)

    def test_empty_user_requirements_stay_empty_throughout_planning(self):
        self.cast = [dict(id='actor', displayName='甲', prompt='人类')]
        self.plan()
        for frame in self.attempts:
            self.assertEqual(frame['input']['用户要求'], '')
            for phrase in ('成年', '自愿', '画面无字'):
                self.assertNotIn(phrase, frame['instruction'])
        self.assertEqual(set(self.attempts[-1]['schema']['properties']['A']['properties']),
                         {'brief', 'title', 'shortTitle', 'reason'})

    def test_incomplete_commission_gets_one_correction(self):
        self.brief = ' '
        with self.assertRaisesRegex(ValueError, '完整的中文委托'):
            self.plan()
        self.assertEqual(len(self.attempts), 4)
        self.assertEqual(self.attempts[-2]['input'], self.attempts[-1]['input'])

    def test_free_character_also_needs_a_visible_position(self):
        self.absent_once = {'C'}
        cards = self.plan()
        self.assertEqual(len(cards), 3)
        self.assertEqual(len(self.attempts), 4)
        self.assertIn('staging', self.attempts[2]['instruction'])
        self.assertEqual(self.attempts[-1]['input']['已选定']['C']['角色位置'], ['侧身靠窗'])
        self.assertNotIn('角色资料', self.attempts[-1]['input'])

    def test_review_requires_visible_evidence_of_the_idea(self):
        self.no_proof = {'B'}
        with self.assertRaisesRegex(ValueError, 'proof'):
            self.plan()
        self.assertFalse(any('已选定' in f['input'] for f in self.attempts))

    def test_shared_rival_only_appears_once_in_independent_review(self):
        self.rivals = {'B':4}
        self.plan()
        rows = self.attempts[1]['input']['候选']
        self.assertEqual([r[0] for r in rows], ['组1','组4','组2','组3','组6'])

    def test_good_rival_beats_skipped_primary_without_a_refill(self):
        self.group_actions = {'组2':'skip'}
        cards = self.plan()
        self.assertEqual(cards[1]['audit']['variant'], 5)
        self.assertFalse(self.calls)

    def test_locks_and_reason_follow_the_better_rival_into_refill(self):
        self.group_actions = {'组2':'fresh', '组5':'redraw'}
        self.plan()
        self.assertEqual(self.calls[0]['base']['signature'], '4')
        self.assertEqual(self.calls[0]['locks'], ['核心4'])
        self.assertEqual(self.attempts[2]['input']['需要改善'], {'B':'评估5'})

    def test_redraw_with_everything_locked_and_no_association_uses_same_preset_fresh(self):
        self.actions = {'B':'redraw'}
        self.redraw = dict(locks=[1,2], associate=False)
        self.plan()
        self.assertEqual(len(self.calls), 1)
        call = self.calls[0]
        self.assertEqual((call['mode'],call['locks'],call['base']['rule']), ('fresh',[], 'r'))
        self.assertIn('整组补抽', self.attempts[2]['input']['需要改善']['B'])
        self.assertEqual(len(self.attempts), 5)

    def test_association_can_keep_every_material(self):
        self.actions = {'B':'redraw'}
        self.redraw = dict(locks=[1,2], associate=True)
        self.plan()
        self.assertEqual(self.calls[0]['mode'], 'redraw')
        self.assertEqual(self.calls[0]['locks'], ['核心1','待换1'])

    def test_invalid_lock_is_corrected_before_redraw(self):
        self.actions = {'B':'redraw'}
        self.redraw = dict(locks=[3], associate=False)
        with self.assertRaisesRegex(ValueError, '锁定序号'):
            self.plan()
        self.assertFalse(self.calls)

    def test_two_refills_have_distinct_groups_even_with_the_same_numbers(self):
        self.actions = {'A':'fresh','B':'redraw'}
        self.group_actions = {'B组9':'skip'}
        self.shuffle.side_effect = lambda rows: rows.reverse()
        cards = self.plan()
        self.assertEqual(set(self.attempts[3]['schema']['properties']), {'A组9','A组1','B组9','B组1'})
        self.assertEqual([c['audit']['variant'] for c in cards], [9,1,3])
        self.assertEqual(cards[1]['materials'][0]['label'], '核心1')

    def test_fresh_uses_original_configuration_even_when_review_order_reverses(self):
        self.shuffle.side_effect = lambda pair: pair.reverse()
        self.actions = {'B':'fresh'}
        self.plan()
        self.assertEqual(self.calls[0]['base']['signature'], '1')

    def test_partial_shortlist_does_not_refill_just_to_reach_three(self):
        self.omitted = {'B','C'}
        self.retry = True
        self.assertEqual(len(self.plan()), 1)
        self.assertEqual(len(self.attempts), 3)
        self.assertEqual(studio.engine.call_count, 1)

    def test_fresh_draw_never_revives_rejected_original(self):
        self.actions = {'A':'fresh'}
        self.plan()
        self.assertFalse(any('核心0' in row[2] for row in self.attempts[2]['input']['候选']['A']))

    def test_missing_usage_shows_estimates_and_caps_every_stage(self):
        self.usage = None
        cards = self.plan()
        requests = [e for e in cards[0]['audit']['events'] if e['kind']=='model']
        self.assertEqual(len(requests), 3)
        self.assertTrue(all(e['usage']['estimated'] and e['usage']['inputTokens'] > 0 for e in requests))
        self.assertEqual([f['maxOutputTokens'] for f in self.attempts], [4600,4600,3800])

    def test_token_reserve_keeps_approved_cards_and_avoids_optional_sampling(self):
        self.usage = dict(inputTokens=5900,outputTokens=500)
        self.actions = {'B':'redraw'}
        cards = self.plan()
        self.assertEqual([c['title'] for c in cards], ['A','C'])
        self.assertEqual(len(self.attempts), 3)
        self.assertFalse(self.calls)
        self.assertTrue(any(e['kind']=='budget' for e in self.log[-1]))

    def test_exhausted_output_limit_does_not_trigger_identical_retry(self):
        self.usage = dict(inputTokens=800,outputTokens=4600)
        self.invalid = {1}
        with self.assertRaisesRegex(ValueError, '输出额度'):
            self.plan()
        self.assertEqual(len(self.attempts), 1)

    def test_cannot_spend_last_writing_request_on_optional_review(self):
        self.cast = [dict(id='c', displayName='人物', prompt='人类')]
        self.actions = {'C':'redraw'}
        self.invalid = {4}
        self.assertEqual([c['title'] for c in self.plan()], ['A','B'])
        self.assertEqual(len(self.attempts), 5)
        self.assertIn('已选定', self.attempts[-1]['input'])
        self.assertTrue(any(e['kind']=='budget' for e in self.log[-1]))

    def test_broken_optional_review_keeps_approved_cards(self):
        self.actions = {'B':'redraw'}
        self.invalid = {4,5}
        self.assertEqual([c['title'] for c in self.plan()], ['A','C'])
        self.assertEqual(len(self.attempts), 6)
        self.assertTrue(any(e['kind']=='budget' for e in self.log[-1]))

    def test_corrections_cannot_exceed_request_cap(self):
        self.actions = {'B':'redraw'}
        self.invalid = {2,4,7}
        with self.assertRaisesRegex(studio.PlanLimit, '请求次数'):
            self.plan()
        self.assertEqual(len(self.attempts), studio.MAX_PLAN_CALLS)

    def test_full_veto_is_normal_and_preserves_previous_deck(self):
        session = studio.Studio(self.root, None, None, None)
        previous = [dict(id='old',characters=[],title='上轮')]
        session.update(cards=previous)
        with patch.object(studio, 'plan', side_effect=studio.NoSelection('没有合适的组合')):
            session.start('plan', self.options)
            until = time.monotonic()+3
            while session.public()['phase']=='planning' and time.monotonic()<until:
                time.sleep(.01)
        self.assertEqual(session.public()['phase'], 'empty')
        self.assertIn('上次的牌', session.public()['message'])
        self.assertEqual(session.state['cards'], previous)

    def test_unused_visual_stops_before_oc_review_card_and_writer(self):
        self.cast = [dict(id='actor', displayName='甲', prompt='人类')]
        self.omit_visual = True
        cards = self.plan()
        self.assertEqual(cards[0]['materials'], [dict(id='核心0', label='核心0')])
        self.assertNotIn('待换', str(self.attempts[-2]['input']))
        self.assertNotIn('待换', str(self.attempts[-1]['input']))
        self.assertEqual(self.attempts[-1]['input']['已选定']['A']['采用的素材和画法'], [['核心0', '核心0']])
        self.assertNotIn('待换', str(cards[0]['origin']))

    def test_prescribed_and_pinned_materials_cannot_be_omitted(self):
        variant = self.variant
        self.omit_visual = True
        for marker in (dict(pinned=True), dict(requiredBy=['表现']), dict(categoryId='scene_ideas')):
            def protected(name):
                v = variant(name)
                v['card']['tokens'][1].update(marker)
                return v
            self.variant = protected
            with self.assertRaisesRegex(ValueError, '标★'):
                self.plan()

    def test_review_cannot_drop_every_theme_and_keep_only_a_visual(self):
        self.incomplete_rendering = {'A'}
        with self.assertRaisesRegex(ValueError, 'rendering'):
            self.plan()
        self.assertEqual(len(self.attempts), 3)
        self.assertFalse(self.calls)
        self.assertFalse(any('已选定' in f['input'] for f in self.attempts))

    def test_missing_cast_member_requires_correction_before_cast_review(self):
        self.cast = [dict(id=name, displayName=name, prompt='外貌') for name in ('甲', '乙')]
        self.absent_once = {'B'}
        cards = self.plan()
        self.assertEqual([c['audit']['approvedRound'] for c in cards], [1, 1, 1])
        self.assertFalse(self.calls)
        self.assertEqual(self.attempts[1]['input'], self.attempts[2]['input'])
        self.assertIn('staging', self.attempts[2]['instruction'])
        self.assertEqual(self.attempts[-2]['input']['待核角色']['B']['角色位置'],
                         ['扶住车门', '抬手接住滑落的包'])
        self.assertEqual(self.attempts[-1]['input']['已选定']['B']['角色'], ['甲','乙'])
        self.assertEqual(self.attempts[-1]['input']['已选定']['B']['角色位置'], ['扶住车门','抬手接住滑落的包'])

    def test_incompatible_form_keeps_only_compatible_materials(self):
        self.cast = [dict(id=name, displayName=name, prompt='人类') for name in ('甲', '乙')]
        self.incompatible_once = {'C'}
        cards = self.plan()
        self.assertEqual([c['audit']['approvedRound'] for c in cards], [1, 1, 2])
        self.assertEqual([set(f['input']['待核角色']) for f in self.attempts if '待核角色' in f['input']],
                         [set('ABC'), {'C'}])
        self.assertEqual(self.calls[0]['locks'], ['核心2'])
        self.assertEqual(len(self.attempts), 7)
        self.assertEqual(self.attempts[-1]['input']['已选定']['C']['角色校订'], '把道具交给乙')

    def test_only_changes_or_corrections_reach_the_brief(self):
        self.cast = [dict(id='actor', displayName='甲', prompt='外貌')]
        self.cast_edit = False
        self.plan()
        self.assertNotIn('角色校订', self.attempts[-1]['input']['已选定']['A'])
        self.cast_edit = True
        self.plan()
        self.assertEqual(self.attempts[-1]['input']['已选定']['A']['角色校订'], '把道具交给乙')

    def test_one_role_gets_one_staging_field_for_every_view(self):
        self.cast = [dict(id='actor', displayName='甲', prompt='人类')]
        self.options['note'] = '并排画出同一人的正面、侧面和背面。'
        self.plan()
        review = self.attempts[1]['schema']['properties']
        self.assertEqual(review['组1']['properties']['staging']['required'], ['角色1'])
        self.assertEqual(self.attempts[2]['input']['待核角色']['A']['角色位置'], ['扶住车门'])
        self.assertEqual(len(self.attempts),4)

    def test_short_alternative_title_needs_no_extra_request(self):
        self.titles = {'A': '曦', 'B': '这个标题实在是太长', 'C': '晚风'}
        cards = self.plan()
        self.assertEqual([c['title'] for c in cards], ['曦', '余晖', '晚风'])
        self.assertEqual(self.calls, [])
        self.assertEqual(sum('已选定' in f['input'] for f in self.attempts), 1)
        self.assertEqual(len(self.attempts), 3)

    def test_better_original_can_win_after_reroll(self):
        self.actions = {'A': 'redraw'}
        self.choose_rival = {'A'}
        cards = self.plan()
        self.assertEqual(cards[0]['audit']['variant'], 1)
        self.assertEqual(cards[0]['materials'][1]['id'], '待换0')

    def test_second_review_cannot_trigger_another_redraw(self):
        self.actions = {'B': 'fresh', 'C': 'skip'}
        self.final_actions = {'B': 'skip'}
        cards = self.plan()
        self.assertEqual([c['title'] for c in cards], ['A'])
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(self.calls[0]['mode'], 'fresh')
        self.assertEqual(self.calls[0]['locks'], [])
        self.assertEqual(len(self.attempts), 5)
        final = self.attempts[3]['schema']['properties']['B组9']['properties']
        self.assertEqual(final['action']['enum'], ['prefer','accept','skip'])
        self.assertNotIn('locks', final)
        self.assertNotIn('associate', final)

    def test_invalid_last_redraw_does_not_lose_accepted_cards(self):
        self.actions = {'B': 'fresh', 'C': 'skip'}
        self.final_actions = {'B': 'redraw'}
        cards = self.plan()
        self.assertEqual([c['title'] for c in cards], ['A'])
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(len(self.attempts), 6)
        self.assertIn('B组9.action', self.attempts[4]['instruction'])

    def test_stop_after_model_reply_never_sends_next_request(self):
        self.actions = {'B': 'redraw'}
        def check():
            if len(self.attempts) == 4:
                raise studio.PlanStopped()
        with self.assertRaises(studio.PlanStopped):
            self.plan(check)
        self.assertEqual(len(self.attempts), 4)
        self.assertEqual(len(self.calls), 1)

    def test_stop_through_studio_preserves_previous_deck_and_releases_planning(self):
        entered, release = threading.Event(), threading.Event()
        def planning(_root, _options, _progress, _observe, _ask, _ocs, check_stop):
            entered.set()
            self.assertTrue(release.wait(3))
            check_stop()
            self.fail('stopped planning continued')
        session=studio.Studio(self.root,None,None,None)
        old=[dict(id='old',characters=[],title='上一张')]
        session.update(cards=old)
        with patch.object(studio,'plan',side_effect=planning):
            session.start('plan',self.options)
            self.assertTrue(entered.wait(3))
            try:
                state=session.start('stop-plan',{})
                self.assertTrue(state['stopping'])
            finally:
                release.set()
            until=time.monotonic()+3
            while session.public()['phase']=='planning' and time.monotonic()<until:
                time.sleep(.01)
        self.assertEqual(session.public()['phase'],'ready')
        self.assertEqual(session.state['cards'],old)
        self.assertEqual(session.public()['message'],'已停止抽牌')

    def test_exploration_uses_only_the_source_card_and_its_original_note(self):
        self.options.update(note='远处是灯塔', planner='test-channel-A', plannerStream=False)
        cards = self.plan()
        source = cards[0]
        source.update(style='ink', styleName='墨色', image='saved', imagePath='old.png')
        self.attempts.clear()
        session = studio.Studio(self.root,self.model.ask,None,None)
        settings = dict(self.options, note='下一次普通抽牌', preset='different')
        session.update(cards=cards, phase='ready', options=settings)
        session.start('explore', dict(id=source['id'], mode='reframe', brief='刚编辑的画面'))
        until = time.monotonic()+3
        while session.public()['phase']=='planning' and time.monotonic()<until:
            time.sleep(.01)
        data = session.public()
        self.assertEqual(data['phase'], 'ready', data.get('message'))
        first = data['cards'][0]
        self.assertEqual(first['previousId'], source['id'])
        self.assertNotEqual(first['coverId'], source['coverId'])
        self.assertEqual(first['style'], 'ink')
        self.assertNotIn('image', first)
        self.assertNotIn('previous', first)
        self.assertNotIn('old.png', str(data))
        self.assertEqual(data['options'], settings)
        self.assertEqual([c['id'] for c in data['cards'][1:]], [c['id'] for c in cards[1:]])
        scout = self.attempts[0]['input']
        self.assertEqual(scout['待选方向'], ['A'])
        self.assertEqual(scout['这次探索']['原画面参考'], '刚编辑的画面')
        self.assertEqual(scout['用户要求'], '远处是灯塔')
        self.assertNotIn('下一次普通抽牌', str(self.attempts))
        self.assertNotIn('刚编辑的画面', str(self.attempts[-1]['input']))
        # Reopening the application must preserve both the drawing and the edited text.
        session = studio.Studio(self.root,None,None,None)
        previous = session.start('switch',dict(id=first['id'],brief='又改了一笔'))['cards'][0]
        self.assertEqual(previous['image'], 'saved')
        self.assertEqual(previous['coverId'], source['coverId'])
        self.assertEqual(previous['brief'], '刚编辑的画面')
        self.assertEqual(session.image(source['id']), Path('old.png'))
        current = session.start('switch',dict(id=source['id']))['cards'][0]
        self.assertEqual(current['brief'], '又改了一笔')
        self.assertEqual(current['coverId'], first['coverId'])
        self.assertNotIn('previous', session.state['cards'][0]['previous'])
        self.attempts.clear()
        self.plan()
        self.assertNotIn('这次探索', self.attempts[0]['input'])
        self.assertNotIn('刚编辑的画面', str(self.attempts))

    def test_covers_are_distinct_and_survive_edits_and_restart(self):
        session = studio.Studio(self.root, None, None, None)
        deck = [dict(id=k, title=k, characters=[]) for k in 'ABC']
        session.update(cards=deck)
        covers = [c['coverId'] for c in session.public()['cards']]
        self.assertEqual(len(set(covers)), 3)
        self.assertTrue(set(covers) <= set(studio.COVER_IDS))
        session.start('edit', {'id':'B', 'brief':'更改要求'})
        restored = studio.Studio(self.root, None, None, None)
        self.assertEqual([c['coverId'] for c in restored.public()['cards']], covers)

    def test_legacy_deck_keeps_its_content_and_repairs_missing_or_duplicate_art(self):
        session = studio.Studio(self.root, None, None, None)
        cards = [dict(id=k, title=k, brief='原要求', characters=[]) for k in 'ABC']
        for old in (cards, [dict(c, coverId=n) for c, n in zip(cards, [99, 7, 7])]):
            session.path.parent.mkdir(exist_ok=True)
            session.path.write_text(json.dumps(dict(phase='ready', cards=old)), encoding='utf-8')
            first = studio.Studio(self.root, None, None, None).public()['cards']
            self.assertEqual(first, studio.Studio(self.root, None, None, None).public()['cards'])
            self.assertEqual([c['brief'] for c in first], ['原要求']*3)
            covers = {c['coverId'] for c in first}
            self.assertEqual(len(covers), 3)
            self.assertTrue(covers <= set(studio.COVER_IDS))
        self.assertEqual(first[1]['coverId'], 7)

    def test_bold_accepts_the_new_expression_over_a_cosmetic_preference(self):
        self.options['note'] = '窗外仍要下雨'
        original = self.plan()[0]
        original['brief'] = '编辑后的原案，窗玻璃蒙着一层雾。'
        self.assertNotIn('repeats', self.attempts[1]['schema']['properties']['组1']['properties'])
        self.attempts.clear()
        self.options = studio.exploration_options(original, dict(mode='bold'), self.options)
        self.changes = {'组1':'表面变化'}
        self.group_actions = {'组1':'prefer'}
        card, = self.plan()
        theme, scout, review, final = self.attempts
        self.assertEqual(theme['input']['原画面'], original['brief'])
        self.assertNotIn('编辑后的原案', str(scout))
        self.assertNotIn('编辑后的原案', str(review))
        self.assertEqual(review['input']['这次探索']['旧办法'], '趴在窗边')
        for step in (scout, review):
            self.assertEqual(step['input']['这次探索']['想传达的主题'], '雨天难得的安静')
            self.assertEqual(step['input']['用户要求'], '窗外仍要下雨')
        self.assertIn('onTheme', review['schema']['properties']['组1']['properties'])
        self.assertNotIn('初衷', str(review['input']))
        self.assertNotIn('编辑后的原案', str(final['input']))
        self.assertNotIn('趴在窗边', str(final['input']))
        self.assertEqual(final['input']['已选定']['A']['看画时的感受'], '雨天难得的安静')
        self.assertEqual(card['audit']['variant'], 4)
        self.assertEqual(card['origin']['note'], '窗外仍要下雨')
        self.assertEqual(self.calls, [])

    def test_bold_drift_gets_one_unlocked_refill_then_can_be_declined(self):
        source = self.plan()[0]
        self.attempts.clear()
        self.options = studio.exploration_options(source, dict(mode='bold'), self.options)
        self.changes = {'组1':'偏题', '组4':'表面变化', 'A组9':'表面变化','A组1':'偏题'}
        with self.assertRaises(studio.NoSelection):
            self.plan()
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(self.calls[0]['mode'], 'fresh')
        self.assertEqual(self.calls[0]['locks'], [])
        self.assertTrue(all('已选定' not in f['input'] for f in self.attempts))
        self.assertEqual(self.attempts[3]['input']['这次探索'], self.attempts[1]['input']['这次探索'])
        self.assertEqual(self.attempts[4]['input']['这次探索']['旧办法'], '趴在窗边')

    def test_bold_can_complete_a_refill_with_an_oc_within_the_existing_limit(self):
        self.cast = [dict(id='a', displayName='蓝', prompt='蓝发')]
        source = self.plan()[0]
        self.attempts.clear()
        self.options = studio.exploration_options(source, dict(mode='bold'), self.options)
        self.changes = {'组1':'表面变化','组4':'偏题'}
        result, = self.plan()
        self.assertEqual(result['audit']['approvedRound'], 2)
        self.assertEqual(len(self.attempts), studio.MAX_PLAN_CALLS)
        self.assertEqual(result['characters'], self.cast)
        self.assertIn('待核角色', self.attempts[-2]['input'])

    def test_exploration_actions_have_no_implicit_brief_or_stale_pins(self):
        source = self.plan()[0]
        source['brief'] = '本牌才有的意象'
        source['characters'] = [dict(id='a'), dict(id='b')]
        m = source['materials'][1]
        settings = dict(self.options, note='别的要求')
        for mode in studio.EXPLORATIONS:
            opts = studio.exploration_options(source, dict(mode=mode,keep=[m['id']]), settings)
            self.assertEqual(opts['cast'], ['a','b'])
            self.assertEqual(opts['note'],'')
            self.assertEqual('原画面参考' in opts['explore'], mode in ('reframe','mood','bold'))
            self.assertEqual(opts['exploring']['keep'], [m['id']] if mode == 'keep' else [])
            if mode == 'fresh':
                self.assertFalse(opts['explore'])
        for keep in ([],['invalid']):
            with self.assertRaisesRegex(ValueError, '当前牌'):
                studio.exploration_options(source,dict(mode='keep',keep=keep),settings)

    def test_rejected_exploration_does_not_replace_the_source_or_its_previous_version(self):
        cards = self.plan()
        session = studio.Studio(self.root, self.model.ask, None, None)
        session.update(options=dict(self.options,planner='test-channel-A',plannerStream=False),cards=cards,phase='ready')
        saved = json.dumps(session.state['cards'])
        self.omitted = {'A','B','C'}
        session.start('explore',dict(id=cards[1]['id'], mode='fresh'))
        until = time.monotonic()+3
        while session.public()['phase']=='planning' and time.monotonic()<until:
            time.sleep(.01)
        self.assertEqual(session.public()['phase'],'empty')
        self.assertEqual(json.dumps(session.state['cards']), saved)

    def test_commission_names_include_known_pronouns_without_guessing(self):
        self.assertEqual(studio.role_label(dict(displayName='蓝', genderHint='girl')), '蓝（她）')
        self.assertEqual(studio.role_label(dict(displayName='白', genderHint='boy')), '白（他）')
        self.assertEqual(studio.role_label(dict(displayName='黑', genderHint='unknown')), '黑')

    def test_correction_keeps_raw_oc_text_out_of_the_commission_but_not_the_cast_check(self):
        self.cast = [dict(id='a', displayName='蓝', prompt='专属原始描述')]
        self.plan()
        self.assertIn('专属原始描述', str(self.attempts[-2]['input']))
        self.assertNotIn('专属原始描述', str(self.attempts[-1]['input']))
        self.assertEqual(self.attempts[-1]['input']['已选定']['A']['角色'], ['蓝'])

    def test_one_repair_is_counted_and_does_not_advance_sampling(self):
        self.actions = {'B': 'redraw'}
        self.invalid = {2, 5}
        self.assertEqual(len(self.plan()), 3)
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(len(self.attempts), 7)
        self.assertEqual(self.attempts[1]['input'], self.attempts[2]['input'])
        self.assertEqual(self.attempts[4]['input'], self.attempts[5]['input'])
        requests = [e for e in self.log[-1] if e['kind'] == 'model']
        self.assertEqual(len(requests), 7)
        self.assertEqual([e['usage'] for e in requests], [self.usage] * 7)

    def test_unreadable_review_stops_after_one_repair_without_splitting(self):
        self.invalid = {2, 3}
        with self.assertRaisesRegex(ValueError, '校正机会已用完'):
            self.plan()
        self.assertEqual(self.attempts[1]['input'], self.attempts[2]['input'])
        self.assertEqual(len(self.attempts), 3)
        self.assertFalse(self.calls)

    def test_repeated_invalid_response_stops_without_writing(self):
        self.invalid = {1, 2}
        with self.assertRaisesRegex(ValueError, '校正机会已用完'):
            self.plan()
        self.assertEqual(len(self.attempts), 2)

    def test_fixed_rule_scope_and_mentioned_rule(self):
        options=dict(preset='3',scope='common',note='')
        rules={str(i):f'自由创作 · 方案{i}号' for i in range(10)}
        self.assertEqual(studio.sample_batches(rules, options),[dict(rule='3',scope='common',size=24)])
        result=studio.sample_batches(rules,dict(preset='',scope='',note='我想用方案8号'))
        self.assertIn('8',{r['rule'] for r in result})
        self.assertEqual(sum(r['size'] for r in result),24)

    def test_automatic_deal_spreads_presets_across_families_without_ignoring_a_request(self):
        rules = {str(i):f'换装 · 第{i}套' for i in range(15)}
        rules.update(scene='生活 · 场景', pose='人物 · 动作')
        result = studio.sample_batches(rules, dict(preset='', scope='', note='试试第9套'))
        self.assertEqual({b['rule'] for b in result}, {'9','pose','scene'})

    def test_free_draw_skips_enabled_restricted_category_even_when_mentioned(self):
        rules = [dict(id=key, name=title, settings=dict(categories=dict(restricted=dict(enabled=enabled))))
                 for key, title, enabled in [('r', '日常', False), ('x', '夜色', True)]]
        (self.root/'idea-library.json').write_text(json.dumps(dict(rulePresets=rules)), encoding='utf-8')
        self.options['note'] = '夜色'
        self.plan()
        batches = studio.engine.call_args_list[0].args[1]['batches']
        self.assertEqual(batches, [dict(rule='r', scope=s, size=12) for s in ('common', 'reviewed')])

    def test_outfit_references_require_an_explicit_rule_even_when_named_in_the_note(self):
        rules = [dict(id='r', name='日常', settings={}),
                 dict(id='ref', name='服装参考', settings=dict(categories=dict(cosplay=dict(enabled=True))))]
        (self.root/'idea-library.json').write_text(json.dumps(dict(rulePresets=rules)), encoding='utf-8')
        self.options['note'] = '服装参考'
        for preset, expected in [('', 'r'), ('ref', 'ref')]:
            self.options['preset'] = preset
            studio.engine.reset_mock()
            self.plan()
            batches = studio.engine.call_args_list[0].args[1]['batches']
            self.assertEqual({b['rule'] for b in batches}, {expected})

    def test_design_includes_an_original_look_in_the_brief_and_leaves_cast_options_alone(self):
        rules = [dict(id=studio.DESIGN_RULE, name='人物 · 原创角色设计', settings=dict(count=1,useOC=False))]
        (self.root/'idea-library.json').write_text(json.dumps(dict(rulePresets=rules)), encoding='utf-8')
        def design_candidates(root, op):
            result = self.engine(root, op)
            for v in result['cards']:
                v['rule'] = studio.DESIGN_RULE
            return result
        studio.engine.side_effect = design_candidates
        self.direction = '认得出的衣装和配色'
        self.options.update(preset=studio.DESIGN_RULE, noCast=False, cast=['a','b'])
        original = self.options.copy()
        self.opening = '一位爱修伞的旅人。'
        self.look = '短银发，眼尾下垂，穿靛蓝色短外套。'
        for note in ['', '爱修伞的旅人']:
            self.options['note'] = note
            cards = self.plan()
            self.assertTrue(all(card['brief'] == (self.opening if note else '') + self.look + self.brief for card in cards))
            self.assertTrue(all(not card['characters'] for card in cards))
            self.assertEqual(self.attempts[-1]['input']['已选定']['A']['预设参考'], self.direction)
            self.assertEqual(self.attempts[-1]['input']['用户要求'], note)
            self.assertEqual(self.options, dict(original,note=note))
            request = studio.engine.call_args.args[1]
            self.assertEqual(request['cast'], [])
            self.assertTrue(request['noCast'])

    def test_selected_cast_must_match_explicit_rule_count(self):
        rules = [dict(id='r', name='双人合影', settings=dict(count=2))]
        (self.root/'idea-library.json').write_text(json.dumps(dict(rulePresets=rules)), encoding='utf-8')
        self.options.update(preset='r', noCast=False, cast=['甲'])
        with self.assertRaisesRegex(ValueError, '双人合影.*需要 2 位角色.*已选 1 位'):
            self.plan()
        studio.engine.assert_not_called()

    def test_free_draw_filters_by_count_only_with_an_explicit_cast(self):
        rules = [dict(id='r', name='日常'), dict(id='solo', name='单人', settings=dict(count=1)),
                 dict(id='pair', name='双人合影', settings=dict(count=2))]
        (self.root/'idea-library.json').write_text(json.dumps(dict(rulePresets=rules)), encoding='utf-8')
        for no_cast, cast, expected in [(False, ['甲'], {'r', 'solo'}), (False, ['甲','乙'], {'r', 'pair'}),
                                       (True, ['甲'], {'r', 'solo', 'pair'}), (False, [], {'r', 'solo', 'pair'})]:
            self.options.update(noCast=no_cast, cast=cast, note='双人合影')
            studio.engine.reset_mock()
            self.plan()
            batches = studio.engine.call_args_list[0].args[1]['batches']
            self.assertEqual({b['rule'] for b in batches}, expected)

    def test_restricted_draw_requires_explicit_rule_and_respects_common_only(self):
        rules = {'x': '夜色'}
        with self.assertRaisesRegex(ValueError, '没有可用'):
            studio.sample_batches(rules, self.options, {'x'})
        for scope in ('', 'reviewed'):
            batches = studio.sample_batches(rules, dict(preset='x', scope=scope), {'x'})
            self.assertEqual(batches, [dict(rule='x', scope='reviewed', size=24)])
        with self.assertRaisesRegex(ValueError, '常用精选.*全部已审核'):
            studio.sample_batches(rules, dict(preset='x', scope='common'), {'x'})
