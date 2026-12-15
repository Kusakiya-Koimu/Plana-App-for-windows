"""Two-phase Idea workflow: choose a brief before granting the launcher a draw."""
import base64
import copy
import json
import hashlib
import random
import secrets
import subprocess
import threading
import uuid
from pathlib import Path

from constellation_clients import HIDDEN, TEXT, ModelReplyError, array, object_type
from constellation_prompts import STYLE_IDS, prepare_scene_fields
from constellation_selection import CAST_GUIDANCE, KEYS, NoSelection, material_caption, select_combinations
from idea_store import IdeaStore

SCOPE_NAMES = {'common': '常用精选', 'reviewed': '全部已审核'}
DRAFT = object_type(brief=TEXT, title=TEXT, shortTitle=TEXT, reason=TEXT)
FRAMING = {'type':'string','enum':['portrait','landscape','square']}
MAX_PLAN_CALLS = 7
PLAN_TOKEN_BUDGET = 20000
WRITING_RESERVE = 4000

# The numerals printed on the illustrations in assets/workshop/covers/.
COVER_IDS = tuple(range(1, 14))


def bind_covers(cards, avoid=None):
    """Keep existing covers and deal unused ones to new or legacy cards."""
    pool = list(COVER_IDS)
    missing = []
    for card in cards:
        cover = card.get('coverId')
        if type(cover) is int and cover in pool:
            pool.remove(cover)
        else:
            missing.append(card)
    for card in missing:
        # Each deal has fresh UUIDs. Seeding per card also makes read-only
        # sessions from earlier versions stable until their next save.
        choices = [n for n in pool if n != avoid] or pool
        cover = random.Random(card['id']).choice(choices)
        card['coverId'] = cover
        pool.remove(cover)


class PlanLimit(ValueError):
    pass


def estimate_tokens(text):
    # Planning estimate only. Actual usage replaces this when the provider reports it.
    ascii_count = len(text.encode('ascii','ignore'))
    return len(text) - ascii_count + (ascii_count+2)//3



def material_list(tokens):
    return [{'id': t['id'], 'label': t['label']} for t in tokens]


def form_profiles(casts):
    return {c['id']: {'形态': c['displayName'], '设定原词': c['prompt']} for cast in casts for c in cast}


def writing_context(approved, presets, *, use_preset_hint):
    variant = approved['variant']
    card = variant['card']
    # Trial descriptions can borrow details from a rival or change a requested action.
    result = {'预设': presets[variant['rule']], '人数': card['count'],
              '抽中素材': [material_caption(t) for t in card['tokens']]}
    if use_preset_hint and card.get('direction'):
        result['预设参考'] = card['direction']
    if variant['related']:
        result['已采用的联想'] = [item['label'] for item in variant['related']]
    if card['characters']:
        result['角色'] = [c['id'] for c in card['characters']]
        if approved['castNote']:
            result['角色校订'] = approved['castNote']
    return result


def engine(root, args, script='constellation_engine.cjs'):
    p = subprocess.run(['node', str(Path(__file__).with_name(script)), str(root)],
        input=json.dumps(args, ensure_ascii=False), capture_output=True, encoding='utf-8',
        timeout=120, creationflags=HIDDEN)
    if p.returncode:
        raise ValueError(p.stderr.strip()[:500] or '抽取失败')
    return json.loads(p.stdout)


def sample_batches(presets, options, restricted=()):
    rule, scope = options['preset'], options['scope']
    if (rule and rule not in presets) or (scope and scope not in SCOPE_NAMES):
        raise ValueError('选定的预设或素材范围已失效。')
    scopes = [scope] if scope else list(SCOPE_NAMES)
    if rule:
        if rule in restricted:
            if scope == 'common':
                raise ValueError('「常用精选」中没有限制题材素材，请选择「全部已审核」或更换规则。')
            scopes = ['reviewed']
        rules = [rule]
    else:
        # Give the judge several real rule/scope pairs in the first comparison.
        rules = [r for r in presets if r not in restricted]
        secrets.SystemRandom().shuffle(rules)
        rules.sort(key=lambda r: presets[r].split('·')[-1].strip() not in options['note'])
        rules = rules[:6 // len(scopes)]
    pairs = [(r, s) for r in rules for s in scopes]
    if not pairs:
        raise ValueError('素材库中没有可用抽取预设。')
    return [dict(rule=r, scope=s, size=24 // len(pairs) + (i < 24 % len(pairs)))
            for i, (r, s) in enumerate(pairs)]


def plan(root, options, status, observe, ask, oc_entries, check_stop=lambda: None):
    manifest = json.loads((root/'idea-library.json').read_text(encoding='utf-8'))
    cast_size = 0 if options['noCast'] else len(options['cast'])
    presets, restricted = {}, set()
    for preset in manifest['rulePresets']:
        rule, name = preset['id'], preset['name']
        settings = preset.get('settings', {})
        # Named outfit references belong to an explicitly chosen rule.
        if not options['preset'] and settings.get('categories', {}).get('cosplay', {}).get('enabled'):
            continue
        count = settings.get('count')
        if cast_size and count is not None and count != cast_size:
            if rule == options['preset']:
                raise ValueError(f'「{name}」需要 {count} 位角色，当前已选 {cast_size} 位。请调整角色或换个预设。')
            continue
        presets[rule] = name
        if settings.get('categories', {}).get('restricted', {}).get('enabled'):
            restricted.add(rule)
    batches = sample_batches(presets, options, restricted)
    records = [] if options['noCast'] else IdeaStore(root).ocs(oc_entries)['records']

    events, ranges = [], {}
    calls = spent = refill_steps = 0
    def record(entries):
        events.extend(entries)
        observe(list(events))

    def execute(round_no, branch, **operation):
        check_stop()
        result = engine(root, dict(cast=options['cast'], noCast=options['noCast'], records=records,
                                   note=options['note'], **operation))
        ranges.update(result.get('ranges', {}))
        record(dict(e, round=round_no, branch=branch) for e in result['events'])
        if result.get('error'):
            raise ValueError(result['error'])
        return result

    def decide(stage, instruction, data, schema, validate, *, max_output, reserve=True):
        nonlocal calls, spent, refill_steps
        repaired = False
        label = stage
        while True:
            check_stop()
            prompt_size = 100 + estimate_tokens(instruction + json.dumps([data,schema],ensure_ascii=False,separators=(',',':')))
            # Leave a request and room for the final commission before starting optional work.
            future = max(1, refill_steps) if reserve else 0
            remaining = PLAN_TOKEN_BUDGET - spent - prompt_size
            if future:
                remaining -= WRITING_RESERVE + 1800 * (future - 1)
            if calls + future >= MAX_PLAN_CALLS or remaining < 1000:
                message = '剩余请求次数不足，停止本步。' if calls + future >= MAX_PLAN_CALLS else '本次抽牌的剩余用量不足。'
                record([dict(kind='budget',branch=0,message=message)])
                raise PlanLimit(message)
            status(label)
            event = dict(kind='model', branch=0, stage=label, requestedStream=options.get('plannerStream',False))
            def dispatched():
                nonlocal calls
                calls += 1
                record([event])
            def received(response):
                nonlocal spent
                usage = response.get('usage') or dict(inputTokens=prompt_size,
                    outputTokens=estimate_tokens(response['text']),estimated=True)
                spent += usage['inputTokens'] + usage['outputTokens']
                event['usage'] = usage
                observe(list(events))
            ceiling = min(remaining, max_output)
            try:
                answer = ask(instruction, data, schema, attempts=1, on_request=dispatched,
                             on_response=received, max_output=ceiling)
            except ModelReplyError as err:
                problem = str(err)
                usage = event.get('usage', {})
                if not usage.get('estimated') and usage.get('outputTokens',0) >= ceiling:
                    raise ModelReplyError(f'{stage}用完了输出额度，未返回完整结果。可调低模型的思考强度。') from err
            else:
                try:
                    check_stop()
                    result = validate(answer)
                    if reserve and refill_steps:
                        refill_steps -= 1
                    return result
                except ValueError as err:
                    problem = str(err)
            if repaired:
                raise ModelReplyError(f'{stage}未完成：{problem}（本步格式校正机会已用完）')
            repaired = True
            label = '校正' + stage
            instruction += '\n上次回复需要修正：' + problem

    status('正在本地抽取首批 24 组候选')
    pool = execute(1, 0, batches=batches)['cards']
    approved = {}

    def can_refill():
        # Budget for a complete comparison and writing, including any OC check.
        nonlocal refill_steps
        steps = 2 + int(any(v['card']['characters'] for v in pool))
        if calls + steps + 1 > MAX_PLAN_CALLS or spent + WRITING_RESERVE + 1800 * steps > PLAN_TOKEN_BUDGET:
            record([dict(kind='budget',branch=0,message='剩余额度不够完成补抽和复审，停止补抽。')])
            return False
        refill_steps = steps
        return True

    try:
        select_combinations(pool, options, presets, execute, decide, record, status, ranges, batches, approved, can_refill)
    except PlanLimit:
        if not approved:
            raise
    except ModelReplyError as err:
        if not approved:
            raise
        record([dict(kind='budget', branch=0, message=f'补抽未完成，保留先前入选的方案。{err}')])

    def finish(drafts):
        cards, taken = [], set(options.get('_titles', []))
        for key in order:
            result = approved[key]
            draft = drafts[key]
            v = result['variant']
            names = [draft['title'].strip(), draft['shortTitle'].strip()]
            names.extend(t['label'] for t in reversed(v['card']['tokens']))
            title = next((n for n in names if 1 <= len(n) <= 5 and n not in taken), '方案 ' + key)
            taken.add(title)
            brief = ''.join(draft['brief'].strip().splitlines())
            if not brief:
                raise ValueError(f'{key} 请填写完整的中文委托。')
            branch = KEYS.index(key)+1
            cards.append(dict(id=uuid.uuid4().hex, title=title, brief=brief, sourceBrief=brief,
                characters=v['card']['characters'], count=v['card']['count'],
                materials=material_list(v['card']['tokens']), supplements=[r['label'] for r in v['related']],
                reason=draft['reason'].strip() or result['reason'], rule=presets[v['rule']], scope=SCOPE_NAMES[v['scope']],
                audit={'branch':branch, 'initial':result['initial'], 'variant':result['number'],
                       'approvedRound':result['round']}))
        return cards

    order = {key: DRAFT for key in KEYS if key in approved}
    profiles = form_profiles(a['variant']['card']['characters'] for a in approved.values())
    instruction = (
        '每张牌的 brief 都会单独交给画师。他只读到这一段中文。'
        '每张开头先写全用户指定的画面内容，把各个对象放在指定位置，保留动作归属、物体状态和指定字样。'
        '用自然的中文串成一段，可稍作改写，不单列或附抄原话。用户要求只取自同名字段，不自行添加条件。'
        '抽选偏好只用于选牌，预设只供参考。逐张融入本牌抽中素材和已采用的联想，按人数画清人物关系和动作。'
        '素材类别标明用途，构图、技法和光色用在画面本身。各张独立构思，不借用别张的内容，不列标签或自评。'
        'title 取画中实际可见的细节，用自然的两到四字短语，另给两字备用名 shortTitle。'
        'reason 用一句短话说明这个组合为什么好看，不重复描述画面。')
    if profiles:
        instruction += '用角色名指明动作，采纳角色校订。原词只用于核对。除换装或题目指定外，不列服饰清单，只点出和动作相关的特征。' + CAST_GUIDANCE
    cards = decide('为已选定的素材写牌', instruction,
        {**({'角色资料':profiles} if profiles else {}),
         '已选定': {k: writing_context(a, presets, use_preset_hint=not options['note']) for k, a in approved.items()},
         '用户要求':options['note']},
        object_type(**order), finish, max_output=3800, reserve=False)

    for card in cards:
        audit = card['audit']
        audit['events'] = [e for e in events if e['branch'] in (0,audit['branch'])]
    return cards


def write_scene(context, ask):
    instruction = ('将已确认的创作要求写成一张插画的提示词。这里仅交付启动器指定的 JSON 字段。'
        'framing 选择画面需要的比例。启动器会另行应用画风串和质量预设，请勿在这些字段里重复或填入占位符。'
        '使用独立角色栏。prompt 写人数、构图、场景、光照及简短的相对位置或互动关系；'
        '各人的姿势、动作、表情、视线、持物及交互前缀写在对应角色栏。prompt 里不写 Character N: 分段。')
    cast = context['characters']
    if cast:
        slots = [f'Character {i}' for i in range(1, len(cast)+1)]
        instruction += ('\n本牌已有 OC。启动器将按顺序直接写入库内角色原词。'
            '除用户明确要求的造型变化外，外貌以 characters 中该形态的 prompt 为准。'
            '若委托把配饰误写成身体特征，按原词处理；镜头外的特征不写成可见动作或构图要点。'
            '按角色编号填写 role_details。direction 只写本次该角色的表演或明确要求的造型变化，'
            '启动器会把这行追加在原词后面。negative_prompt 填该角色单独需要排除的内容，没有就留空。')
        role = object_type(direction=TEXT, negative_prompt=TEXT)
        schema = object_type(framing=FRAMING, negative=TEXT,
                             role_details=object_type(**dict.fromkeys(slots, role)), prompt=TEXT)
        words = ask(instruction, context, schema, recover_fields=True)
        details = words.pop('role_details')
        words['characters'] = []
        for slot, character in zip(slots, cast):
            role = details[slot]
            prompt = character['prompt']
            direction = role['direction'].strip()
            if direction:
                prompt += ('\n' if prompt and not prompt.endswith('\n') else '') + direction
            words['characters'].append(dict(prompt=prompt, negative_prompt=role['negative_prompt']))
    else:
        instruction += '\n自由角色的外貌、服装和当次表演写入各自的 characters[].prompt，角色负词写入对应的 negative_prompt；无人场景填空数组。'
        schema = object_type(framing=FRAMING, negative=TEXT, prompt=TEXT,
                             characters=array(object_type(prompt=TEXT, negative_prompt=TEXT)))
        words = ask(instruction, context, schema, recover_fields=True)
    return words


SIZES = {'portrait': (832, 1216), 'landscape': (1216, 832), 'square': (1024, 1024)}


def card_style(card, styles):
    style = next((s for s in styles if s['id']==card.get('style')), None)
    if style is None and card.get('style'):
        matches = [s for s in styles if s['name']==card['styleName']]
        if len(matches)!=1: raise ValueError('本牌的画风已删除或重名，请先核对画风库。')
        style = matches[0]
    return style


def scene_request(card, ask, style):
    context = {k:card[k] for k in ('title','brief','characters','count','materials','supplements')}
    words = write_scene(context, ask)
    req = dict(prompt=words['prompt'],negative_prompt=words['negative'],characters=words['characters'])
    cast = card['characters']
    # Plana inserts the current original from the form ID at generation time.
    for i,c in enumerate(req['characters']):
        if cast: c['prompt']=c['prompt'].removeprefix(cast[i]['prompt']).strip()
    def repair(brief, fields):
        return ask('仅修改列出的字段，去除画师名称及风格串，保留本次动作、构图与光照。',
                   {'委托':brief,'待修字段':fields},object_type(**dict.fromkeys(fields,TEXT)),recover_fields=True)
    prepare_scene_fields(req,[dict(id=k,content=v) for k,v in zip(STYLE_IDS,(style['positive'],style['negative']))] if style else [],context,repair,allow_empty_roles=bool(cast))
    roles=[]
    for i,c in enumerate(req['characters']):
        role={'positive':c['prompt'],'negative':c['negative_prompt']}
        if cast: role.update(formId=cast[i].get('entryId') or cast[i]['id'],name=cast[i]['displayName'],owner=cast[i].get('owner',''))
        roles.append(role)
    return dict(prompt=req['prompt'], negative=req['negative_prompt'], characters=roles,
                framing=words['framing'])


class PlanStopped(Exception):
    pass


class Studio:
    def __init__(self, root, ask, writer, native):
        self.writer,self.native=writer,native
        self.ask = ask
        self.root = root
        self.path = root/'.data-work'/'constellation-session.json'
        self.lock = threading.RLock()
        self.stop = threading.Event()
        self.state = json.loads(self.path.read_text(encoding='utf-8')) if self.path.exists() else {'phase':'idle','cards':[]}
        bind_covers(self.state['cards'])
        if self.state['phase'] in ('planning','drawing'):
            self.update(phase='error', message='上次任务已中断。若已提交绘制，请先在启动器画廊核对。')

    def update(self, *, avoid_cover=None, **changes):
        with self.lock:
            if 'cards' in changes:
                bind_covers(changes['cards'], avoid=avoid_cover)
            self.state.update(changes)
            self.path.parent.mkdir(exist_ok=True)
            temp = self.path.with_suffix('.tmp')
            temp.write_text(json.dumps(self.state, ensure_ascii=False),encoding='utf-8')
            temp.replace(self.path)

    def public(self):
        with self.lock:
            s = copy.deepcopy(self.state)
        for card in s['cards']:
            card['cast'] = [c['displayName'] for c in card['characters']]
            card['castIds'] = [c.get('entryId') or c.get('id') for c in card['characters']]
            card.pop('sceneCache', None)
            del card['characters']
            card.pop('imagePath',None)
        return s

    def start(self, action, body, oc_entries=None, styles=()):
        with self.lock:
            if action == 'stop-plan':
                if self.state['phase'] == 'planning':
                    self.stop.set()
                    self.update(stopping=True, message='正在停止抽牌，等待当前调用结束')
                return self.public()
            if self.state['phase'] in ('planning','drawing'):
                raise ValueError('已有进行中的任务。')
            available = self.state['cards']
            if action in ('set-style', 'set-ratio'):
                card = next((c for c in available if c['id']==body['id']), None)
                if not card:
                    raise ValueError('请选择当前批次的牌。')
                if action == 'set-style':
                    card.update(style=body['style'], styleName=body['styleName'])
                else:
                    if body.get('ratio') not in ('auto', 'canvas', *SIZES):
                        raise ValueError('请选择有效的画面比例。')
                    card['ratio'] = body['ratio']
                self.update()
                return self.public()
            if action=='edit':
                card = next((c for c in available if c['id']==body.get('id')), None)
                brief = str(body.get('brief','')).strip()
                if not card or not brief: raise ValueError('请选择当前方案并填写创作要求。')
                card['brief'] = brief
                self.update()
                return self.public()
            if action in ('plan','options','reroll'):
                replace = None
                if action == 'reroll':
                    replace = next((i for i,c in enumerate(available) if c['id'] == body.get('id')), None)
                    if replace is None:
                        raise ValueError('这张牌已更新，请重新选择。')
                options = {key: str(body.get(key,'')).strip() for key in ('preset','scope','note','planner','writer')}
                options.update(plannerStream=body.get('plannerStream') is True, cast=body.get('cast',[]), noCast=bool(body.get('noCast')))
                if not isinstance(options['cast'],list) or len(options['cast'])>6:
                    raise ValueError('每次可选最多六位角色。')
                if action=='options':
                    self.update(options=options)
                    return self.public()
                self.stop.clear()
                def check_stop():
                    if self.stop.is_set():
                        raise PlanStopped()
                def progress(message):
                    with self.lock:
                        check_stop()
                        self.update(message=message)
                planning = dict(options)
                if replace is not None:
                    planning['_replace'] = [c.get('sourceBrief') or c.get('brief') or c['title'] for c in available]
                    planning['_titles'] = [c['title'] for c in available]
                self.update(options=options,runEvents=[],stopping=False,phase='planning',
                            message='正在读取词库并选择抽取规则',active=body.get('id') if replace is not None else None)
                def work():
                    cards = plan(self.root,planning,progress,lambda e:self.update(runEvents=e), lambda *a,**kw:self.ask(*a,model=options['planner'],stream=options['plannerStream'],**kw), oc_entries, check_stop)
                    with self.lock:
                        check_stop()
                        if replace is not None:
                            if not cards:
                                raise NoSelection('没有找到可替换的牌。')
                            updated = list(available)
                            updated[replace] = cards[0]
                            self.update(cards=updated, avoid_cover=available[replace]['coverId'],
                                        active=None, phase='ready', message='已更换一张牌')
                            return
                        self.update(cards=cards,recalled=None,phase='ready',message='三张方案已就绪。' if len(cards)==3
                                    else f'选定 {len(cards)} 张牌，其余方向在当前条件下没有选到满意组合。')
            elif action in ('draw', 'write'):
                card = next((c for c in available if c['id'] == body.get('id')), None)
                brief = str(body.get('brief', '')).strip()
                if not card or not brief:
                    raise ValueError('请选择当前方案并填写创作要求。')
                drawing = action == 'draw'
                if drawing and card.get('imagePath') and body.get('redraw') is not True:
                    raise ValueError('该牌已出图，请使用「再画一张」。')
                preset = body['writerPreset']
                writer = self.state.get('options', {}).get('writer', '')
                style = card_style(card, styles)
                card['brief'] = brief
                # The cleaned prompt belongs to this brief and writer, not a particular canvas.
                key = hashlib.sha256(json.dumps([brief, writer, preset], sort_keys=True).encode()).hexdigest()
                cached = card.get('sceneCache', {})
                reuse = cached.get('key') == key
                self.update(active=card['id'], phase='drawing',
                            message='正在应用已缓存的提示词' if reuse else f"正在写词 · {preset['name']}")

                def write(instruction, *args, **kwargs):
                    system = '\n\n'.join(filter(None, (preset['text'], instruction)))
                    return self.writer(system, *args, model=writer, **kwargs)

                def work():
                    scene = cached['scene'] if reuse else scene_request(card, write, style)
                    ratio = card.get('ratio', 'auto')
                    width, height = (None, None) if ratio == 'canvas' else SIZES[
                        scene['framing'] if ratio == 'auto' else ratio]
                    # Save before contacting the canvas. Changing it during writing can
                    # cancel this single-use submission without losing the model reply.
                    with self.lock:
                        card.update(sceneCache=dict(key=key, scene=scene), writerPresetName=preset['name'],
                                    written=dict(brief=brief, **scene))
                        self.update(message='正在准备画布')
                    prepared = self.native(dict(op='prepare', mode=action, cardId=card['id'],
                        styleId=style['id'] if style else None,
                        prompt=scene['prompt'], negative=scene['negative'], characters=scene['characters'],
                        width=width, height=height, canvasId=body.get('canvasId'),
                        newCanvas=body.get('newCanvas') is True))
                    with self.lock:
                        card['written'].update(prepared.get('preview', {}))
                        self.update(message=f"绘制原图 · 预计 {prepared['estimatedAnlas']} Anlas"
                                    if drawing else '正在填入画布')
                    result = self.native(dict(op='draw' if drawing else 'fill', id=prepared['id']))
                    with self.lock:
                        if drawing:
                            card.update(drawnStyleName=prepared.get('style') or '无画风',
                                        imagePath=result['image'], image=card['id'], imageLabel='原图已保存',
                                        imageRevision=uuid.uuid4().hex,
                                        imageWidth=card['written'].get('width'),
                                        imageHeight=card['written'].get('height'))
                        card['canvasId'] = result.get('canvasId')
                        self.update(phase='ready', message='绘制完成' if drawing else '提示词已填入画布', active=None)
            else:
                raise ValueError('未知星座卡操作。')
            def worker():
                try:
                    work()
                except Exception as exc:
                    with self.lock:
                        if action in ('plan', 'reroll') and self.stop.is_set():
                            self.update(phase='ready' if self.state['cards'] else 'idle', stopping=False,
                                        message='已停止抽牌', active=None)
                        elif isinstance(exc, NoSelection):
                            previous = '当前显示上次的牌。' if self.state['cards'] else ''
                            self.update(phase='empty', message=previous+str(exc), active=None)
                        else:
                            message = str(exc) or type(exc).__name__
                            if action in ('plan', 'reroll') and self.state['cards']:
                                message = '本次抽牌未完成，当前显示上次的牌。' + message
                            self.update(phase='error',message=message,active=None)
            threading.Thread(target=worker,daemon=True).start()
            return self.public()

    def image(self, ident):
        with self.lock:
            available = self.state['cards']
            path = next((c.get('imagePath') for c in available if c['id']==ident), None)
        return Path(path) if path else None
