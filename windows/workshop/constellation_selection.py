"""Rank real draws, review the finalists independently and repair only weak directions."""
from random import shuffle

from constellation_clients import INTEGER, TEXT, array, object_type

KEYS = ('A', 'B', 'C')
BOOL = {'type': 'boolean'}
CAST_GUIDANCE = ('按角色顺序查形态原词，身体特征、饰物和衣着以原词为准，头饰不是真耳。'
                 '用户指定的变化优先，换装预设可换衣。用景别和动作交代每位角色，不用额外人物替代。')
LAYOUT = ('候选表每行是一组。首栏是原组号，配置编号只用来查预设、范围和出镜人数。'
          '只按“用户要求”理解用户的意图，空白就没有附加条件。用户给出的内容直接加入每幅画，无需在候选中抽到。'
          '预设只供参考。指定角色、本行素材及出镜人数保持不变。同一人的多个视图仍算一人。'
          '按组独立构思，不挪用其他组的内容。画清谁对谁做什么、物体关系和可见部位。')
QUALITY = ('比较画面吸引力时，看能否一眼看出重点，动作与环境是否自然，画面表现能否突出主体。'
           '简单也能出彩。只是互不冲突、需要生硬拼接或靠长篇解释才成立的组合可以舍弃。')
SCOUT = (LAYOUT + QUALITY +
         '通读候选，选出值得继续推敲且构图或叙事有区别的方向。抽选偏好按用户原意执行。'
         '没有数量目标，允许少选或不选。不要把同一构思只换颜色、道具重复提名。可抽范围的数字是库存数量。'
         'slot 填方向字母。candidate 填主选组号，rival 填本方向另一组有竞争力的备选，缺少合适对手就填 0。'
         '主选不得重复，备选尽量错开。reason 简述取舍。整批平淡且换一批有望改善可返回空 picks 和 retry=true。'
         '范围本身无法满足要求就返回空 picks 和 retry=false。')
EDITOR = (LAYOUT + QUALITY +
          '每行是独立的一幅画，按同一标准逐组评，不排名也不选固定数量。其他行的内容不属于用户要求。'
          'rendering 按该组素材分别写可见细节，staging 逐人交代位置、动作。每格一个短语。'
          'proof 用一句话描绘这一组最值得画的瞬间。focus 用一句短评指出这组最重要的优势或短板，说明判断依据。'
          '每组各给一个 action。prefer 代表组合格外出彩，几项素材互相成就；accept 代表主体鲜明、搭配自然，单独值得画。'
          '不必刻意保留或淘汰任何比例。没有通过的组也要写 focus，其他细节可留空，未用的列表填空数组。')


def picked(items, positions):
    return [items[n - 1] for n in dict.fromkeys(positions)]


def selection_view(groups, options, presets, *, ranges=None):
    profiles, roster, directions, settings = {}, {}, {}, {}
    suggestions, limits = {}, {}
    has_related = any(v['related'] for group in groups.values() for v in group)
    has_cast = any(v['card']['characters'] for group in groups.values() for v in group)
    for key, variants in groups.items():
        rows = []
        for group_no, v in enumerate(variants, 1):
            card = v['card']
            cast = []
            for c in card['characters']:
                ident = c['id']
                if ident not in roster:
                    ref = len(roster)+1
                    roster[ident] = ref
                    prompt = c['prompt']
                    # Full forms are checked separately for the winners.
                    profiles[ref] = [c['displayName'], prompt[:160]]
                cast.append(roster[ident])
            name, scope = presets[v['rule']], v['scope']
            setup = (name, scope, card['count'])
            number = settings.setdefault(setup, len(settings)+1)
            if card.get('direction'):
                suggestions[number] = card['direction']
            boundary = (ranges or {}).get(v['rule'] + ':' + scope)
            if boundary:
                limits[name + '/' + scope] = boundary
            row = [group_no, number, [t['label'] for t in card['tokens']]]
            if has_related:
                row.append([t['label'] for t in v['related']])
            if has_cast:
                row.append(cast)
            rows.append(row)
        directions[key] = rows
    return {'用户要求':options['note'], **({'角色资料':profiles} if profiles else {}),
            '抽取配置':{n:{'预设':name, '范围':scope, '出镜人数':count}
                        for (name,scope,count),n in settings.items()},
            **({'各配置的预设参考':suggestions} if suggestions else {}),
            **({'可抽范围':limits} if limits else {}),
            '每组各栏':['组号','配置编号','抽取素材'] + (['可选联想'] if has_related else []) +
                       (['角色编号'] if has_cast else []), '候选':directions}


def shortlist(groups, slots, data, decide):
    schema = object_type(picks=array(object_type(
        slot={'type':'string','enum':slots}, candidate=INTEGER, rival=INTEGER)), reason=TEXT, retry=BOOL)
    data['待选方向'] = list(slots)
    if '共用' in groups:
        instruction = f'共用表有 {len(groups["共用"])} 组，最多提名 {len(slots)} 个方向。' + SCOUT
    else:
        instruction = '分栏补抽时每个方向只能选本栏组号。' + SCOUT
    if '角色资料' in data:
        instruction += CAST_GUIDANCE

    def validate(answer):
        nominations = {}
        seen = set()
        for p in answer['picks']:
            k = p['slot']
            if k not in slots or k in nominations:
                raise ValueError('只能填待选方向，每个字母最多一次。')
            table = groups.get(k, groups.get('共用', []))
            n, rival = p['candidate'], p['rival']
            if not 1 <= n <= len(table) or not 0 <= rival <= len(table) or n == rival:
                raise ValueError(f'{k} 请选择本栏实际组号，没有对手填 0。')
            if table[n-1]['signature'] in seen:
                raise ValueError('不同方向不能重复提名同一主候选。')
            seen.add(table[n-1]['signature'])
            nominations[k] = {n:table[n-1]}
            if rival:
                nominations[k][rival] = table[rival-1]
        if not nominations and not answer['reason'].strip():
            raise ValueError('本批落选请说明原因。')
        return nominations, answer['reason'].strip(), answer['retry']
    return decide('初选素材组合', instruction, data, schema, validate, max_output=4600)


def staging_keys(row, card):
    if card['characters']:
        return [f'角色{ref}' for ref in row[-1]]
    return [f'人物{i+1}' for i in range(card['count'])]


def material_caption(token):
    if token.get('categoryName'):
        return f"{token['categoryName']}·{token['label']}"
    return token['label']


def review(nominations, data, decide, *, shared):
    last_round = '最后一次补抽' in data
    priority = ['prefer', 'accept', 'skip'] if last_round else ['prefer', 'accept', 'redraw', 'fresh', 'skip']
    instruction = EDITOR
    if last_round:
        instruction += '补抽已用完，任何不值得保留的组都用 skip。'
    else:
        instruction += ('有值得保留的核心但搭配勉强，用 redraw，locks 填要保留的素材序号（从 1 起），需要联想才设 associate。'
                        '整组平淡或缺乏重点，换一组更有希望时用 fresh。明确不合题且不值得继续尝试用 skip。')
    if '角色资料' in data:
        instruction += CAST_GUIDANCE
    has_related = '可选联想' in data['每组各栏']
    if has_related:
        instruction += 'related 只填本组确实采用的联想序号，从 1 起。'

    def reference(key, number):
        return f'组{number}' if shared else f'{key}组{number}'

    # Hide both the pairings and the scout's preference. Shared runners-up are assessed once.
    entries = {}
    for key, variants in nominations.items():
        for row, (number, variant) in zip(data['候选'][key], variants.items()):
            row[0] = reference(key, number)
            row[2] = [material_caption(t) for t in variant['card']['tokens']]
            entries[row[0]] = (row, variant)
    rows = [row for row, _ in entries.values()]
    shuffle(rows)
    data['候选'] = rows
    schemas = {}
    for row in rows:
        card = entries[row[0]][1]['card']
        labels = [f"{i} {t['label']}" for i, t in enumerate(card['tokens'], 1)]
        schemas[row[0]] = object_type(
            rendering=object_type(**dict.fromkeys(labels, TEXT)),
            staging=object_type(**dict.fromkeys(staging_keys(row, card), TEXT)),
            proof=TEXT, focus=TEXT, action={'type':'string','enum':priority},
            **({} if last_round else dict(locks=array(INTEGER), associate=BOOL)),
            **({'related':array(INTEGER)} if has_related else {}))

    def validate(answers):
        for ref, a in answers.items():
            _, variant = entries[ref]
            if not a['focus'].strip():
                raise ValueError(f'{ref} 请说明该组具体的优势或局限。')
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
            if not a['proof'].strip():
                raise ValueError(f'{ref} 入选组的 proof 须写出画面，做不到就放弃。')
            if any(not 1 <= i <= len(variant['related']) for i in a.get('related', [])):
                raise ValueError(f'{ref} 联想序号超出范围。')
            for field in ('rendering','staging'):
                keys = schemas[ref]['properties'][field]['required']
                details = [a[field][name].strip() for name in keys]
                if not all(details):
                    raise ValueError(f'{ref} 的 {field} 要逐项填写，缺项请改选或放弃。')
                a[field] = details

        choices = {}
        for key, variants in nominations.items():
            # Ties keep the scout's first choice, independently of the shuffled presentation.
            pair = {n:answers[reference(key, n)] for n in variants}
            number = min(pair, key=lambda n: priority.index(pair[n]['action']))
            best = pair[number]
            rejected = []
            for n, other in pair.items():
                if n != number:
                    tie = '同档，沿用初选。' if best['action'] == other['action'] else ''
                    rejected.append(f"第 {n} 组 · {tie}{other['focus'].strip()}")
            choices[key] = dict(best, candidate=number, rejected=' '.join(rejected),
                                action='accept' if best['action']=='prefer' else best['action'])
        return choices
    return decide('试排与独立复审', instruction, data, object_type(**schemas), validate, max_output=4600)


def review_cast(choices, nominations, presets, note, decide):
    """Distinguish a fixable depiction from a material that changes a selected OC."""
    cards, schemas, profiles = {}, {}, {}
    for key, choice in choices.items():
        index = choice['candidate']
        if choice['action'] != 'accept':
            continue
        variant = nominations[key][index]
        card = variant['card']
        if not card['characters']:
            continue
        profiles.update({c['id']:[c['displayName'], c['prompt']] for c in card['characters']})
        cards[key] = {
            '预设': presets[variant['rule']], '预设参考': card.get('direction', ''),
            '人数': card['count'],
            '角色': [c['id'] for c in card['characters']],
            '素材': [token['label'] for token in card['tokens']],
            '画面表现': choice['rendering'], '关键画面': choice['proof'], '角色位置': choice['staging'],
        }
        schemas[key] = object_type(
            materials=object_type(**{f"{i} {t['label']}": object_type(how=TEXT, fits=BOOL)
                                     for i, t in enumerate(card['tokens'], 1)}),
            note=TEXT,
        )
    if not cards:
        return {}
    reviews = decide('核对入选画面的角色形态',
        '只校对指定角色与抽取素材能否相容。先逐一按原词核实草图中实际归给具名角色的物种、身体部位与配饰。'
        '设定没有的翼、角或尾巴不能当作角色本体，衣装或饰物也不能替代要求的真实器官。不能靠额外增加主演凑出素材。'
        '拿新道具、接触环境、做新动作都可以，不需要角色库预先写过。用户明确要求的改变也可以。换装预设可换衣。'
        '逐项独立填写 materials。how 交代素材原样由谁或什么体现，fits 判断在指定人物与人数内是否成立。'
        '若需要器官或物种，how 要指出哪位指定人物的哪条设定能支持；若没人具备就填 fits=false。'
        '普通场景、机位和道具不涉及身体设定，正常使用即 fits=true。'
        '修正必须保住素材要求的动作、对象和关系。若只保住动词，却换掉对象、身体部位或物种，该项填 false。'
        '不能用小动物、装饰品或额外主演充当某个人的身体。'
        '所有素材能保住，只需修正试排细节时，在 note 用一句话写出修正。没有需要修正的细节就留空。不要评价艺术趣味。',
        {'用户要求': note, '角色原词':profiles, '待核角色': cards}, object_type(**schemas), lambda answer: answer, max_output=4600)
    result = {}
    for key, review in reviews.items():
        materials = cards[key]['素材']
        conflicts = {i: review['materials'][f'{i} {label}']['how']
                     for i, label in enumerate(materials, 1)
                     if not review['materials'][f'{i} {label}']['fits']}
        result[key] = {'replace': list(conflicts), 'note': '、'.join(conflicts.values()) or review['note']}
    return result


class NoSelection(ValueError):
    pass


def select_combinations(pool, options, presets, execute, decide, record, status, ranges, batches, approved, can_refill):
    seen = {v['signature'] for v in pool}
    groups, slots = {'共用':pool}, list(KEYS[:1] if options.get('_replace') else KEYS)
    seeds, wishes = {}, {}
    last_reason = ''
    for round_no in (1, 2):
        def context(table, limits=None):
            data = selection_view(table, options, presets, ranges=limits)
            if limits is not None:
                avoid = options.get('_replace', []) + [a['proof'] for a in approved.values()]
                if avoid:
                    data['避开已定画面'] = avoid
            if limits is not None and wishes:
                data['需要改善'] = wishes
            if round_no == 2:
                data['最后一次补抽'] = '不够好就放弃，不再重抽。'
            return data

        def log(key, action, reason, number=0, rejected=''):
            record([dict(kind='decision', round=round_no, branch=KEYS.index(key)+1 if key else 0, candidate=number,
                         action=action, focus=reason, rejected=rejected)])

        nominations, reason, retry = shortlist(groups, slots, context(groups, ranges), decide)
        if reason:
            log(None, 'shortlist' if nominations else 'reject', reason)
        if not nominations:
            last_reason = reason
        actions = {}
        if nominations:
            finals = {key:list(variants.values()) for key,variants in nominations.items()}
            choices = review(nominations, context(finals), decide, shared='共用' in groups)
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
                if a['action']=='accept' and v['signature'] in signatures:
                    a = dict(a, action='fresh', associate=False, focus='与已入选的组合重复。')
                focus = a['focus'].strip()
                action = a['action']
                if action=='accept':
                    signatures.add(v['signature'])
                    approved[k] = dict(
                        variant=dict(v,related=picked(v['related'],a.get('related',[]))),
                        number=n, initial=seeds[k], round=round_no, reason=focus, proof=a['proof'].strip(),
                        castNote=cast_review.get('note','').strip())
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
            locks = [t['id'] for t in picked(v['card']['tokens'],a['locks'])] if a['action']=='redraw' else []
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
