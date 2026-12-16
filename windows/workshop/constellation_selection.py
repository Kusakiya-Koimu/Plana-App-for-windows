"""Rank real draws, review the finalists independently and repair only weak directions."""
from itertools import product
from random import shuffle

from constellation_clients import INTEGER, TEXT, array, object_type
from constellation_scenes import OPEN_SCENES

KEYS = ('A', 'B', 'C')
BOOL = {'type': 'boolean'}
CAST_GUIDANCE = ('按顺序分清角色。造型看整体能否认出本人，不必逐项还原原词。'
                 '服装、发型、妆饰或局部幻想特征可为本次表达变化。变化要有意思，保留这个人物最有辨识度的地方。'
                 '分清原有特征和临时造型，别换人或加替身，不必每次都变装。')
LAYOUT = ('候选每行一组，首栏是原组号，配置编号用来查预设、范围和人数。只从用户要求读取指定条件，空白即无附加要求。'
          '用户的每项要求和指定变化逐幅照办，优先于预设。分清人物归属、人数与各自的动作。不同视图仍可为同一人。'
          '按本组构思，不串组。素材名前是用途，★为必抽或指定保留项。其余可取舍，允许补充必要细节。')
USER_NOTE = '用户指定的日常条件可以自然满足，不用每项都拿来推动剧情。逐人核对各自的衣着、动作和视线，别把各自拥有的合并或另作他用。'
SCENE_SEED = ('★构思原案是灵感起点，保住可辨认的核心情境和主要动作，另找有意味的瞬间。'
              '妨碍表达的附带动作、装饰或特效可以去掉。别照抄原句或换成无关题材。')
QUALITY = ('先问为什么值得画。让人凭画面感到具体的心情、关系、奇想的妙处或形色质感的美，'
           '不必编故事、讲道理。换掉题目、拿走解释，仍要有可感的东西。')
SCOUT = (LAYOUT + QUALITY +
         '先写 aim，一句朴素的人话，说出想让观众感到什么、这件事哪里打动你。别把普通动作换成漂亮比喻。'
         '再写 sketch，挑一个观众看得见的发现来传达它，用一两句写清这幅静画。复审看不到 aim。'
         '先越过最容易想到的摆法。人真在这里，除了站在旁边看，还会不自觉地怎么做？'
         '也可以从听觉、触感、距离或形色入手。挑贴切的一点，让它改变姿势、取景或光色。'
         '动作要自然、能同时做到。大形就能传情，局部再有惊喜。别靠精密机关、前后剧情或硬凑物件。'
         'picks 按方向字母分栏，每栏独立列出 0 到 {limit} 份提案，最想画的排前面，candidate 填原组号。'
         '把首选并排想一遍。去掉道具和背景，若人物的姿态和心情都雷同，换个切入点。遵守用户的共同主题。首选不重复。{alternatives}'
         '没有合意的填空数组，不必凑数。全空时 reason 简述原因，值得换批就 retry=true。')
EDITOR = (LAYOUT + QUALITY +
          '把每组当作陌生人第一次看见的静画，别替作者圆场。同组多稿只留最好的一份。'
          'proof 留住草案里最传神的细节。少了哪一点就会退回普通摆拍？写成一句能照着画的画面，具体到物件和人的反应。'
          '先把难画的机关改成自然的动作。按最终保留的画面逐项核实，先记事实再评好坏。'
          'join 看物件是否从画或屏幕内部伸到外部，或让分处两层空间的东西跨过边界接成一体。有就填 true，无论多美。'
          '普通遮挡、平面版式、自然经过门窗或用户点名要的效果不算。'
          'dependency 仍靠精准对齐、定格变形过程才能读懂，填「精确机关」。'
          '同一只手同时干两件事、把不能抓握的部位当手指用等，填「动作勉强」。'
          '若必须知道前因后果、先后顺序或听作者解说才有意思，填「画外解释」。'
          '直接看得出情绪、关系或形色的妙处，细节画偏一点也成立，才填「画面本身」。普通接触不必分毫不差。'
          'impression 只凭能看清的大形、神态、光色还读得出什么？一句口语，读不出就留空。'
          'focus 指出亮点或放弃理由。action 仅 join=false 且「画面本身」才可 accept，清楚又有独到发现再 prefer。不必留足数量。'
          'rendering 按本行素材顺序从 1 逐项对应，键只用数字。每项用短语落实该素材的内容或画法，舍弃的留空。'
          '★必须保留，有内容素材至少留一项内容。staging 按本组名单顺序从 1 编号，逐人简写位置、朝向和动作对象。'
          '各栏都在画 proof 的同一瞬间。别再设计另一套动作。'
          '落选也要逐项保留字段，未用的文字填空字符串，列表填空数组。')


def essential(token):
    return token.get('requiredBy') or token.get('pinned') or token.get('categoryId') in (
        'scene_ideas', 'outfit_ideas', 'cosplay', 'restricted')


# Short definitions stay with the candidate. They do not edit the library or the card.
CLARIFICATIONS = {
    ('interactions', '间接接吻'): '两人先后用到物品的同一处，一人刚松开，另一人正要接',
    ('viewpoint', '垂直俯拍'): '镜头竖直朝下，天空和地平线都在画外',
}


def caption(token, purposes):
    label = token['label']
    if token.get('sceneSeed'):
        return '★构思原案·' + OPEN_SCENES.get(label, label)
    category = token.get('categoryId')
    if not token.get('pinned'):
        meaning = CLARIFICATIONS.get((category, label))
        if meaning:
            label += '（' + meaning + '）'
        elif category == 'outfit_ideas':
            label = label.replace('滚边', '缝边饰条')
    role = purposes.get(category) or token.get('categoryName')
    return ('★' if essential(token) else '') + (f'{role}·' if role else '') + label


def picked(items, positions):
    return [items[n - 1] for n in dict.fromkeys(positions)]


def role_label(character):
    pronouns = {'girl': '（她）', 'boy': '（他）'}
    return character['displayName'] + pronouns.get(character.get('genderHint'), '')


def selection_view(groups, options, presets, *, ranges=None):
    profiles, roster, directions, settings = {}, {}, {}, {}
    # Random groups can feature many OCs. Name them in each row so similar
    # appearances are not confused when the model looks up a profile.
    forms = {c['id'] for group in groups.values() for v in group for c in v['card']['characters']}
    # In the first pass a large group can bring 144 different profiles.
    # If only a few tags fit, shortlist by name; finalists get a closer look.
    profile_limit = 400 if options.get('cast') else min(160, 3840 // max(1, len(forms)))
    names_only = len(forms) > (48 if ranges is not None else 18)
    suggestions, limits = {}, {}
    has_related = any(v['related'] for group in groups.values() for v in group)
    has_cast = bool(forms)
    for key, variants in groups.items():
        rows = []
        for group_no, v in enumerate(variants, 1):
            card = v['card']
            cast = []
            for c in card['characters']:
                if names_only:
                    cast.append(role_label(c))
                    continue
                ident = c['id']
                if ident not in roster:
                    ref = len(roster) + 1
                    # One fixed cast never needs to repeat the names on every row.
                    if len(forms) > len(card['characters']):
                        ref = f"{ref}·{c['displayName']}"
                    roster[ident] = ref
                    profiles[ref] = [c['displayName'], c['prompt'][:profile_limit]]
                cast.append(roster[ident])
            name, scope = presets[v['rule']], v['scope']
            setup = (name, scope, card['count'])
            number = settings.setdefault(setup, len(settings)+1)
            if card.get('direction'):
                suggestions[number] = card['direction']
            boundary = (ranges or {}).get(v['rule'] + ':' + scope)
            if boundary:
                limits[name + '/' + scope] = boundary
            purposes = options.get('purposes', {}).get(v['rule'], {})
            row = [group_no, number, [caption(t, purposes) for t in card['tokens']]]
            if has_related:
                row.append([t['label'] for t in v['related']])
            if has_cast:
                row.append(cast)
            rows.append(row)
        directions[key] = rows
    adaptable = any(t.get('sceneSeed') for group in groups.values() for v in group for t in v['card']['tokens'])
    return {'用户要求':options['note'], **({'任务':options['task']} if options.get('task') else {}),
            **({'原案可调整':True} if adaptable else {}), **({'这次探索': options['explore']} if options.get('explore') else {}),
            **({'角色资料':profiles} if profiles else {}),
            '抽取配置':{n:{'预设':name, '范围':scope, '出镜人数':count}
                        for (name,scope,count),n in settings.items()},
            **({'各配置的预设参考':suggestions} if suggestions else {}),
            **({'可抽范围':limits} if limits else {}),
            '每组各栏':['组号','配置编号','抽取素材'] + (['可选联想'] if has_related else []) +
                       (['角色姓名' if names_only else '角色编号'] if has_cast else []), '候选':directions}


def guidance(data):
    counts = {cfg['出镜人数'] for cfg in data['抽取配置'].values()}
    group = ''
    if len(counts) == 1 and min(counts) >= 3:
        group = (f'每幅都是{min(counts)}人群像。先交代全组怎样参与同一件事，再突出一两个人的动作与其他人的呼应。'
                 '给全组留出空间，不要用一个人的特写代替群像。')
    return (group + (USER_NOTE if data['用户要求'] else '') +
            ('先设计人物。让轮廓、配色、穿戴细节显出这个人平时怎样生活。'
             '各方案换人，画面里只出现这一个人，不靠他人互动或复杂情节。' if '任务' in data else '') +
            (SCENE_SEED if data.get('原案可调整') else '') +
            ('按本组名单分配动作，括号内的代词不属于姓名。外貌另行核对，别凭名字猜。'
             if '角色姓名' in data['每组各栏'] else '') +
            (CAST_GUIDANCE if '角色资料' in data else ''))


def shortlist(groups, slots, data, decide, *, bold):
    proposal = object_type(candidate=INTEGER, aim=TEXT, sketch=TEXT)
    schema = object_type(picks=object_type(**dict.fromkeys(slots, array(proposal))), reason=TEXT, retry=BOOL)
    data['待选方向'] = list(slots)
    # Reviewing six large groups can consume the budget before their full OC check.
    large_cast = '角色姓名' in data['每组各栏'] and max(r['出镜人数'] for r in data['抽取配置'].values()) >= 5
    limit = 1 if large_cast else 2
    instruction = SCOUT.format(limit=limit, alternatives='' if large_cast else '同组可在一栏试两种画法。')
    instruction += guidance(data) + '互动的配角也算出镜，单人时对方可在画外。'
    if bold:
        instruction += ('只保留「想传达的主题」，用新抽的内容另画一件事。除用户明确要求外，请绕开「旧办法」及其同类，连配景也不照搬。'
                        '如果两个点子只是换了物件、表情或场地，继续换一种表达。先从一个可见的发现入手。'
                        '若主题里有人在意另一个对象，画出他为对方做的一件事。画面里留一个有说服力的动作或痕迹，遮住表情也能读出心意。'
                        '设计题可以另想一套轮廓与用途。若有两份提案，让两件不同的事各自传达这个主题。')
    if data['用户要求']:
        instruction += ('用户点明的题材要直接画进每个 sketch，写出认得出它的细节，不能只在 aim 里提到。'
                        '别让抽到的其他题材盖过它。与指定内容冲突的组不选。')
    if '角色资料' in data:
        instruction += '想想这个角色与普通人做同一件事时，什么地方会不一样。自然才用。'
    if len(slots) > 1 and ('角色姓名' in data['每组各栏'] or
                           len(data.get('角色资料', {})) > max(row['出镜人数'] for row in data['抽取配置'].values())):
        instruction += '随机出场的人物有多种合适选择时，优先让不同的人物出场。不要为换人勉强选画面。'
    if '共用' not in groups:
        instruction += '分栏补抽时每个方向只能选本栏组号。'

    def validate(answer):
        nominations, ideas = {}, []
        first_slot = {}
        for k in slots:
            proposals = answer['picks'][k]
            if len(proposals) > 2:
                raise ValueError(f'{k} 最多提名两份草案，也可以不选。')
            table = groups[k] if k in groups else groups['共用']
            for p in proposals[:limit]:
                n = p['candidate']
                if not 1 <= n <= len(table):
                    raise ValueError(f'{k} 栏没有组号 {n}。candidate 只能填本栏 1 到 {len(table)} 的实际组号。'
                                     f'picks 只填 {", ".join(slots)}，不选的栏填 []，说明写在 reason。')
                aim, sketch = p['aim'].strip(), p['sketch'].strip()
                if not aim or not sketch:
                    raise ValueError(f'{k} 每份提名都要有创作意图和具体画面草案。')
                v = table[n-1]
                # A narrow brief may fit just one draw. Review different takes on it together.
                target = first_slot.setdefault(n, k) if '共用' in groups and k not in nominations else k
                # The draw log may show intent, the independent reviewer only gets sketches.
                ideas.append(f'{k}组{n} · {aim}')
                variants = nominations.setdefault(target, {})
                variants.setdefault(n, dict(v, sketch=[]))['sketch'].append(sketch)
        if not nominations and not answer['reason'].strip():
            raise ValueError('本批落选请说明原因。')
        return nominations, ' '.join(ideas) or answer['reason'].strip(), answer['retry']
    return decide('初选素材组合', instruction, data, schema, validate, max_output=4600)


def staging_keys(card):
    label = '角色' if card['characters'] else '人物'
    return [f'{label}{i+1}' for i in range(card['count'])]


def material_caption(token):
    if token.get('categoryName'):
        if token.get('sceneSeed'):
            return token['categoryName']
        label = token['label']
        names = token.get('names', {})
        english = names.get('en', '')
        # A short gloss helps the planner disambiguate a term without replaying a source prompt.
        if label == names.get('zh') and english and len(english) <= 48 and ',' not in english:
            label += f'（{english.replace("_", " ")}）'
        return f"{token['categoryName']}·{label}"
    return token['label']


def optional_topics(tokens):
    # Once a core subject is fixed, check that the sketch actually uses its optional companions.
    themes = [(i, t) for i, t in enumerate(tokens) if t.get('group') == 'theme']
    if not any(essential(t) for _, t in themes):
        return {}
    return {t['label']: i for i, t in themes if not essential(t)}


def review(nominations, data, decide, *, shared, approved, bold):
    last_round = '最后一次补抽' in data
    priority = ['prefer', 'accept', 'skip'] if last_round else ['prefer', 'accept', 'redraw', 'fresh', 'skip']
    instruction = guidance(data)
    if bold:
        instruction += ('「旧办法」只用来查重，不能往新稿里补。focus 简述原来和现在分别靠什么传情。'
                        'repeats 判断去掉表情、机位和光色修饰后，是不是还在做原来那件事。换场地、同类物件或再叠一个动作仍算重复。'
                        '造型或形式为主时比较核心设计。忽略用户明确指定不变的部分。'
                        'onTheme 判断只看新画面，是否读得出同样的心意、关系或设计趣味。仅有宽泛情绪相似、需要额外解释都填 false。'
                        '确认动作对象和用途合情理，位置远近允许接触。仅 repeats=false 且 onTheme=true 才可入选。')
    if any(c['出镜人数'] >= 3 for c in data['抽取配置'].values()):
        instruction += '群像入选时 staging 每人都要写，哪怕只在旁观看也交代站位和反应，每人约十字。容不下全组的请放弃。'
    if last_round:
        instruction += '补抽已用完，任何不值得保留的组都用 skip。'
    else:
        instruction += ('核心本身成立但搭配勉强，用 redraw，locks 填保留的素材序号（从 1 起），需要联想才设 associate。'
                        '点子本身依赖精确机关或画外解释，换一组更有希望时用 fresh。明确不合题且不值得继续尝试用 skip。')
    has_related = '可选联想' in data['每组各栏']
    if has_related:
        instruction += 'related 只填本组确实采用的联想序号，从 1 起。'

    def reference(key, number):
        return f'组{number}' if shared else f'{key}组{number}'

    # Hide both the pairings and the scout's preference. Shared runners-up are assessed once.
    entries, sketches = {}, {}
    for key, variants in nominations.items():
        for row, (number, variant) in zip(data['候选'][key], variants.items()):
            row[0] = reference(key, number)
            entries.setdefault(row[0], (row, variant))
            sketches.setdefault(row[0], []).extend(variant['sketch'])
    rows = [row for row, _ in entries.values()]
    shuffle(rows)
    data['候选'] = rows
    data['画面草案'] = {row[0]: list(dict.fromkeys(sketches[row[0]])) for row in rows}
    if data.get('原案可调整'):
        instruction += '原案的 rendering 只写这次实际采用的动作和对象，写成一句短句。'
    note = data['用户要求']
    if note:
        instruction += ('先核对每组是否回应了用户的题目。与用户指定主题无关、无法兼顾的组用 skip，不要换题。'
                        '先填 namedEffect。若用户明确要求本组的跨界或精确衔接效果，在此逐字摘录那句用户原话。'
                        '这时按指定效果画清楚，可以入选，不能仅因衔接难而淘汰。没有指定这种效果的填空字符串。'
                        'join 按画面事实填。只要画中物的一部分越过画面边框，或把内外物件拼接成一个形体，就填 true。')
    schemas = {}
    extras = {ref: optional_topics(v['card']['tokens']) for ref, (_, v) in entries.items()}
    for row in rows:
        card = entries[row[0]][1]['card']
        indices = (str(i) for i in range(1, len(card['tokens']) + 1))
        optional = extras[row[0]]
        schemas[row[0]] = object_type(
            **({'inSketch':object_type(**dict.fromkeys(optional, BOOL))} if optional else {}),
            **({'namedEffect':TEXT} if note else {}), proof=TEXT, join=BOOL,
            dependency={'type':'string','enum':['精确机关','动作勉强','画外解释','画面本身']},
            impression=TEXT, focus=TEXT,
            **(dict(repeats=BOOL, onTheme=BOOL) if bold else {}),
            action={'type':'string','enum':priority},
            rendering=object_type(**dict.fromkeys(indices, TEXT)),
            staging=object_type(**dict.fromkeys(staging_keys(card), TEXT)),
            **({} if last_round else dict(locks=array(INTEGER), associate=BOOL)),
            **({'related':array(INTEGER)} if has_related else {}))

    if any(extras.values()):
        instruction = ('先填 inSketch。只读这一组的画面草案，逐件判断列出的可选内容实际出现了吗？明确画到或用户点名才填 true。'
                       '自然同义和能看出来的表情也算。没有就填 false，别临时补进 proof 或 staging。'
                       'rendering 保持全部数字键，只把舍弃的那一项写成空字符串。★项和画法照常写。' + instruction)

    def validate(answers):
        for ref, a in answers.items():
            _, variant = entries[ref]
            if not a['focus'].strip():
                raise ValueError(f'{ref} 请说明该组具体的优势或局限。')
            # Do not lock an unreadable premise into a reroll that only swaps accents.
            requested = a.get('namedEffect', '').strip()
            exact_scene = any(t.get('categoryId')=='scene_ideas' and not t.get('sceneSeed')
                              for t in variant['card']['tokens'])
            a['requested'] = bool(requested and requested in note)
            if exact_scene or a['requested']:
                if a['dependency']=='精确机关':
                    a['dependency'] = '画面本身'
            elif a['join']:
                a['dependency'] = '画内外穿越'
            problem = a['dependency'] if a['dependency'] != '画面本身' else ''
            if bold and not problem:
                if a['repeats']:
                    problem = '表面变化'
                elif not a['onTheme']:
                    problem = '偏题'
            if problem:
                a['focus'] = problem + ' · ' + a['focus']
                if a['action'] != 'skip':
                    a['action'] = 'skip' if last_round else 'fresh'
            if a['action'] == 'redraw':
                size = len(variant['card']['tokens'])
                if any(not 1 <= i <= size for i in a['locks']):
                    raise ValueError(f'{ref} 锁定序号必须来自本组素材。')
                # Locking every material without associations would only return the original.
                if not a['associate'] and len(set(a['locks'])) == size:
                    a['action'] = 'fresh'
                    a['focus'] += '（全部素材被锁定，改为按原预设整组补抽。）'
            if a['action'] not in ('prefer', 'accept'):
                continue
            if not a['impression'].strip() or not a['proof'].strip():
                raise ValueError(f'{ref} 入选组须填写 impression 和对应的可见画面 proof，做不到就放弃。')
            if any(not 1 <= i <= len(variant['related']) for i in a.get('related', [])):
                raise ValueError(f'{ref} 联想序号超出范围。')
            for field in ('rendering','staging'):
                keys = schemas[ref]['properties'][field]['required']
                details = [a[field][name].strip() for name in keys]
                if field == 'staging' and not all(details):
                    raise ValueError(f'{ref} 的 staging 要逐人填写，缺项请改选或放弃。')
                a[field] = details
            for label, index in extras[ref].items():
                if not a['inSketch'][label]:
                    a['rendering'][index] = ''
            tokens = variant['card']['tokens']
            pairs = list(zip(tokens, a['rendering']))
            if any(essential(t) and not detail for t, detail in pairs):
                raise ValueError(f'{ref} 的 rendering 须保留标★素材，无法采用请放弃。')
            themes = [detail for t, detail in pairs if t.get('group') == 'theme']
            if not any(themes or a['rendering']):
                raise ValueError(f'{ref} 的 rendering 至少保留一项内容，无内容类才可只留画面表现。')
            kept = {t['id'] for t, detail in pairs if detail}
            if any(r.get('sourceId') and r['sourceId'] not in kept for r in picked(variant['related'], a.get('related', []))):
                raise ValueError(f'{ref} 请取消已舍弃素材的联想。')

        def rank(decision):
            accepted = decision['action'] in ('prefer', 'accept')
            return (not (accepted and decision['requested']), priority.index(decision['action']))

        # At most two sketches per direction. Prefer distinct OCs only among
        # equally rated winners, keeping as many first choices as possible.
        finalists = {}
        for key, variants in nominations.items():
            scores = {n: rank(answers[reference(key, n)]) for n in variants}
            top = min(scores.values())
            finalists[key] = [n for n, score in scores.items() if score == top]

        def identities(variant):
            return [c.get('name', c['displayName']).strip().lower() for c in variant['card']['characters']]

        def repeats(numbers):
            cast = [name for a in approved.values() for name in identities(a['variant'])]
            changes = 0
            for key, n in zip(finalists, numbers):
                changes += n != finalists[key][0]
                if answers[reference(key, n)]['action'] in ('prefer', 'accept'):
                    cast.extend(identities(nominations[key][n]))
            return len(cast) - len(set(cast)), changes

        winners = min(product(*finalists.values()), key=repeats)
        choices = {}
        for (key, variants), number in zip(nominations.items(), winners):
            pair = {n:answers[reference(key, n)] for n in variants}
            best = pair[number]
            rejected = []
            for n, other in pair.items():
                if n != number:
                    tie = ''
                    if rank(best) == rank(other):
                        tie = '同档，沿用初选。' if number == finalists[key][0] else '同档，优先让不同的 OC 出场。'
                    rejected.append(f"第 {n} 组 · {tie}{other['focus'].strip()}")
            choice = choices[key] = dict(best, candidate=number, rejected=' '.join(rejected),
                                         action='accept' if best['action']=='prefer' else best['action'])
            if choice['action'] == 'accept':
                variant = variants[number]
                card = variant['card']
                tokens = [dict(t, sourceLabel=t['label'], label=detail) if t.get('sceneSeed') else t
                          for t, detail in zip(card['tokens'], choice['rendering']) if detail]
                choice['rendering'] = list(filter(None, choice['rendering']))
                variants[number] = dict(variant, card=dict(card, tokens=tokens))
        return choices
    return decide('试排与独立复审', EDITOR + instruction, data, object_type(**schemas), validate, max_output=4600)


def review_cast(choices, nominations, presets, note, decide):
    """Distinguish a fixable depiction from a material that changes a selected OC."""
    cards, schemas, profiles, roster = {}, {}, {}, {}
    assessment = object_type(**({'conflict': TEXT} if note else {}), how=TEXT, fits=BOOL)
    for key, choice in choices.items():
        index = choice['candidate']
        if choice['action'] != 'accept':
            continue
        variant = nominations[key][index]
        card = variant['card']
        if not card['characters']:
            continue
        for c in card['characters']:
            ref = roster.setdefault(c['id'], f"{len(roster)+1}·{c['displayName']}")
            profiles[ref] = c['prompt']
        materials = {f'素材{i}': [token['label'], rendering]
                     for i, (token, rendering) in enumerate(zip(card['tokens'], choice['rendering']), 1)}
        cards[key] = {
            '预设': presets[variant['rule']], '预设参考': card.get('direction', ''),
            '人数': card['count'],
            '角色': [roster[c['id']] for c in card['characters']],
            '关键画面': choice['proof'], '角色位置': choice['staging'], '素材': materials,
        }
        schemas[key] = object_type(
            materials=object_type(**dict.fromkeys(materials, assessment)),
            edit=BOOL, note=TEXT,
        )
    if not cards:
        return {}
    criterion = (
        '先逐项检查实际画法。conflict 只摘录这项画法直接违反的用户原话，没有就留空。'
        '哪怕只是叠穿、改色或临时变化，也检查用户是否要求这里维持原样。'
        '用户明确指定原样的部分有改动，一律 fits=false。仅在用户没有限定的部分，根据是否认得出本人判断。'
        if note else '涉及造型的项在 how 简述哪些辨识点还在。认得出就填 true，不能仅因原词没有或不同就否决。')
    reviews = decide('核对入选画面的角色形态',
        '逐组只认本组角色栏的姓名，草稿串名时在 note 纠正。按角色原词核对身份、人数和动作归属，用户指定的变化优先。'
        '先找角色最容易认出的地方，再看所有变化叠在一起的效果。只改一处而其他鲜明特征仍在，通常可以认出。镜头外的特征不必露出。'
        '任何预设都可以为本次表现换衣、变发型、添妆饰或局部幻想特征，也允许临时长出能参与表演的部位。'
        '区分本次新添、原有配饰和真正的身体特征。独立的动物、幻想生物不是出镜人物，它们的特征不属于角色。'
        'materials 只按本组的素材键逐项答，每项已列出素材名和画法。不要按人物编号。无关外形或身份的项 fits=true，how 留空。'
        + criterion +
        'edit 默认 false，note 留空。动作表情、视角、使用原有特征不算变化。配角也是出镜人物，超出人数时用 note 把对方移到画外。'
        '留意动作是否做得到。姿态勉强时优先改用自然的姿势，临时特征仍可以传达神态。'
        '外观或穿着确有变化，或需要指出局部错误才用 edit=true。能修正的项仍填 fits=true，保住原来的巧思。'
        'note 直接写给画师，一句说清谁怎么变，不列原有特征、备选或核对理由。'
        + ('用户明确指定不变的部分有改动，或者必须换人、混淆人数、保留该项便认不出本人，填 fits=false，how 写明原因。'
           if note else '必须换人、混淆人数或保留该项便认不出本人且无法修正，才将冲突项填 false，how 写原因。'),
        {'用户要求': note, '角色原词':profiles, '待核角色': cards}, object_type(**schemas), lambda answer: answer, max_output=4600)
    result = {}
    for key, review in reviews.items():
        # A model can quote a condition it satisfied. Only its verdict requests a redraw.
        conflicts = {int(i.removeprefix('素材')): item['how'] for i, item in review['materials'].items() if not item['fits']}
        adjustment = review['note'] if review['edit'] else ''
        result[key] = {'replace': list(conflicts), 'note': '、'.join(conflicts.values()) or adjustment}
    return result


class NoSelection(ValueError):
    pass


def distill_theme(options, decide):
    def validate(answer):
        used, theme = answer['used'].strip(), answer['theme'].strip()
        if not used or not theme:
            raise ValueError('请分开填写原来的画法和想传达的主题。')
        return {'想传达的主题': theme, '旧办法': used}

    return decide('提炼这张牌的主题',
        options['explore']['方式'] +
        '把原画面拆成两项。used 用一个短语概括原来靠哪一类动作或造型传达它，换了同类物件也能概括进去。'
        'theme 只说为什么值得画。用一句朴素的短话说清谁在意谁、心情里特别的一层或关系里的反差。'
        '设计或形式为主时可写独特的美感，不强加故事。抽掉道具、地点、可见动作，换一件事，theme 仍应成立。',
        {'原画面': options['explore']['原画面参考'], '用户要求': options['note']},
        object_type(used=TEXT, theme=TEXT), validate, max_output=1200)


def select_combinations(pool, options, presets, execute, decide, record, status, ranges, batches, approved, can_refill):
    bold = options.get('exploring', {}).get('mode') == 'bold'
    if bold:
        # Keep the old brief out of the draft, including on a second attempt.
        options = dict(options, explore=distill_theme(options, decide))
    seen = {v['signature'] for v in pool}
    groups, slots = {'共用':pool}, ['A'] if options.get('exploring') else list(KEYS)
    seeds, wishes, adopted = {}, {}, set()
    last_reason = ''
    for round_no in (1, 2):
        def context(table, limits=None):
            data = selection_view(table, options, presets, ranges=limits)
            if limits is not None:
                avoid = options.get('avoidBriefs', []) + [a['proof'] for a in approved.values()]
                if avoid:
                    data['避开已定画面'] = avoid
            if limits is not None and wishes:
                data['需要改善'] = '重新找一件能传达主题的事。' if bold else wishes
            if round_no == 2:
                data['最后一次补抽'] = '不够好就放弃，不再重抽。'
            return data

        def log(key, action, reason, number=0, rejected=''):
            record([dict(kind='decision', round=round_no, branch=KEYS.index(key)+1 if key else 0, candidate=number,
                         action=action, focus=reason, rejected=rejected)])

        nominations, reason, retry = shortlist(groups, slots, context(groups, ranges), decide, bold=bold)
        if reason:
            log(None, 'shortlist' if nominations else 'reject', reason)
        if not nominations:
            last_reason = reason
        actions = {}
        if nominations:
            finals = {key:list(variants.values()) for key,variants in nominations.items()}
            choices = review(nominations, context(finals), decide, shared='共用' in groups, approved=approved, bold=bold)
            cast_reviews = review_cast(choices, nominations, presets, options['note'], decide)
            signatures = {a['variant']['signature'] for a in approved.values()}
            for k, a in choices.items():
                n = a['candidate']
                v = nominations[k][n]
                seeds.setdefault(k, next(iter(nominations[k])))
                card = v['card']
                cast_review = cast_reviews.get(k, {})
                conflicts = cast_review.get('replace', [])
                if conflicts:
                    locks = [i for i in range(1,len(card['tokens'])+1) if i not in conflicts]
                    a = dict(a, action='redraw' if locks else 'fresh', locks=locks, associate=False,
                             focus=cast_review['note'])
                identity = (card['count'], tuple(c['id'] for c in card['characters']),
                            tuple(sorted(t['id'] for t in card['tokens'])))
                if a['action']=='accept' and identity in adopted:
                    a = dict(a, action='fresh', associate=False, focus='与已入选的组合重复。')
                focus = a['focus'].strip()
                action = a['action']
                if action=='accept':
                    signatures.add(v['signature'])
                    adopted.add(identity)
                    approved[k] = dict(
                        variant=dict(v,related=picked(v['related'],a.get('related',[]))),
                        number=n, initial=seeds[k], round=round_no,
                        reading=options['explore']['想传达的主题'] if bold else a['impression'].strip(),
                        proof=a['proof'].strip(),
                        rendering=a['rendering'], staging=a['staging'], castNote=cast_review.get('note','').strip())
                else:
                    last_reason = focus
                    if action in ('redraw','fresh'):
                        if round_no==1:
                            actions[k] = (a, v, action=='redraw' and not conflicts)
                        else:
                            action = 'exhausted'
                log(k, action, focus, n if action in ('redraw','accept') else 0, a['rejected'])
        retry_batch = not nominations and retry
        if round_no==2 or not (actions or retry_batch) or not can_refill():
            break
        groups = {}
        for k,(a,v,compare_original) in actions.items():
            locks = [t['id'] for i, t in enumerate(v['card']['tokens'], 1)
                     if t.get('pinned') or (a['action']=='redraw' and i in a['locks'])]
            status(f'正在为方向 {k} 补抽')
            variants = execute(2,KEYS.index(k)+1,base=v,mode=a['action'],locks=locks,
                               associate=a['associate'],seen=sorted(seen))['variants']
            if not compare_original or v['signature'] in signatures:
                variants = variants[1:]
            if not variants or (len(variants)==1 and variants[0]==v):
                log(k, 'exhausted', '没有新的可用组合。')
                continue
            # Sample locally in a larger pool, send only a small comparison set.
            groups[k] = variants[:9]
            seen.update(x['signature'] for x in groups[k])
            wishes[k] = a['focus']
        if groups:
            slots = list(groups)
        elif retry_batch:
            status('正在补抽新组合')
            new = execute(2,0,batches=batches,seen=sorted(seen))['cards']
            if not new:
                log(None, 'exhausted', '当前范围没有新组合。')
                break
            groups = {'共用':new}
            wishes = {'共用':reason}
        else:
            break
    if not approved:
        raise NoSelection('当前范围没有选出满意组合。' + last_reason)
