/* Pure offline sampling / export functions. Shared by the browser and Node tests. */
(function (root) {
  'use strict';
  const norm = s => String(s).normalize('NFKC').replace(/[\s_]+/g, '').toLocaleLowerCase();
  const choose = (items, random) => items[Math.min(items.length - 1, Math.floor(random() * items.length))];
  const weighted = (items, random) => {
    const total = items.reduce((n, x) => n + x.weight, 0);
    if (!(total > 0)) throw Error('没有可抽取的分类：请开启分类并设置大于 0 的权重。');
    let value = random() * total;
    for (const item of items) { value -= item.weight; if (value < 0) return item; }
    return items[items.length - 1];
  };
  const integer = (value, min, max, label) => {
    const n = Number(value);
    if (!Number.isInteger(n) || n < min || n > max) throw Error(`${label}应为 ${min}–${max} 的整数。`);
    return n;
  };
  const indexes = new WeakMap();
  const reviewIndexes = new WeakMap();
  const emptyApprovals = {};
  const LEGACY_VISUAL_FAMILY = '构图与表现';
  function familyMatches(category, name) {
    const actual=category.family||'其他';
    return actual===name || (name===LEGACY_VISUAL_FAMILY && category.group==='visual' && ['构图','表现'].includes(actual));
  }
  const familyRequired = (category, options) => !!(options.families?.[category.family||'其他']?.required ||
    (options.families?.[LEGACY_VISUAL_FAMILY]?.required && familyMatches(category,LEGACY_VISUAL_FAMILY)));
  function categoryWeight(category, options) {
    const setting=options.categories[category.id];
    const preferred=setting.preferred || options.families?.[category.family||'其他']?.preferred;
    const weight = Number(setting.weight ?? 1) * (preferred && options.mode!=='category' ? 3 : 1);
    // In a star deal, reduce repeat odds relative to the category's configured weight.
    const used = options.categoryUsage?.get(category.id) || 0;
    return used && weight > 0 ? weight / (1 + used / weight) : weight;
  }
  function reviewSignature(m) {
    const fields=[m.label,[...m.categoryIds].sort(),m.minPeople||1,[...(m.aliases||[])].sort()];
    if(m.exactPeople)fields.push(true);
    return JSON.stringify(fields);
  }
  function fitsPeople(m, count) {
    const people=m.minPeople||1;
    if(m.exactPeople ? count!==people : count<people)return false;
    if(!m.categoryIds.includes('quantities'))return true;
    const names=[m.label,...(m.aliases||[])];
    if(names.includes('solo')&&count!==1)return false;
    for(const name of names){
      const exact=name.match(/^([1-6])(\+)?(?:girls?|boys?|others?)$/);
      if(exact&&(exact[2]?count<Number(exact[1]):count!==Number(exact[1])))return false;
    }
    return true;
  }
  function reviewStatus(m, manifest, approvals=emptyApprovals) {
    const entry=approvals[m.id]||manifest.items[m.id];
    return entry&&entry[0]===reviewSignature(m)&&['reviewed','common','archived'].includes(entry[1])?entry[1]:'pending';
  }
  function reviewedCatalog(catalog, manifest, scope='common', approvals=emptyApprovals) {
    let cached=reviewIndexes.get(catalog.materials);
    if(!cached||cached.manifest!==manifest||cached.approvals!==approvals){
      const common=[],reviewed=[],pending=[],archived=[];
      for(const m of catalog.materials){
        const status=reviewStatus(m,manifest,approvals);
        if(status==='pending') pending.push(m);
        else if(status==='archived') archived.push(m);
        else {
          reviewed.push(m);
          if(status==='common') common.push(m);
        }
      }
      cached={manifest,approvals,common,reviewed,pending,archived};reviewIndexes.set(catalog.materials,cached);
    }
    return {...catalog,materials:cached[scope]||cached.common};
  }
  const hasChinese = s => /[\u3400-\u9fff]/u.test(s);
  const isEnglish = s => /[a-zA-Z]/.test(s) && !/[\u3400-\u9fff\u3040-\u30ff\uac00-\ud7af]/u.test(s);
  function materialNames(material) {
    const label=String(material.label||'').trim(), aliases=material.aliases||[];
    const suffix=label.match(/^(.*?)\s*[（(]([^\u3400-\u9fff\u3040-\u30ff\uac00-\ud7af]+)[)）]$/u);
    const bilingual=suffix&&hasChinese(suffix[1])&&isEnglish(suffix[2]);
    const en=isEnglish(label)?label:aliases.find(isEnglish)||(bilingual?suffix[2].trim():'');
    let zh=hasChinese(label)?label:aliases.find(hasChinese)||'';
    // Only strip a matching English tag; keep meaningful Chinese qualifiers.
    if(bilingual&&norm(suffix[2])===norm(en))zh=suffix[1].trim();
    return {zh,en};
  }
  function nameSnapshot(material) {
    const names=materialNames(material);
    return names.en?{names}:{};
  }
  function materialText(token, language='zh', catalog=null) {
    const original=materialNames(token), current=catalog?materialNames(index(catalog).byId.get(token.id)||token):original;
    const names=token.names||{zh:original.zh||current.zh,en:original.en||current.en};
    const zh=names.zh||'',en=names.en||'',fallback=token.label||'';
    if(language==='en')return en||zh||fallback;
    if(language==='zh-en'&&zh&&en&&norm(zh)!==norm(en))return `${zh}（${en}）`;
    return zh||en||fallback;
  }
  function index(catalog) {
    let idx = indexes.get(catalog.materials);
    if (idx) return idx;
    idx = {byId:new Map(), byCategory:new Map(), eligible:new Map(), search:new Map()};
    for (const m of catalog.materials) {
      idx.byId.set(m.id,m);
      idx.search.set(m.id,norm([m.label,...(m.aliases||[]),...(m.uses||[])].join(' ')));
      for (const cid of m.categoryIds) {
        if (!idx.byCategory.has(cid)) idx.byCategory.set(cid,[]);
        idx.byCategory.get(cid).push(m);
      }
    }
    indexes.set(catalog.materials,idx); return idx;
  }
  const drawGroupNames = {bubble:'漫画气泡', sceneMeme:'整场景梗'};
  const lookupTag = s => s.trim().toLowerCase().replace(/\s+/g,'_');
  function relationTags(material, bindings) {
    if(bindings && Object.hasOwn(bindings,material.id))return bindings[material.id]?[bindings[material.id]]:[];
    return [...new Set([materialNames(material).en,...(material.aliases||[])]
      .filter(isEnglish).map(lookupTag))];
  }
  function relatedSupplements(idea) {
    // Old cards store choices under their source token. New choices belong to the whole card.
    const rows=idea.supplements??idea.related??[];
    return [...new Map(rows.map(row=>[row.id,row])).values()];
  }
  function carryRelated(idea, previous=idea) {
    if(previous?.supplements){
      return {...idea,supplements:previous.supplements.filter(row=>row.locked!==false)};
    }
    if(!previous?.related?.length)return idea;
    const tokens=new Set(idea.tokens.map(t=>t.id));
    return {...idea,related:relatedSupplements(previous).filter(row=>tokens.has(row.sourceId))};
  }
  function relatedMaterials(catalog, options, idea, matches, explore=false, lookupCategories=null, bindings=null, sourceTag='', limit=6) {
    const idx=index(catalog);
    if(!idx.byTag||idx.bindingMap!==bindings){
      idx.byTag=new Map();
      idx.bindingMap=bindings;
      for(const m of catalog.materials)for(const tag of relationTags(m,bindings)){
        if(!idx.byTag.has(tag)||m.aliases?.[0]===tag)idx.byTag.set(tag,m);
      }
    }
    const seen=new Set(idea.tokens.map(t=>t.id)),categories=new Map(catalog.categories.map(c=>[c.id,c]));
    const choices=[];
    const ranked=matches.filter(m=>explore||m.kind!==0).sort((a,b)=>(b.kind??1)-(a.kind??1));
    for(const match of ranked){
      const m=idx.byTag.get(lookupTag(match.tag));
      if(!m||match.tag===sourceTag||seen.has(m.id)||!fitsPeople(m,idea.count))continue;
      if(idea.avoidGroups?.includes(m.drawGroup)||(m.drawGroup==='sceneMeme'&&options.sceneMemeMode==='off'))continue;
      const c=m.categoryIds.map(id=>categories.get(id)).find(c=>{
        const cfg=options.categories?.[c?.id];
        if(!cfg?.enabled||c.randomizable===false||!allowedMaterial(cfg,m,options.materialScope,idea.useOC))return false;
        if(lookupCategories&&!lookupCategories.includes(c.id))return false;
        if(idea.useOC!==false&&['quantities','appearance','identity'].includes(c.id))return false;
        return options.mode==='category'?cfg.count>0:options[c.group+'Count']>0&&(cfg.weight>0||cfg.required||familyRequired(c,options));
      });
      if(!c)continue;
      choices.push({id:m.id,label:m.label,tag:match.tag,count:match.count,kind:match.kind??1,categoryId:c.id,categoryName:c.name});
      seen.add(m.id);
    }
    const result=[];
    for(const kind of [2,1,0]){
      const seenCategories=new Set(),rest=[];
      for(const row of choices.filter(r=>r.kind===kind)){
        (seenCategories.has(row.categoryId)?rest:result).push(row);
        seenCategories.add(row.categoryId);
      }
      result.push(...rest);
    }
    return result.slice(0,limit);
  }
  async function cardRelatedMaterials(catalog, options, idea, lookup, sourceCatalog=catalog) {
    const sources=index(sourceCatalog).byId, candidates=index(catalog).byId;
    const groups=await Promise.all(idea.tokens.map(async token=>{
      const m=sources.get(token.id);
      if(!m)return [];
      const relations=await lookup(m);
      return relations.flatMap(({source,matches,categories,bindings})=>
        relatedMaterials(catalog,options,idea,matches,true,categories,bindings,source,Infinity)
      );
    }));
    const rows=new Map();
    const rounds=Math.max(0,...groups.map(g=>g.length));
    for(let i=0;i<rounds;i++)for(const [sourceIndex,group] of groups.entries()){
      const row=group[i];
      if(!row||rows.has(row.id))continue;
      const names=materialNames(candidates.get(row.id));
      rows.set(row.id,{id:row.id,sourceId:idea.tokens[sourceIndex].id,label:names.zh||row.label,tag:names.en||row.tag,categoryName:row.categoryName});
    }
    return [...rows.values()];
  }
  function markRequirements(tokens, categories, leafIds, familyNames) {
    for (const token of tokens) delete token.requiredBy;
    const mark = (token, name) => { if (token) (token.requiredBy ||= []).push(name); };
    for (const id of leafIds) {
      const token = tokens.find(t => t.categoryId === id);
      if (token) mark(token, token.categoryName);
    }
    for (const name of familyNames) {
      const matches = tokens.filter(t => familyMatches(categories.find(c => c.id === t.categoryId) || {}, name));
      mark(matches.find(t => t.requiredBy) || matches[0], name);
    }
    return tokens;
  }
  // Only curated shortlists marked by the preset expand in the reviewed pool.
  // Topic anchors and user selections keep their exact limits in both scopes.
  const materialLimit = (rule, scope) =>
    scope === 'reviewed' && rule?.expandReviewed ? undefined : rule?.materialIds;
  // Usage is about the slot on this card. It never grants review status.
  function allowedMaterial(rule, material, scope, useOC) {
    if (useOC !== false && material.freeCastOnly) return false;
    if (rule?.purpose && !material.uses?.includes(rule.purpose)) return false;
    return materialLimit(rule, scope)?.includes(material.id) ?? true;
  }
  // Sampling, rule checks and the searchable list use the same material filters.
  function candidateGroups(idx, c, options) {
    if (c.randomizable === false) return [];
    const count = Number(options.count);
    const rule=options.categories?.[c.id];
    const ids=materialLimit(rule, options.materialScope);
    const key=JSON.stringify([c.id,count,ids,rule?.purpose,options.useOC!==false]);
    if (!idx.eligible.has(key)) {
      const groups = new Map();
      const candidates=ids?ids.map(id=>idx.byId.get(id)).filter(m=>m?.categoryIds.includes(c.id)):idx.byCategory.get(c.id)||[];
      for (const m of candidates) {
        if (!fitsPeople(m,count) || !allowedMaterial(rule,m,options.materialScope,options.useOC)) continue;
        const group = m.drawGroup || '';
        if (!groups.has(group)) groups.set(group, {members:[], labels:new Set()});
        const bucket=groups.get(group);
        bucket.members.push(m);
        bucket.labels.add(norm(m.label));
      }
      idx.eligible.set(key, groups);
    }
    return [...idx.eligible.get(key)].filter(([group]) =>
      !options.avoidGroups?.includes(group) && !(group === 'sceneMeme' && options.sceneMemeMode === 'off'));
  }
  function candidates(catalog, c, options) {
    return candidateGroups(index(catalog), c, options).flatMap(([,bucket]) => bucket.members);
  }
  // Scene identity is independent of lighting, palette and cast. Commit only
  // accepted draws: retries, previews and held cards never advance the cycle.
  function sceneCycle(options, previous, history) {
    if (!options.varyBatch) return;
    let categoryId = 'scene_ideas';
    let key = options.count + '/' + options.materialScope;
    if (!options.categories?.scene_ideas?.enabled) {
      // The built-in rules mix catalog tags and curated combinations in one rotation.
      const deck = /^plana-r18-(nude|solo|toy|touch|oral|outer|pair|yuri|bdsm|trio)$/.exec(options.rulePresetId);
      if (!deck || !options.categories?.restricted?.enabled) return;
      categoryId = 'restricted';
      key = 'r18/' + deck[1] + '/' + options.count;
    }
    const recent = new Set(previous.flatMap(card => card.tokens.filter(t => t.categoryId === categoryId).map(t => t.id)));
    const seen = new Set(history ?? options.sceneHistory?.[key]);
    return {
      categoryId, key, seen,
      prefer(pool) {
        const fresh = pool.filter(m => !seen.has(m.id));
        const choices = fresh.length ? fresh : pool;
        const other = choices.filter(m => !recent.has(m.id));
        return other.length ? other : choices;
      },
      accept(tokens) {
        for (const t of tokens) {
          if (t.categoryId !== categoryId || t.locked) continue;
          if (seen.has(t.id)) seen.clear();
          seen.add(t.id);
        }
      }
    };
  }
  function sample(catalog, options, locked = [], random = Math.random, usage = null) {
    const count = integer(options.count, 1, 6, '人数');
    const taken = new Set(), result = [];
    const categories = catalog.categories, idx=index(catalog);
    const config = id => options.categories?.[id] || {enabled:false, weight:1, count:1};
    const held = c => result.filter(t=>t.categoryId===c.id).length;
    const groupHeld = group => result.filter(t=>t.group===group).length;
    for (const token of locked) {
      if (!token.locked) continue;
      const material = idx.byId.get(token.id);
      if (!material) throw Error(`锁定素材「${token.label}」已被删除或不在当前素材范围中，请解除锁定或切换素材范围。`);
      if ((material.minPeople || 1) > count) throw Error(`锁定素材「${material.label}」至少需要 ${material.minPeople} 人。`);
      if (!fitsPeople(material,count)) throw Error(`锁定素材「${material.label}」与当前人数不一致，请解锁或调整人数。`);
      if (taken.has(norm(material.label))) throw Error('锁定内容有重复素材。');
      const category = categories.find(c => c.id === token.categoryId);
      if (!category || !material.categoryIds.includes(category.id)) throw Error('锁定素材的分类已变化，请解除锁定后重抽。');
      if (category.randomizable === false) throw Error(`「${category.name}」仅供查阅，请先解除该素材的锁定。`);
      if(!allowedMaterial(config(category.id),material,options.materialScope,options.useOC))throw Error('锁定的「'+material.label+'」不在本次限定的素材中，请解锁该素材或解除素材限定。');
      const next={...token, label:material.label, group:category.group, categoryName:category.name};
      delete next.names;
      delete next.drawGroup;
      if (material.drawGroup) next.drawGroup = material.drawGroup;
      result.push({...next,...nameSnapshot(material)});
      taken.add(norm(material.label));
    }
    const slotsByCategory = new Map();
    const remaining = c => {
      if (slotsByCategory.has(c.id)) return slotsByCategory.get(c.id);
      const slots = [];
      for (const [group, {members,labels}] of candidateGroups(idx,c,options)) {
        const intersects = [...taken].some(label=>labels.has(label));
        const pool = intersects ? members.filter(m => !taken.has(norm(m.label))) : members;
        if (!pool.length) continue;
        let weight = pool.length;
        if (group === 'bubble') weight = 1;
        if (group === 'sceneMeme' && options.sceneMemeMode !== 'normal') weight = 0.5;
        slots.push({pool, weight});
      }
      slotsByCategory.set(c.id,slots);
      return slots;
    };
    const free = c => remaining(c).length > 0;
    const take = c => {
      const slots = remaining(c);
      if (!slots.length) throw Error(`「${c.name}」没有足够的不重复素材，请检查人数、整场景梗频率或本卡暂避。`);
      const slot = slots.length === 1 ? slots[0] : weighted(slots,random);
      let candidates=slot.pool;
      if(usage?.size){
        let min=Infinity;
        const leastUsed=[];
        for(const item of candidates){
          const times=usage.get(item.id)||0;
          if(times<min){min=times;leastUsed.length=0;}
          if(times===min)leastUsed.push(item);
        }
        candidates=leastUsed;
      }
      if (c.id === options.sceneCycle?.categoryId) candidates = options.sceneCycle.prefer(candidates);
      const m = choose(candidates,random);
      taken.add(norm(m.label));
      slotsByCategory.clear();
      result.push({id:m.id, label:m.label, ...nameSnapshot(m), ...(m.drawGroup && {drawGroup:m.drawGroup}), categoryId:c.id, categoryName:c.name, group:c.group, locked:false});
    };
    const targets={theme:integer(options.themeCount??0,0,30,'内容总数'),visual:integer(options.visualCount??0,0,30,'画面总数')};
    const categoryTarget=c=>config(c.id).enabled?integer(config(c.id).count??1,0,20,'分类抽取数量'):held(c);
    const room=c=>options.mode==='category'?held(c)<categoryTarget(c):groupHeld(c.group)<targets[c.group]&&(!options.distinctCategories||held(c)===0);
    const drawRequired=c=>{if(!room(c))throw Error(`「${c.name}」至少一项与抽取数量冲突，请增加数量或减少必选分类。`);take(c);};
    for(const group of ['theme','visual'])if(options.mode!=='category'&&groupHeld(group)>targets[group])throw Error('锁定素材数量超过总数，请增加抽取数量或解锁。');
    if(options.mode==='category')for(const c of categories)if(held(c)>categoryTarget(c))throw Error(`「${c.name}」的锁定数超过抽取数量，请调高数量或解锁。`);
    // Leaf requirements are satisfied first; a leaf also satisfies its parent.
    const poolSize = c => remaining(c).reduce((n,slot) => n + slot.pool.length, 0);
    const requiredLeaves=options.mode==='category'?[]:categories.filter(c=>config(c.id).required);
    const required=requiredLeaves.filter(c=>!held(c)).sort((a,b)=>poolSize(a)-poolSize(b));
    for(const c of required){if(!config(c.id).enabled)throw Error(`「${c.name}」要求至少一项，但分类已关闭。`);drawRequired(c);}
    // Specific parents precede the old union so one token may satisfy both.
    const requirements=options.mode==='category'?[]:Object.entries(options.families||{}).sort((a,b)=>Number(a[0]===LEGACY_VISUAL_FAMILY)-Number(b[0]===LEGACY_VISUAL_FAMILY));
    for(const [name,setting] of requirements){
      if(!setting.required||result.some(t=>familyMatches(categories.find(c=>c.id===t.categoryId)||{},name)))continue;
      const pool=categories.filter(c=>familyMatches(c,name)&&config(c.id).enabled&&room(c)&&free(c)).map(c=>({c,weight:Math.max(0,categoryWeight(c,options)||0)}));
      if(!pool.length)throw Error(`大类「${name}」要求至少一项，但没有可用名额或素材，请开启其小类、增加数量或调整人数。`);
      if(!pool.some(x=>x.weight>0))pool.forEach(x=>x.weight=1);
      drawRequired(weighted(pool,random).c);
    }
    for (const group of ['theme','visual']) {
      const active = categories.filter(c => c.randomizable !== false && c.group === group && config(c.id).enabled);
      if (options.mode === 'category') {
        for (const c of active) {
          const target = categoryTarget(c);
          while(held(c)<target)take(c);
        }
      } else {
        const target = targets[group];
        for (let i = groupHeld(group); i < target; i++) {
          const pools = active.filter(c => (!options.distinctCategories || !held(c))&&free(c)).map(c => ({c, weight:categoryWeight(c,options)})).filter(x => Number.isFinite(x.weight) && x.weight > 0);
          if (!pools.length) throw Error(`${group === 'theme' ? '内容' : '画面'}素材不足，请开启更多分类、增加人数或减少抽取数量${options.distinctCategories?'，也可关闭“同分类最多 1 项”':''}。`);
          const selected = weighted(pools,random); take(selected.c);
        }
      }
    }
    if (!result.length) throw Error('至少抽取一个内容或画面素材。');
    if (result.length > 100) throw Error('单条创意最多 100 个素材，请减少分类抽取数量。');
    return markRequirements(result, categories, requiredLeaves.map(c=>c.id), requirements.filter(([,s])=>s.required).map(([name])=>name));
  }
  function materialUsage(tokens) {
    const usage=new Map();
    for(const t of tokens)usage.set(t.id,(usage.get(t.id)||0)+1);
    return usage;
  }
  const hasLocks=idea=>idea.supplements?.some(r=>r.locked!==false)||idea.tokens.some(t=>t.locked)||(idea.useOC!==false&&idea.castLocked);
  // Each batch slot keeps its own locks, including fully constrained cards.
  function sampleBatch(catalog, options, previous, records, random = Math.random) {
    const size=integer(options.batchCount,1,50,'批量数量');
    const lost=previous.findIndex((idea,i)=>i>=size&&hasLocks(idea));
    if(lost!==-1)throw Error(`IDEA ${String(lost+1).padStart(2,'0')} 有锁定内容，请保留至少 ${lost+1} 张卡片或先解锁。`);
    const seen=new Set([...(options.seenSignatures || []), ...previous.map(signature)]), batch=[];
    // Manual draws prefer new combinations but can exhaust a small, hand-picked pool.
    const used = new Set();
    const cycle = options.sceneCycle || sceneCycle(options, previous);
    const usage=options.varyBatch ? materialUsage(previous.flatMap(card=>card.tokens.filter(t=>t.locked))) : null;
    for(let slot=0;slot<size;slot++){
      const old=previous[slot];let next=null,fallback=null,reusable=null;
      try{
        if(options.useOC!==false&&old?.useOC!==false&&old?.castLocked&&old.characters.length!==options.count)
          throw Error('锁定角色数量与当前人数不同，请解锁角色或调整人数。');
        for(let attempt=0;attempt<30;attempt++){
          // If the least-used pool keeps reproducing old cards, allow ordinary draws.
          const preferUnused=attempt<20 ? usage : null;
          const candidate={count:options.count,useOC:options.useOC!==false,
            ...(options.direction && {direction:options.direction}),
            ...(old?.avoidGroups?.length && {avoidGroups:old.avoidGroups}),
            tokens:sample(catalog,{...options,sceneCycle:cycle,avoidGroups:old?.avoidGroups},old?.tokens||[],random,preferUnused),
            characters:ideaCast(records,options,old,random),
            castLocked:options.useOC!==false&&old?.useOC!==false&&!!old?.castLocked};
          fallback=candidate;
          const key=signature(candidate);
          if(!seen.has(key)){next=candidate;break;}
          if(options.onReuse && !used.has(key) && (!reusable || (old && key===signature(old)))) reusable=candidate;
        }
        if(!next&&reusable){
          next=reusable;
          if(!old || !hasLocks(old)) options.onReuse();
        }
        if(!next&&!options.allowPartialBatch&&old&&hasLocks(old))next=fallback;
        if(!next && options.allowPartialBatch) return batch;
        if(!next)throw Error('本批没有足够的不同组合，请放宽素材限定或减少每批张数。');
        const key=signature(next);
        if (options.castUsage) {
          for (const c of next.characters) {
            const key = norm(c.name);
            options.castUsage.set(key, (options.castUsage.get(key) || 0) + 1);
          }
          next.girlsOnly = !!options.girlsOnly;
        }
        cycle?.accept(next.tokens);
        const counts = options.categoryUsage;
        if (counts) for (const t of next.tokens) {
          if (!t.locked) counts.set(t.categoryId, (counts.get(t.categoryId) || 0) + 1);
        }
        used.add(key);seen.add(key);batch.push(carryRelated(next,old));
        if(usage)for(const t of next.tokens)if(!t.locked)usage.set(t.id,(usage.get(t.id)||0)+1);
      }catch(e){
        if(options.allowPartialBatch && batch.length) return batch;
        throw Error(`IDEA ${String(slot+1).padStart(2,'0')}：${e.message}`);
      }
    }
    return batch;
  }
  function pinMaterial(catalog, options, idea, materialId, categoryId, replaceId='') {
    options={...options,count:idea.count,useOC:idea.useOC ?? options.useOC};
    const m=index(catalog).byId.get(materialId), c=catalog.categories.find(c=>c.id===categoryId);
    if(!m)throw Error('该素材不在当前审核范围，请切换素材范围或先完成审核。');
    if(!c||!m.categoryIds.includes(c.id)||c.randomizable===false)throw Error('请选择允许参与抽取的所属分类。');
    if(!fitsPeople(m,idea.count))throw Error(`「${m.label}」与这张创意的 ${idea.count} 人设置不符。`);
    if(!allowedMaterial(options.categories?.[c.id],m,options.materialScope,options.useOC))throw Error('该素材不在本次限定的素材中，请先解除素材限定。');
    const existing=idea.tokens.find(t=>t.id===m.id);
    const tokens=idea.tokens.map(t=>({...t}));
    if(existing){tokens.find(t=>t.id===m.id).locked=true;return {...idea,tokens};}
    if(tokens.some(t=>norm(t.label)===norm(m.label)))throw Error('创意中已有同名素材，不能重复添加。');
    const token={id:m.id,label:m.label,...nameSnapshot(m),...(m.drawGroup && {drawGroup:m.drawGroup}),categoryId:c.id,categoryName:c.name,group:c.group,locked:true};
    if(!tokens.length)return {...idea,tokens:sample(catalog,options,[token])};
    if(replaceId){
      const at=tokens.findIndex(t=>t.id===replaceId), old=tokens[at];
      if(!old||old.locked)throw Error('只能替换未锁定素材，请重新选择位置。');
      if(old.group!==c.group||(options.mode==='category'&&old.categoryId!==c.id))throw Error('替换位置与素材的抽取名额不一致。');
      tokens[at]=token;
    }else tokens.push(token);
    if(options.mode!=='category'&&options.distinctCategories&&tokens.filter(t=>t.categoryId===c.id).length>1)
      throw Error('已开启“同分类最多 1 项”，请替换该分类的未锁定素材，或调整规则。');
    const checked=sample(catalog,options,tokens.map(t=>({...t,locked:true})),()=>0);
    if(checked.length!==tokens.length)throw Error('此操作未满足当前抽取数量或必选分类，请调整替换位置或先重抽该卡片。');
    return carryRelated({...idea,tokens:checked.map((t,i)=>({...t,locked:tokens[i].locked}))});
  }
  function applyPinnedMaterials(catalog, idea, incoming, rules={}, scope, options={}) {
    const tokens=idea.tokens.map(t=>({...t})), pending=[], skipped=[];
    let applied=0,already=0;
    const seen=new Set(), idx=index(catalog);
    // Reserve every incoming item already present before consuming any free slot.
    for(const source of incoming){
      if(seen.has(source.id))continue;seen.add(source.id);
      const m=idx.byId.get(source.id);
      const existing=tokens.find(t=>t.id===source.id||(m&&norm(t.label)===norm(m.label)));
      if(existing?.locked){already++;continue;}
      const c=catalog.categories.find(c=>c.id===source.categoryId);
      const reason=!m?'不在当前审核范围':!c||!m.categoryIds.includes(c.id)||c.randomizable===false?'分类不可用':!fitsPeople(m,idea.count)?`不符合 ${idea.count} 人设置`:'';
      if(reason){skipped.push({id:source.id,label:source.label||m?.label||source.id,reason});continue;}
      if(!allowedMaterial(rules[c.id],m,scope,idea.useOC)){skipped.push({id:m.id,label:m.label,reason:'不在限定的素材中'});continue;}
      if(existing){existing.locked=true;applied++;continue;}
      pending.push({id:m.id,label:m.label,...nameSnapshot(m),...(m.drawGroup && {drawGroup:m.drawGroup}),categoryId:c.id,categoryName:c.name,group:c.group,locked:true});
    }
    // Reuse the same category first. Cross-category pins may only take a compatible free slot.
    for(const token of pending){
      const same=t=>t.categoryId===token.categoryId;
      let at=tokens.findIndex(t=>!t.locked && same(t));
      if(at<0 && options.mode!=='category' && !(options.distinctCategories && tokens.some(same))){
        const category=catalog.categories.find(c=>c.id===token.categoryId);
        at=tokens.findIndex(t=>{
          const rule=rules[t.categoryId];
          return !t.locked && t.group===token.group && !rule?.required && !materialLimit(rule,scope) &&
            (t.requiredBy||[]).every(name=>name!==t.categoryName && familyMatches(category,name));
        });
      }
      if(at<0){skipped.push({id:token.id,label:token.label,reason:'没有符合抽取规则的未锁定位置'});continue;}
      tokens[at]=token;applied++;
    }
    if (applied) {
      const leaves=new Set(), families=new Set();
      for (const old of idea.tokens) for (const name of old.requiredBy || []) {
        if (name===old.categoryName) leaves.add(old.categoryId);
        else families.add(name);
      }
      markRequirements(tokens,catalog.categories,leaves,families);
    }
    return {idea:applied?carryRelated({...idea,tokens}):idea,applied,already,skipped};
  }
  function spreadPins(catalog, ideas, incoming, excludeId=null, rules={}, scope, options={}) {
    const reports=[];
    const next=ideas.map((idea,i)=>{
      if(idea.id===excludeId)return idea;
      const report=applyPinnedMaterials(catalog,idea,incoming,rules,scope,options);
      reports.push({index:i,...report});return report.idea;
    });
    return {ideas:next,reports};
  }
  function cast(records, count, selection = [], girlsOnly = false, random = Math.random, usage) {
    count = integer(count,1,6,'人数');
    const result = [], used = new Set();
    // Reserve all explicitly chosen characters before filling random slots.
    const fixed = selection.slice(0,count).map(id => id ? records.find(c => c.id === id) : null);
    selection.slice(0,count).forEach((id,i) => { if (id && !fixed[i]) throw Error(`角色 ${i+1} 的形态已不存在，请重新选择。`); });
    for (const c of fixed.filter(Boolean)) {
      if (used.has(norm(c.name))) throw Error('同一个 OC 的不同形态不能重复占用人数。');
      used.add(norm(c.name));
    }
    for (let i=0; i<count; i++) {
      let c = fixed[i];
      if (!c) {
        const pool = records.filter(x => !used.has(norm(x.name)) && (!girlsOnly || x.genderHint === 'girl'));
        if (!pool.length) throw Error('符合筛选条件的 OC 不足，请调整人数或女孩筛选。');
        // Draw identities first so characters with many forms have no extra probability.
        let names = [...new Set(pool.map(x => x.name))];
        if (usage) {
          const times = name => usage.get(norm(name)) || 0;
          const least = Math.min(...names.map(times));
          names = names.filter(name => times(name) === least);
        }
        const name = choose(names,random);
        c = choose(pool.filter(x => x.name === name),random); used.add(norm(c.name));
      }
      result.push({...c});
    }
    return result;
  }
  function characterBlock(c, i, count) {
    // Match only a standalone headcount tag, preserving the rest of the OC source.
    const prompt = count > 1 ? c.prompt.replace(/(^|[,，\n])[^\S\n]*solo[^\S\n]*([,，][^\S\n]*|(?=\n|$))/gi, (_,left,right)=>left && right ? left + right.slice(1) : '') : c.prompt;
    return {heading:`角色 ${i+1}：${c.displayName}`, prompt};
  }
  function assistantBrief(idea, preset, options) {
    if (idea.customBrief == null) {
      return exportText(idea, preset, idea.note || '', {...options, namesOnly:true});
    }
    // A saved edit can include an earlier template's generated blocks. Only
    // strip those exact blocks, never similarly named tags in the user's text.
    let text = idea.customBrief.replaceAll('\r\n', '\n');
    for (const [i, c] of (idea.characters || []).entries()) {
      const {heading, prompt} = characterBlock(c, i, idea.count);
      const block = `${heading}\n${prompt}`.replaceAll('\r\n', '\n').trimEnd();
      text = text.replaceAll(block, () => heading);
    }
    return text;
  }
  function exportText(idea, preset, note = '', options = {}) {
    const characters = idea.useOC === false ? [] : idea.characters || [];
    const useOC = characters.length > 0;
    const promptText = characters.map((c,i) => {
      const {heading, prompt} = characterBlock(c, i, idea.count);
      return options.namesOnly ? heading : `${heading}\n${prompt}`;
    }).join(options.namesOnly ? '\n' : '\n\n');
    const castNames = characters.map(c => c.displayName).join('、');
    const framing = ({1:'单人',2:'双人'})[idea.count] || `${idea.count} 人`;
    const values = {
      scene:(castNames ? castNames+'的' : '')+framing+'插画',
      themes:idea.tokens.filter(t => t.group==='theme').map(t=>materialText(t,options.materialLanguage,options.catalog)).join('、') || '自由发挥',
      visuals:idea.tokens.filter(t => t.group==='visual').map(t=>materialText(t,options.materialLanguage,options.catalog)).join('、') || '由 AI 选择',
      count:String(idea.count), characters:castNames,
      character_prompts:promptText, note:note.trim() || '无'
    };
    // Expand OC-only clauses before inserting free text, so notes and prompts stay literal.
    let template = preset.template.replace(/\{oc:([^{}]*)\}/g, useOC ? '$1' : '');
    if (!note.trim()) template = template.replace(/^\{note\}(?:\r?\n|$)/gm, '');
    if (!castNames) template = template.replace(/^[ \t]*使用角色[：:][ \t]*\{characters\}[ \t]*(?:\r?\n|$)/gm, '');
    let result = template.replace(/\{(themes|visuals|count|characters|character_prompts|note|scene)\}/g, (_,k) => values[k]);
    if (!preset.template.includes('{character_prompts}')) result += '\n\n'+promptText;
    if (idea.tokens.some(t=>t.categoryId==='cosplay')) result += useOC ? '\n\n服装参考仅借用服饰与道具，保留所选 OC 的固定外貌与身份。' : '\n\n服装参考仅借用服饰与道具，角色身份自由设定。';
    if (idea.tokens.some(t=>t.categoryId==='styles')) result += '\n\n风格参考请转化为具体视觉特征，不把未核实的专名直接当作画师标签。';
    if (idea.tokens.some(t=>t.categoryId==='culture')) result += `\n\n文化、作品或团体名称仅作主题联想，保持上述人数${useOC?'和 OC':''}，不必搬入原作人物。`;
    if (useOC&&idea.tokens.some(t=>['appearance','quantities','identity'].includes(t.categoryId))) result += '\n\n外貌、性别与身份素材仅作可选创意参考；与所选 OC 固定设定冲突时，以 OC 资料及上述人数为准。';
    if (idea.direction) result = result.trimEnd() + '\n\n'+idea.direction;
    const supplements=relatedSupplements(idea);
    if(supplements.length){
      const lines=supplements.map(r=>{
        const source=idea.tokens.find(t=>t.id===r.sourceId);
        const supplement=materialText({label:r.label,names:{zh:r.label,en:r.tag}},options.materialLanguage);
        if(!r.sourceId)return supplement;
        return source?materialText(source,options.materialLanguage,options.catalog)+' → '+supplement:'';
      }).filter(Boolean);
      if(lines.length)result+='\n\n素材联想（补充参考）\n'+lines.join('\n');
    }
    return result.trim();
  }
  // A family requirement and one of its required children share a slot.
  // The legacy visual family covers both 构图 and 表现.
  function drawPreview(catalog, options, previous = []) {
    const fixed = options.mode === 'category';
    const available = {}, problems = [], eligible = new Set();
    const categories = catalog.categories.filter(c => c.randomizable !== false);
    const config = c => options.categories?.[c.id];
    const enabled = categories.filter(c => config(c)?.enabled);
    const pools = new Map();
    for (const c of categories) {
      const rows = candidates(catalog,c,options);
      pools.set(c.id, rows);
      available[c.id] = {count:rows.length, examples:rows.slice(0,3).map(m => materialText(m)), active:false};
    }
    const activate = c => {
      if (!available[c.id].count) return;
      available[c.id].active = true;
      for (const m of pools.get(c.id)) eligible.add(m.id);
    };
    // A locked item keeps its place even when its category is no longer open
    // for new draws. Only declare a shortage if some card must fill that slot.
    const batch = previous.slice(0,options.batchCount);
    const everyCardHolds = match => batch.length === options.batchCount &&
      batch.every(card => card.tokens.some(t => t.locked && match(t)));
    const familyChoices = [];
    let total = 0;
    if (fixed) {
      for (const c of enabled) {
        const count = config(c).count ?? 1;
        if (!count) continue;
        total += count;
        activate(c);
        if (available[c.id].count < count && !everyCardHolds(t => t.categoryId === c.id))
          problems.push(`「${c.name}」每张要抽 ${count} 项，只有 ${available[c.id].count} 项可用。请减少数量或放宽范围。`);
      }
      if (total > 100) problems.push('每张最多抽 100 项，请减少分类数量。');
      else if (total > eligible.size && !problems.length && !everyCardHolds(t => !eligible.has(t.id))) problems.push(`不同分类有重合，只有 ${eligible.size} 项不同素材。请减少数量或放宽范围。`);
    } else {
      const required = enabled.filter(c => config(c).required);
      const families = Object.keys(options.families || {}).filter(name => options.families[name].required);
      for (const c of required) {
        if (!available[c.id].count && !everyCardHolds(t => t.categoryId === c.id))
          problems.push(`必抽的「${c.name}」没有候选，请调整人数、素材范围或取消必抽。`);
      }
      for (const name of families) {
        if (required.some(c => familyMatches(c,name))) continue;
        if (name === LEGACY_VISUAL_FAMILY && families.some(f => f === '构图' || f === '表现')) continue;
        const choices = enabled.filter(c => familyMatches(c,name) && available[c.id].count && options[c.group+'Count'] > 0);
        if (!choices.length) {
          if (everyCardHolds(t => familyMatches(categories.find(c => c.id === t.categoryId) || {},name))) continue;
          problems.push(`「${name}」设为必抽，请启用有候选的小类并为它留出名额。`);
          continue;
        }
        const weighted = choices.filter(c => categoryWeight(c,options) > 0);
        familyChoices.push({name, choices:weighted.length ? weighted : choices});
      }
      for (const group of ['theme','visual']) {
        const label = group === 'theme' ? '内容' : '画面';
        const target = options[group+'Count'] ?? 0;
        total += target;
        const slots = required.filter(c => c.group === group).length +
          familyChoices.filter(({choices}) => choices.every(c => c.group === group)).length;
        const active = enabled.filter(c => c.group === group && target > 0 && available[c.id].count &&
          (config(c).required || familyChoices.some(({choices}) => choices.includes(c)) ||
            (target > slots && categoryWeight(c,options) > 0)));
        active.forEach(activate);
        if (slots > target) {
          problems.push(`${label}必抽需要 ${slots} 个名额，每张只抽 ${target} 项。请增加${label}数量或减少必抽。`);
        } else if (everyCardHolds(t => t.group === group && !active.some(c => c.id === t.categoryId))) {
          continue;
        } else if (options.distinctCategories && target > active.length) {
          problems.push(`${label}要抽 ${target} 项，只有 ${active.length} 个分类可抽。请增加分类、减少数量或允许同类多抽。`);
        } else if (target > new Set(active.flatMap(c => pools.get(c.id).map(m => m.id))).size) {
          problems.push(`${label}素材不足 ${target} 项，请增加可抽分类、调整人数或减少数量。`);
        }
      }
    }
    const fixedCast = options.useOC === false || (options.selected || []).slice(0,options.count).filter(Boolean).length === options.count;
    if (!problems.length && total === 1 && fixedCast && !batch.some(hasLocks) && eligible.size < options.batchCount) {
      problems.push(`每张只抽一项，当前只有${eligible.size}种组合。请将每批张数降至${eligible.size}张以内，或放宽素材范围。`);
    }
    if (!total && !(fixed && everyCardHolds(() => true))) problems.push('每张至少要有一项素材，请增加内容或画面数量。');
    const idx = index(catalog);
    for (const [i,card] of previous.entries()) {
      if (!hasLocks(card)) continue;
      const warn = reason => problems.push(`第 ${i+1} 张${reason}`);
      if (i >= options.batchCount) {
        warn(`有锁定内容，请保留至少 ${i+1} 张或先解锁。`);
        continue;
      }
      if (options.useOC !== false && card.useOC !== false && card.castLocked && card.characters.length !== options.count)
        warn('锁定的角色与人数不符，请调整人数或解锁角色。');
      const held = [];
      for (const t of card.tokens.filter(t => t.locked)) {
        const c = categories.find(c => c.id === t.categoryId), m = idx.byId.get(t.id);
        if (!m || !c || !m.categoryIds.includes(c.id) || !fitsPeople(m,options.count) || !allowedMaterial(config(c),m,options.materialScope,options.useOC))
          warn(`的「${t.label}」不符合人数或素材范围，请解锁或调整条件。`);
        else held.push(c);
      }
      if (fixed) {
        for (const c of new Set(held)) {
          if (config(c)?.enabled && held.filter(h => h === c).length > (config(c).count ?? 1))
            warn(`锁定的「${c.name}」超过分类数量，请增加数量或解锁。`);
        }
      } else {
        for (const group of ['theme','visual']) {
          const locked = held.filter(c => c.group === group);
          const required = enabled.filter(c => c.group === group && config(c).required && !held.includes(c));
          const families = familyChoices.filter(({name,choices}) =>
            choices.every(c => c.group === group) && !held.some(c => familyMatches(c,name)));
          if (locked.length && locked.length + required.length + families.length > options[group+'Count'])
            warn(`锁定和必抽的${group === 'theme' ? '内容' : '画面'}超出名额，请增加数量或解锁。`);
        }
      }
    }
    return {eligible:eligible.size,available,problems};
  }
  function eligibleCount(catalog, options) {
    return drawPreview(catalog,options).eligible;
  }
  const ruleFields=['count','useOC','girlsOnly','selected','mode','themeCount','visualCount','batchCount','distinctCategories','categories','families','sceneMemeMode','materialScope','varyBatch','direction'];
  function ruleSettings(options) {
    return JSON.parse(JSON.stringify(Object.fromEntries(ruleFields.filter(k=>k in options).map(k=>[k,options[k]]))));
  }
  function applyRules(current, saved, categories) {
    // Older editor rules omitted untouched draw controls. Cast and batch defaults still follow the session.
    const next={...current,mode:'mixed',themeCount:2,visualCount:2,distinctCategories:false,
      sceneMemeMode:'rare',direction:'',...ruleSettings(saved)};
    const families=new Set(categories.map(c=>c.family||'其他'));
    next.categories=Object.fromEntries(categories.map(c=>{
      const value={enabled:false,weight:1,count:1,required:false,...saved.categories?.[c.id]};
      if(c.randomizable===false)value.enabled=false;
      if(!value.enabled)value.required=false;
      return [c.id,value];
    }));
    next.families=Object.fromEntries(Object.entries(saved.families||{}).filter(([name])=>families.has(name)||(name===LEGACY_VISUAL_FAMILY&&categories.some(c=>familyMatches(c,name)))));
    return next;
  }
  function ideaCast(records, options, previous=null, random=Math.random) {
    if(options.useOC===false)return [];
    const selected = previous?.useOC!==false && previous?.castLocked
      ? previous.characters.map(c => c.id) : options.selected;
    return cast(records,options.count,selected,options.girlsOnly,random,options.castUsage);
  }
  const signature = idea => JSON.stringify([idea.count,idea.useOC!==false,idea.tokens.map(t=>t.id).sort(), (idea.characters||[]).map(c=>c.id).sort()]);
  const api = {sample, sampleBatch, sceneCycle, pinMaterial, applyPinnedMaterials, spreadPins, cast, exportText, assistantBrief, signature, norm, integer, index, eligibleCount,ruleSettings,applyRules,ideaCast,materialNames,materialText,reviewSignature,reviewStatus,reviewedCatalog,familyMatches,legacyVisualFamily:LEGACY_VISUAL_FAMILY};
  Object.assign(api,{materialLimit,candidates,drawPreview,drawGroupNames,markRequirements,relationTags,relatedMaterials,cardRelatedMaterials,relatedSupplements,carryRelated,categoryWeight,materialUsage});
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else root.IdeaEngine = api;
})(typeof globalThis !== 'undefined' ? globalThis : this);
