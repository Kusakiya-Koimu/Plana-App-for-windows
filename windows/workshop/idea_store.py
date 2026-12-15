"""Offline idea catalog, durable settings/favorites and read-only live OC adapter."""
from pathlib import Path
from collections import Counter, defaultdict
import copy, hashlib, json, math, os, re, threading, time, unicodedata, uuid

SCHEMA = 'idea-library/v1'
MAX_BYTES = 64 * 1024 * 1024
MAX_ALIAS_LENGTH = 240
LOCK = threading.RLock()

class IdeaInvalid(ValueError): pass
class IdeaConflict(IdeaInvalid): pass

def encoded(value): return json.dumps(value, ensure_ascii=False, separators=(',', ':'), allow_nan=False).encode('utf-8')
def normalized(value): return re.sub(r'[\s_]+', '', unicodedata.normalize('NFKC', value)).casefold()
def uid(prefix): return prefix + '-' + uuid.uuid4().hex[:12]
def text(value, limit=300, empty=False):
    if not isinstance(value, str) or len(value) > limit or (not empty and not value.strip()):
        raise IdeaInvalid('文本为空、类型不正确或过长')
    return value.strip()

def atomic(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_name(path.name + '.' + uuid.uuid4().hex + '.tmp')
    try:
        with temp.open('wb') as f: f.write(data); f.flush(); os.fsync(f.fileno())
        os.replace(temp, path)
    finally:
        if temp.exists(): temp.unlink()

DEFAULT_PRESETS = [
    {'id': 'brief', 'name': '按素材清单画', 'template': '帮我画一张{scene}。\n\n主题：{themes}\n画面表现：{visuals}\n{note}\n\n{character_prompts}'},
    {'id': 'sentence', 'name': '一句话委托', 'template': '帮我画一张{scene}，主题是「{themes}」，画面表现参考「{visuals}」。\n{note}\n\n{character_prompts}'},
    {'id': 'skill', 'name': '自由构图（可换装）', 'template': '帮我画一张{scene}，把「{themes}」和「{visuals}」自然地用在同一个画面里。选择一个最有创意的瞬间来进行创作。\n\n{oc:保留角色的外貌特征，}服装可以随场景调整，动作和表情也由你来设计。\n{note}\n\n{character_prompts}'},
    {'id': 'keep-outfit', 'name': '自由构图（保留原服装）', 'template': '帮我绘制一张{scene}。围绕「{themes}」来画，画面表现参考「{visuals}」。{oc:请保留角色资料里的外貌和原服装，}选一个自然的动作和能看清动作的角度。\n{note}\n\n{character_prompts}'},
    {'id': 'discuss-compositions', 'name': '帮我选构图并画出来', 'template': '帮我画一张{scene}，主题是「{themes}」，画面表现参考「{visuals}」。思考最合适的视角、角色动作和视觉重点，绘制你觉得最好的构图方案。{oc:保留指定角色的外貌和服装。}\n{note}\n\n{character_prompts}'},
    {'id': 'material-composition', 'name': '按素材自由构思', 'template': '请结合以下素材自由构思插画并绘制。\n\n主题素材：{themes}\n构图、透视或技法：{visuals}\n人数：{count} 人\n使用角色：{characters}\n补充要求：{note}\n\n把素材自然地放在同一幅画里，不必逐项摆出来。角色动作放进角色框里和主提示词分开写。\n\n{character_prompts}'},
]

def launcher_roster(entries, selection_ids):
    records = []
    ungrouped = []
    owners = defaultdict(set)
    family_for = defaultdict(set)
    for entry in entries:
        prompt = entry['content']
        if not prompt.strip(): continue
        display = entry['name'].strip() or prompt[:20]
        tags = entry['tags']
        owner = next((t.split('：', 1)[1] for t in tags if t.startswith('归属：')), '')
        names = [t for t in tags[1:] if not t.startswith('归属：')] if tags[:1] == ['OC'] else []
        name = names[0] if names else display
        for alias in names or [name]:
            family_for[alias].add((name, owner))
        form = '基础' if name == display else display
        for prefix in names:
            if display.startswith(prefix + '（') and display.endswith('）'):
                form = display[len(prefix)+1:-1]
                break
        girl = bool(re.search(r'\b(?:\d*girls?|female|woman|women)\b', prompt, re.I))
        boy = bool(re.search(r'\b(?:\d*boys?|male|man|men)\b', prompt, re.I))
        records.append({'id':selection_ids.get(entry['id'], entry['id']), 'entryId':entry['id'],
                        'name':name, 'displayName':display, 'form':form, 'owner':owner, 'aliases':names[1:],
                        'prompt':prompt, 'genderHint':'girl' if girl and not boy else 'boy' if boy and not girl else 'unknown'})
        if not names:
            ungrouped.append(records[-1])
    for row in ungrouped:
        prefix, opening, tail = row['displayName'].rpartition('（')
        if opening and tail.endswith('）'):
            family = family_for.get(prefix, ())
            if len(family) == 1:
                parent, parent_owner = next(iter(family))
                if parent != row['name'] and (not row['owner'] or row['owner'] == parent_owner):
                    row.update(name=parent, owner=parent_owner, form=tail[:-1])
    for row in records:
        owners[row['name']].add(row['owner'])
    for row in records:
        if len(owners[row['name']]) > 1 and row['owner']:
            suffix = '（归属：' + row['owner'] + '）'
            row['name'] += suffix
            row['displayName'] += suffix
    return {'records':records, 'characters':len({r['name'] for r in records}), 'source':'启动器 OC 角色库',
            'fingerprint':hashlib.sha256(encoded(records)).hexdigest()}

def validate_category(c):
    if not isinstance(c,dict): raise IdeaInvalid('分类必须为对象')
    return {'id':text(c.get('id',uid('cat')),80), 'name':text(c.get('name'),60),
        'group':c.get('group') if c.get('group') in ('theme','visual') else 'theme',
        'description':text(c.get('description',''),500,True),
        'family':text(c.get('family','其他'),60), 'defaultEnabled':bool(c.get('defaultEnabled',True)),
        'randomizable':bool(c.get('randomizable',True))}

def validate_material(m, categories):
    if not isinstance(m,dict): raise IdeaInvalid('素材必须为对象')
    ids = m.get('categoryIds',[])
    if not isinstance(ids,list) or not ids or len(ids)>30 or any(i not in categories for i in ids): raise IdeaInvalid('素材需要至少一个有效分类')
    aliases = m.get('aliases',[])
    sources = m.get('sourceIds',[])
    if not isinstance(aliases,list) or len(aliases)>30 or not isinstance(sources,list) or len(sources)>100: raise IdeaInvalid('别名或来源列表不正确')
    uses = m.get('uses', [])
    if not isinstance(uses, list) or len(uses)>60: raise IdeaInvalid('素材用途列表不正确')
    if type(m.get('freeCastOnly', False)) is not bool: raise IdeaInvalid('仅限自由角色应为布尔值')
    people = m.get('minPeople',1)
    if type(people) is not int or not 1<=people<=6: raise IdeaInvalid('素材最低人数应为 1–6')
    exact = m.get('exactPeople', False)
    if type(exact) is not bool: raise IdeaInvalid('仅限该人数应为布尔值')
    group=m.get('drawGroup','')
    if group not in ('','bubble','sceneMeme'): raise IdeaInvalid('未知随机分组')
    return {**({'drawGroup':group} if group else {}),'id':text(m.get('id',uid('mat')),100), 'label':text(m.get('label'),120),
        'categoryIds':list(dict.fromkeys(ids)), 'aliases':list(dict.fromkeys(text(a,MAX_ALIAS_LENGTH) for a in aliases)),
        'sourceIds':list(dict.fromkeys(text(s,150) for s in sources)), 'minPeople':people,
        **({'uses':list(dict.fromkeys(text(u,60) for u in uses))} if uses else {}),
        **({'freeCastOnly':True} if m.get('freeCastOnly') else {}),
        **({'exactPeople':True} if exact else {}), 'note':text(m.get('note',''),2000,True)}

def keys(m): return {normalized(s) for s in [m['label']]+m.get('aliases',[]) if normalized(s)}

def validate_preset(p):
    if not isinstance(p,dict): raise IdeaInvalid('预设必须为对象')
    template = text(p.get('template'),12000)
    unknown = set(re.findall(r'\{([a-z_]+)\}',template))-{'themes','visuals','count','characters','character_prompts','note','scene'}
    if unknown: raise IdeaInvalid('未知占位符：'+', '.join(sorted(unknown)))
    return {'id':text(p.get('id',uid('preset')),80), 'name':text(p.get('name'),80), 'template':template}

def validate_settings(settings):
    if not isinstance(settings,dict) or len(encoded(settings))>200000: raise IdeaInvalid('设置格式错误或过大')
    for key,low,high in [('count',1,6),('themeCount',0,30),('visualCount',0,30),('batchCount',1,50)]:
        if key in settings and (type(settings[key]) is not int or not low<=settings[key]<=high): raise IdeaInvalid(key+' 超出范围')
    for key in ['girlsOnly','distinctCategories','useOC','varyBatch']:
        if key in settings and type(settings[key]) is not bool: raise IdeaInvalid(key+' 应为布尔值')
    if 'materialScope' in settings and settings['materialScope'] not in ('common','reviewed'): raise IdeaInvalid('素材范围无效')
    if 'sceneMemeMode' in settings and settings['sceneMemeMode'] not in ('rare','normal','off'): raise IdeaInvalid('整场景梗频率无效')
    if 'mode' in settings and settings['mode'] not in ('mixed','category'): raise IdeaInvalid('未知抽取模式')
    if 'note' in settings: text(settings['note'],12000,True)
    if 'direction' in settings: text(settings['direction'],160,True)
    if 'presetId' in settings: text(settings['presetId'],80)
    if 'rulePresetId' in settings: text(settings['rulePresetId'],80,True)
    if 'selected' in settings and (not isinstance(settings['selected'],list) or len(settings['selected'])>6 or not all(isinstance(x,str) and len(x)<=100 for x in settings['selected'])): raise IdeaInvalid('所选角色列表不正确')
    if 'categories' in settings:
        if not isinstance(settings['categories'],dict) or len(settings['categories'])>1000: raise IdeaInvalid('分类抽取设置格式错误')
        for value in settings['categories'].values():
            if not isinstance(value,dict) or type(value.get('enabled')) is not bool: raise IdeaInvalid('分类开关设置错误')
            weight=value.get('weight',1); count=value.get('count',1)
            if type(weight) not in (int,float) or not math.isfinite(weight) or not 0<=weight<=1000: raise IdeaInvalid('分类权重应为 0–1000')
            if type(count) is not int or not 0<=count<=20: raise IdeaInvalid('分类数量应为 0–20 的整数')
            if 'required' in value and type(value['required']) is not bool: raise IdeaInvalid('至少一项应为布尔值')
            if 'preferred' in value and type(value['preferred']) is not bool: raise IdeaInvalid('分类偏好应为布尔值')
            if 'expandReviewed' in value and type(value['expandReviewed']) is not bool: raise IdeaInvalid('已审核范围扩展设置应为布尔值')
            if 'purpose' in value:
                text(value['purpose'],60)
                if 'materialIds' in value: raise IdeaInvalid('请在用途筛选和手选清单中择一使用')
            if 'materialIds' in value:
                ids=value['materialIds']
                if not isinstance(ids,list) or not 1<=len(ids)<=100 or not all(isinstance(i,str) and 0<len(i)<=100 for i in ids) or len(set(ids))!=len(ids): raise IdeaInvalid('限定候选应为 1–100 个不重复的素材 ID')
    if 'families' in settings:
        if not isinstance(settings['families'],dict) or len(settings['families'])>1000: raise IdeaInvalid('大类设置格式错误')
        for name,value in settings['families'].items():
            text(name,60)
            if not isinstance(value,dict) or type(value.get('required',False)) is not bool: raise IdeaInvalid('大类至少一项设置错误')
            if 'preferred' in value and type(value['preferred']) is not bool: raise IdeaInvalid('大类偏好应为布尔值')
    return copy.deepcopy(settings)

RULE_FIELDS = ('count','useOC','girlsOnly','selected','mode','themeCount','visualCount','batchCount','distinctCategories','categories','families','sceneMemeMode','materialScope','varyBatch','direction')

def validate_rule_preset(p):
    if not isinstance(p,dict): raise IdeaInvalid('抽取规则预设必须为对象')
    settings=validate_settings(p.get('settings',{}))
    return {'id':text(p.get('id',uid('rule')),80),'name':text(p.get('name'),80),
            'settings':{k:v for k,v in settings.items() if k in RULE_FIELDS}}

def sync_active_rule(data, previous, saved):
    # Keep manual overrides on fields the preset editor left untouched.
    changes = {k:v for k,v in saved.items() if previous.get(k) != v}
    for key, default in [('direction',''), ('sceneMemeMode','rare'), ('families',{}), ('categories',{})]:
        if key in previous and key not in saved:
            changes[key] = default
    if 'categories' in changes:
        # As in applyRules, omitted categories are off even if enabled by default.
        categories = {}
        for c in data['categories']:
            rule = dict(changes['categories'].get(c['id'], {'enabled':False}))
            if not rule['enabled'] or c.get('randomizable') is False:
                rule.update(enabled=False, required=False)
            categories[c['id']] = rule
        changes['categories'] = categories
    data['settings'].update(changes)

def validate_snapshot(s):
    if not isinstance(s,dict): raise IdeaInvalid('创意必须为对象')
    s=copy.deepcopy(s)
    if 'direction' in s: text(s['direction'],160,True)
    if 'customBrief' in s and (not isinstance(s['customBrief'],str) or not s['customBrief'].strip()):
        raise IdeaInvalid('请先填写这张卡的委托。')
    if len(encoded(s))>250000: raise IdeaInvalid('单条创意数据过大')
    count=s.get('count')
    if type(count) is not int or not 1<=count<=6: raise IdeaInvalid('人数应为 1–6')
    chars=s.get('characters',[])
    use_oc=s.get('useOC',True)
    if type(use_oc) is not bool: raise IdeaInvalid('useOC 应为布尔值')
    if not isinstance(chars,list) or len(chars)!=(count if use_oc else 0): raise IdeaInvalid('人数与所选角色数量不符；不使用 OC 时角色列表必须为空')
    names=set()
    for c in chars:
        if not isinstance(c,dict): raise IdeaInvalid('角色格式错误')
        text(c.get('name')); text(c.get('prompt'),30000); text(c.get('displayName'))
        key=normalized(c['name'])
        if key in names: raise IdeaInvalid('同一个 OC 的不同形态不能重复占用人数')
        names.add(key)
    tokens=s.get('tokens',[])
    if not isinstance(tokens,list) or len(tokens)>100: raise IdeaInvalid('素材数量应不超过 100')
    labels=set()
    for token in tokens:
        if not isinstance(token,dict): raise IdeaInvalid('素材格式错误')
        key=normalized(text(token.get('label'),120))
        if key in labels: raise IdeaInvalid('同一创意内存在重复素材')
        labels.add(key)
        if token.get('group') not in ('theme','visual'): raise IdeaInvalid('素材分组错误')
        if token.get('drawGroup','') not in ('','bubble','sceneMeme'): raise IdeaInvalid('未知素材随机分组')
        reasons=token.get('requiredBy',[])
        if not isinstance(reasons,list) or any(not isinstance(x,str) for x in reasons): raise IdeaInvalid('必选标记格式错误')
    avoided=s.get('avoidGroups',[])
    related=s.get('related',[])
    if not isinstance(related,list) or len(related)>100: raise IdeaInvalid('素材联想列表格式错误')
    sources={t.get('id') for t in tokens}
    for row in related:
        if not isinstance(row,dict) or text(row.get('sourceId'),100) not in sources: raise IdeaInvalid('素材联想需要对应卡上的素材')
        text(row.get('id'),100);text(row.get('label'),120);text(row.get('tag'),MAX_ALIAS_LENGTH)
    supplements=s.get('supplements',[])
    if not isinstance(supplements,list): raise IdeaInvalid('卡片联想补充格式错误')
    for row in supplements:
        if not isinstance(row,dict): raise IdeaInvalid('联想素材格式错误')
        text(row.get('id'),100);text(row.get('label'),120);text(row.get('tag'),MAX_ALIAS_LENGTH)
        if 'categoryName' in row: text(row['categoryName'],60,empty=True)
        if 'locked' in row and type(row['locked']) is not bool: raise IdeaInvalid('联想锁定状态错误')
    if not isinstance(avoided,list) or any(g not in ('bubble','sceneMeme') for g in avoided): raise IdeaInvalid('本卡暂避分组无效')
    text(s.get('id'),100)
    return s

class IdeaStore:
    def __init__(self, root):
        self.root=Path(root); self.path=self.root/'idea-library.json'
        self._catalog_key=None; self._catalog=None

    def read(self):
        with LOCK:
            if not self.path.exists():
                seed_path=self.root/'idea-seed.json'
                if not seed_path.exists(): raise IdeaInvalid('素材种子文件尚未就绪')
                seed=json.loads(seed_path.read_text('utf-8-sig'))
                data={'schema':SCHEMA,'revision':1,'categories':[],'materials':[], 'sources':[],
                    'presets':copy.deepcopy(DEFAULT_PRESETS),'favorites':[],'settings':{},'lastResults':[]}
                self.merge(data,seed)
                atomic(self.path,encoded(data))
            data=json.loads(self.path.read_text('utf-8'))
            data.setdefault('rulePresets',[])
            if 'catalogFile' in data:
                # Only our own content-addressed files can be referenced by local state.
                name=data.pop('catalogFile')
                if not re.fullmatch(r'idea-catalog-[a-f0-9]{20}\.json',name): raise IdeaInvalid('素材文件引用无效')
                path=self.root/name
                key=(name,path.stat().st_mtime_ns)
                if key!=self._catalog_key:
                    self._catalog=json.loads(path.read_text('utf-8')); self._catalog_key=key
                data['materials']=self._catalog
                data['catalogBytes']=path.stat().st_size
            return data

    def ocs(self, entries=None):
        if not entries:
            return launcher_roster([], {})
        mapping_path = self.root/'.data-work'/'oc-selection-ids.json'
        selection_ids = json.loads(mapping_path.read_bytes()) if mapping_path.is_file() else {}
        return launcher_roster(entries, selection_ids)

    def commit(self, data, catalog_changed=True):
        data['revision']+=1; data['updatedAt']=time.strftime('%Y-%m-%dT%H:%M:%S%z')
        previous=json.loads(self.path.read_text('utf-8')) if self.path.exists() else {}
        if catalog_changed or not previous.get('catalogFile'):
            material_bytes=encoded(data['materials'])
            if len(material_bytes)>MAX_BYTES: raise IdeaInvalid('素材超过 64 MB，请整理后重试')
            name='idea-catalog-'+hashlib.sha256(material_bytes).hexdigest()[:20]+'.json'
            catalog_path=self.root/name
            if not catalog_path.exists(): atomic(catalog_path,material_bytes)
        else:
            name=previous['catalogFile']; catalog_path=self.root/name
        state={k:v for k,v in data.items() if k not in ('materials','catalogBytes')}
        state['catalogFile']=name
        content=encoded(state)
        if len(content)>8*1024*1024: raise IdeaInvalid('设置与收藏超过 8 MB，请导出并整理')
        backups=self.root/'idea-backups'; backups.mkdir(exist_ok=True)
        if self.path.exists(): atomic(backups/(str(time.time_ns())+'.json'),self.path.read_bytes())
        atomic(self.path,content)
        for old in sorted(backups.glob('*.json'))[:-8]: old.unlink()
        # Retain only catalogs referenced by live state or its eight small backups.
        refs=[(old,json.loads(old.read_text('utf-8')).get('catalogFile')) for old in sorted(backups.glob('*.json'))]
        def referenced_size():
            return sum((self.root/ref).stat().st_size for ref in {name}|{ref for _,ref in refs if ref})+sum(old.stat().st_size for old,_ in refs)
        while refs and referenced_size()>192*1024*1024:
            old,_=refs.pop(0);old.unlink()
        live={name}|{ref for _,ref in refs if ref}
        for old in self.root.glob('idea-catalog-*.json'):
            if old.name not in live: old.unlink()
        data['catalogBytes']=catalog_path.stat().st_size
        return data

    def merge(self,data,payload):
        if not isinstance(payload,dict): raise IdeaInvalid('请导入包含 categories 和 materials 的 JSON 对象')
        cats=payload.get('categories',[]); rows=payload.get('materials',[])
        if not isinstance(cats,list) or not isinstance(rows,list) or len(cats)>1000 or len(rows)>1000000: raise IdeaInvalid('分类或素材列表格式错误 / 过大')
        cat_map={}; added=merged=0
        for c in cats:
            c=validate_category(c)
            existing=next((v for v in data['categories'] if normalized(v['name'])==normalized(c['name']) and v['group']==c['group'] and (v.get('family','其他')==c['family'] or v['id']==c['id'])),None)
            if existing: cat_map[c['id']]=existing['id']
            else:
                old_id=c['id']
                if any(v['id']==c['id'] for v in data['categories']): c['id']=uid('cat')
                cat_map[old_id]=c['id']; data['categories'].append(c)
        valid={c['id'] for c in data['categories']}
        index={k:m for m in data['materials'] for k in keys(m)}
        material_ids={m['id'] for m in data['materials']}
        for row in rows:
            if not isinstance(row,dict): raise IdeaInvalid('素材应为对象')
            row=copy.deepcopy(row)
            row['categoryIds']=[cat_map.get(x,x) for x in row.get('categoryIds',[])]
            m=validate_material(row,valid)
            matches={index[k]['id'] for k in keys(m) if k in index}
            if len(matches)>1: raise IdeaInvalid('别名同时指向多条现有素材，请先整理：'+m['label'])
            existing=next((index[k] for k in keys(m) if k in index),None)
            if existing:
                existing['categoryIds']=list(dict.fromkeys(existing['categoryIds']+m['categoryIds']))
                existing['sourceIds']=list(dict.fromkeys(existing.get('sourceIds',[])+m['sourceIds']))
                existing['aliases']=list(dict.fromkeys(existing.get('aliases',[])+m['aliases']+([m['label']] if normalized(m['label'])!=normalized(existing['label']) else [])))
                if m.get('uses'):
                    existing['uses']=list(dict.fromkeys(existing.get('uses',[])+m['uses']))
                if m.get('freeCastOnly'): existing['freeCastOnly']=True
                if m.get('drawGroup') and not existing.get('drawGroup'): existing['drawGroup']=m['drawGroup']
                minimum=max(existing.get('minPeople',1),m['minPeople'])
                for item in (existing, m):
                    if item.get('exactPeople') and item.get('minPeople',1)!=minimum:
                        raise IdeaInvalid('同名素材的人数要求冲突：'+m['label'])
                existing['minPeople']=minimum
                if m.get('exactPeople'): existing['exactPeople']=True
                for k in keys(existing): index[k]=existing
                merged+=1
            else:
                if m['id'] in material_ids: m['id']=uid('mat')
                data['materials'].append(m)
                material_ids.add(m['id'])
                for k in keys(m): index[k]=m
                added+=1
        sources=payload.get('sources',[])
        if not isinstance(sources,list): raise IdeaInvalid('来源列表格式错误')
        for source in sources:
            if not isinstance(source,dict): raise IdeaInvalid('来源应为对象')
            source=copy.deepcopy(source); source['id']=text(source.get('id'),150); text(source.get('title'),500)
            if len(encoded(source))>10000: raise IdeaInvalid('来源说明过长')
            if not any(x['id']==source['id'] for x in data['sources']): data['sources'].append(source)
        return {'added':added,'merged':merged,'categories':len(data['categories'])}

    def mutate(self,action,body):
        with LOCK:
            data=self.read()
            if body.get('revision')!=data['revision']: raise IdeaConflict('Idea 库已在其他窗口更新，请刷新后重试；当前输入仍保留')
            catalog_changed=action in ('material-save','material-delete','category-delete','import')
            if catalog_changed: data['materials']=copy.deepcopy(data['materials'])
            if action=='workspace':
                data['settings']=validate_settings(body.get('settings',{}))
                if 'sceneCycle' in body:
                    cycle = body['sceneCycle']
                    data.setdefault('sceneHistory', {})[text(cycle['key'], 12)] = [text(mid, 100) for mid in cycle['ids']]
                if 'results' in body:
                    if not isinstance(body['results'],list) or len(body['results'])>50: raise IdeaInvalid('每批最多 50 条')
                    data['lastResults']=[validate_snapshot(s) for s in body['results']]
            elif action=='material-save':
                m=validate_material(body.get('material'),{c['id'] for c in data['categories']})
                if 'status' in body:
                    from idea_native import signature
                    if body['status'] not in ('pending','reviewed','common','archived'): raise IdeaInvalid('未知审核状态')
                    data['settings'].setdefault('materialReviews',{})[m['id']]=[signature(m),body['status']]
                for old in data['materials']:
                    if old['id']!=m['id'] and keys(m)&keys(old): raise IdeaInvalid('素材或别名已存在：'+old['label'])
                data['materials']=[x for x in data['materials'] if x['id']!=m['id']]+[m]
            elif action=='material-delete':
                data['materials']=[m for m in data['materials'] if m['id']!=body.get('id')]
            elif action=='category-save':
                c=validate_category(body.get('category'))
                if any(x['id']!=c['id'] and normalized(x['name'])==normalized(c['name']) and x['group']==c['group'] and x.get('family','其他')==c['family'] for x in data['categories']): raise IdeaInvalid('同大类中的分类名称已存在')
                data['categories']=[x for x in data['categories'] if x['id']!=c['id']]+[c]
            elif action=='category-delete':
                cid=body.get('id')
                if any(m['categoryIds']==[cid] for m in data['materials']): raise IdeaInvalid('此分类仍有独占素材，请先移动或删除这些素材')
                data['categories']=[c for c in data['categories'] if c['id']!=cid]
                for m in data['materials']: m['categoryIds']=[x for x in m['categoryIds'] if x!=cid]
            elif action=='card-brief':
                card=next((c for c in data['lastResults'] if c['id']==body['id']),None)
                if card is None: raise IdeaConflict('这张卡已更新，请重新读取。')
                if body['brief'] is None: card.pop('customBrief',None)
                else:
                    card['customBrief']=body['brief']
                    validate_snapshot(card)
            elif action=='preset-save':
                p=validate_preset(body.get('preset'))
                data['presets']=[x for x in data['presets'] if x['id']!=p['id']]+[p]
            elif action=='preset-delete':
                if len(data['presets'])<=1: raise IdeaInvalid('请至少保留一个导出预设')
                data['presets']=[p for p in data['presets'] if p['id']!=body.get('id')]
            elif action=='rule-preset-save':
                p=validate_rule_preset(body.get('preset'))
                if any(x['id']!=p['id'] and normalized(x['name'])==normalized(p['name']) for x in data['rulePresets']): raise IdeaInvalid('抽取规则预设名称已存在，请修改名称或更新原预设')
                if len(data['rulePresets'])>=100 and not any(x['id']==p['id'] for x in data['rulePresets']): raise IdeaInvalid('最多保存 100 个抽取规则预设')
                existing=next((i for i,x in enumerate(data['rulePresets']) if x['id']==p['id']),None)
                if existing is None:
                    data['rulePresets'].append(p)
                else:
                    if data['settings'].get('rulePresetId') == p['id']:
                        sync_active_rule(data, data['rulePresets'][existing]['settings'], p['settings'])
                    data['rulePresets'][existing] = p
            elif action=='rule-preset-delete':
                data['rulePresets']=[p for p in data['rulePresets'] if p['id']!=body.get('id')]
                if data.get('settings',{}).get('rulePresetId')==body.get('id'):
                    data['settings'].update(rulePresetId='',direction='')
            elif action=='import':
                payload=body.get('payload')
                if not isinstance(payload,dict): raise IdeaInvalid('导入格式应为 JSON 对象')
                if body.get('mode')=='restore':
                    if payload.get('schema')!=SCHEMA: raise IdeaInvalid('恢复需要完整的 idea-library/v1 备份')
                    if 'catalogFile' in payload or not isinstance(payload.get('materials'),list):
                        raise IdeaInvalid('这是内部状态文件，不是完整备份；请使用网页导出的完整备份，或连同对应素材文件恢复')
                    revision=data['revision']
                    data={'schema':SCHEMA,'revision':revision,'categories':[],'materials':[],'sources':[],
                        'presets':[],'rulePresets':[],'favorites':[],'settings':{},'lastResults':[]}
                elif body.get('mode','merge')!='merge': raise IdeaInvalid('未知导入方式')
                summary=self.merge(data,payload)
                if body.get('mode')=='restore':
                    for key,limit in [('presets',100),('rulePresets',100),('favorites',5000),('lastResults',50)]:
                        values=payload.get(key,[])
                        if not isinstance(values,list) or len(values)>limit: raise IdeaInvalid(key+' 列表格式错误或过大')
                    data['presets']=[validate_preset(p) for p in payload.get('presets',DEFAULT_PRESETS)] or copy.deepcopy(DEFAULT_PRESETS)
                    data['rulePresets']=[validate_rule_preset(p) for p in payload.get('rulePresets',[])]
                    data['favorites']=[validate_snapshot(s) for s in payload.get('favorites',[])]
                    data['lastResults']=[validate_snapshot(s) for s in payload.get('lastResults',[])]
                    for key in ['presets','rulePresets','favorites','lastResults']:
                        ids=[x['id'] for x in data[key]]
                        if len(ids)!=len(set(ids)): raise IdeaInvalid(key+' 中有重复编号')
                    data['settings']=validate_settings(payload.get('settings',{}))
                if len(encoded(data))>MAX_BYTES: raise IdeaInvalid('导入后超过 64 MB 上限')
                if body.get('dryRun'): return {'preview':summary}
                data['lastImport']=summary
            else: raise IdeaInvalid('未知 Idea 操作')
            result=self.commit(data,catalog_changed)
            if body.get('revisionOnly'): return {'revision':result['revision']}
            if body.get('compact') and not catalog_changed:
                return {k:v for k,v in result.items() if k!='materials'}
            return result
