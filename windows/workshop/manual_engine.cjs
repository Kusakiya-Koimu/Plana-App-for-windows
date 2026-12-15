'use strict';
const fs = require('node:fs');
const {randomUUID} = require('node:crypto');
const {isDeepStrictEqual} = require('node:util');
const {loadLibrary} = require('./idea-library.cjs');

async function manual(root, action, input, oc) {
  const {E, db, pool, related} = loadLibrary(root);
  const categories = Object.fromEntries(db.categories.map(c => [c.id, {
    enabled:c.defaultEnabled !== false && !['clothing','events','format'].includes(c.id),
    weight:1, count:1, required:false, ...db.settings.categories?.[c.id],
    ...(c.randomizable === false && {enabled:false,required:false})
  }]));
  let cfg = {count:1, useOC:true, selected:[], girlsOnly:true, materialScope:'common',
    mode:'mixed', distinctCategories:true, varyBatch:false, themeCount:4, visualCount:1, batchCount:6,
    materialLanguage:'zh', sceneMemeMode:'rare', families:{}, note:'', ...db.settings, categories};
  const directionFor = id => db.rulePresets?.find(p=>p.id === id)?.settings.direction ?? '';
  cfg.direction = directionFor(cfg.rulePresetId);
  if (!db.presets.some(p => p.id === cfg.presetId)) cfg.presetId = db.presets[0]?.id;
  let cards = db.lastResults || [];
  const stamp = ({customBrief, ...idea}) => ({...idea, id:'idea-'+randomUUID(), createdAt:new Date().toISOString()});
  const preview = () => {
    const limits = {};
    let names;
    for (const c of db.categories) {
      const ids = E.materialLimit(cfg.categories[c.id], cfg.materialScope);
      if (!ids) continue;
      names ??= new Map(db.materials.map(m => [m.id,m]));
      limits[c.id] = ids.map(id => names.has(id) ? E.materialText(names.get(id)) : '已删除');
    }
    return {limits,...E.drawPreview(pool(cfg),cfg,cards)};
  };
  const view = () => {
    const {materialReviews, ...settings} = cfg;
    return {settings, cards, revision:db.revision,...preview()};
  };
  if (action === 'state' || action === 'recall') return {view:view()};
  if (input.revision !== db.revision) throw Error('Idea 库已更新，请重新读取后再操作。');
  const materialFilter = idx => {
    const q = E.norm(input.q || ''), extra = new Set((input.alsoMatch || '').split('\n'));
    return m => !q || idx.search.get(m.id).includes(q) || extra.has(m.label);
  };
  if (['check','candidates','settings'].includes(action)) {
    const draft = {...cfg,...input.settings,materialReviews:db.settings.materialReviews||{}};
    // A draft can also come from a built-in recipe with sparse category fields.
    const next = E.applyRules(draft,draft,db.categories);
    // Choosing an OC or a different batch size doesn't change the drawing idea.
    const recipe = ['mode','themeCount','visualCount','distinctCategories','categories','families','sceneMemeMode'];
    if (action === 'settings' && cfg.rulePresetId === next.rulePresetId &&
        recipe.some(k=>!isDeepStrictEqual(cfg[k],next[k]))) next.rulePresetId = '';
    next.direction = directionFor(next.rulePresetId);
    cfg = next;
    if (action === 'check') return {data:preview()};
    if (action === 'candidates') {
      const c = db.categories.find(c => c.id === input.category);
      if (!c) throw Error('找不到该分类，请刷新后重试。');
      const catalog = pool(cfg);
      const offset = Math.max(0,input.offset||0);
      const rows = E.candidates(catalog,c,cfg).filter(materialFilter(E.index(catalog)));
      return {data:{total:rows.length, rows:rows.slice(offset,offset+40).map(m => ({
        id:m.id, label:E.materialText(m), tag:E.materialNames(m).en, categoryIds:m.categoryIds,
      }))}};
    }
  }
  const index = cards.findIndex(c => c.id === input.id);
  const card = cards[index];
  const snapshot = () => {
    if (!card) throw Error('这张卡已更新，请重新读取。');
    return card;
  };
  let message = '';
  const preset = db.presets.find(p=>p.id === cfg.presetId);
  const textOptions = {materialLanguage:cfg.materialLanguage,catalog:db};
  const fromTemplate = idea => E.exportText(idea, preset, idea.note||'', textOptions);
  const output = idea => input.assistant === true
    ? E.assistantBrief(idea, preset, textOptions)
    : idea.customBrief ?? fromTemplate(idea);
  const roster = oc?.records || [];
  const drawInfo = () => ({note:cfg.note,direction:cfg.direction,ocFingerprint:cfg.useOC ? oc.fingerprint : ''});
  const cycle = ['deal','reroll'].includes(action)
    ? E.sceneCycle({...cfg, sceneHistory:db.sceneHistory}, cards) : undefined;
  switch (action) {
    case 'settings': break;
    case 'rule': {
      const p = db.rulePresets.find(p => p.id === input.rule);
      if (!p) throw Error('找不到抽取规则。');
      cfg = {...E.applyRules(cfg,p.settings,db.categories),rulePresetId:p.id};
      if (cfg.categories.restricted?.enabled) cfg.materialScope = 'reviewed';
      break;
    }
    case 'deal':
      cards = E.sampleBatch(pool(cfg),{...cfg, sceneCycle:cycle, onReuse: () => {
        message='新组合不足，已从上批复用可用组合。可放宽素材范围获得更多变化。';
      }},cards,roster).map(c=>stamp({...c,...drawInfo()}));
      break;
    case 'reroll': {
      snapshot();
      const castLocked = cfg.useOC && card.useOC !== false && !!card.castLocked;
      if (castLocked && card.characters.length !== cfg.count)
        throw Error('锁定角色数量与当前人数不同，请解锁角色或调整人数。');
      const avoidGroups = [...new Set([...(card.avoidGroups||[]),...(input.avoid ? [input.avoid] : [])])];
      const usage = cfg.varyBatch ? E.materialUsage(cards.filter(c=>c!==card).flatMap(c=>c.tokens)) : null;
      cards[index] = stamp(E.carryRelated({...card,...drawInfo(), note:card.note, count:cfg.count, avoidGroups,
        tokens:E.sample(pool(cfg),{...cfg,sceneCycle:cycle,avoidGroups},card.tokens,Math.random,usage),useOC:cfg.useOC,
        characters:E.ideaCast(roster, cfg, card),castLocked},card));
      cycle?.accept(cards[index].tokens);
      break;
    }
    case 'restore-group':
      snapshot().avoidGroups = card.avoidGroups.filter(g=>g!==input.group);
      break;
    case 'lock': {
      const token = snapshot().tokens.find(t=>t.id===input.token);
      token.locked = !token.locked;
      break;
    }
    case 'cast-lock':
      snapshot().castLocked = !card.castLocked;
      break;
    case 'unlock':
      for (const c of cards) {
        c.castLocked = false;
        for (const t of c.tokens) t.locked = false;
        for (const s of c.supplements||[]) s.locked = false;
      }
      break;
    case 'related': {
      const found = await related(snapshot(),cfg);
      const previous = E.relatedSupplements(card);
      return {data:[...found,...previous.filter(t=>!found.some(f=>f.id===t.id))].map(
        ({id,label,tag,categoryName})=>({id,label,tag,categoryName:categoryName||''}))};
    }
    case 'supplements':
      cards[index] = stamp({...snapshot(), related:[], supplements:input.items.map(t=>({...t,locked:true}))});
      break;
    case 'find': {
      const catalog = pool(cfg), idx = E.index(catalog), matchesQuery = materialFilter(idx);
      const options = card ? {...cfg,count:card.count,useOC:card.useOC,avoidGroups:card.avoidGroups} : cfg;
      const active = input.activeOnly && E.drawPreview(catalog,options).available;
      const matches = new Map();
      for (const c of db.categories) {
        if (c.randomizable === false || (input.category && input.category !== c.id)) continue;
        if (input.family && (c.family !== input.family || c.group !== input.group)) continue;
        if (active && !active[c.id]?.active) continue;
        if (!input.category && !cfg.categories[c.id].enabled &&
            ['restricted','cosplay','culture','fictional'].includes(c.id)) continue;
        for (const m of E.candidates(catalog,c,options)) {
          if (!matchesQuery(m)) continue;
          if (!matches.has(m.id)) matches.set(m.id,[]);
          matches.get(m.id).push(c.id);
        }
      }
      const ids = [...matches.keys()];
      let offset = input.offset || 0, picked;
      if (input.random && ids.length) {
        const held = new Set(card?.tokens.map(t=>t.id));
        const fresh = ids.filter(id=>!held.has(id) && id !== input.skip);
        const choices = fresh.length ? fresh : ids.filter(id=>id !== input.skip);
        picked = choices[Math.floor(Math.random() * choices.length)] ?? ids[0];
        offset = Math.floor(ids.indexOf(picked) / 40) * 40;
      }
      return {data:{total:ids.length,offset,picked,...(active && {available:active}),
        rows:ids.slice(offset,offset+40).map(id=>{
          const material = idx.byId.get(id), label = E.materialText(material);
          const aliases = [...new Set([material.label,...(material.aliases||[])])]
            .filter(name=>name && name!==label).slice(0,3);
          return {id,label,categoryIds:matches.get(id),...(aliases.length && {aliases})};
        })}};
    }
    case 'pin':
    case 'spread': {
      const cat = pool(cfg);
      if (action==='spread' || input.target==='all') {
        const incoming = action==='spread' ? snapshot().tokens.filter(t=>t.locked) : [input.material];
        if (!incoming.length) throw Error('请先锁定素材。');
        const changed = E.spreadPins(cat,cards,incoming,action==='spread'?card.id:null,cfg.categories,cfg.materialScope,cfg);
        const skipped = changed.reports.flatMap(r=>r.skipped.map(t=>'第 '+(r.index+1)+' 张 · '+t.label+'：'+t.reason));
        message='已更新 '+changed.reports.filter(r=>r.applied).length+' 张'+(skipped.length?'；'+skipped.join('；'):'');
        cards = changed.ideas.map((c,i)=>c===cards[i]?c:stamp(c));
      } else {
        const fresh = input.target==='new';
        if (fresh && cards.length>=50) throw Error('每批最多 50 张。');
        const base = fresh ? {count:cfg.count,useOC:cfg.useOC,tokens:[],characters:E.ideaCast(roster,cfg),...drawInfo()} : snapshot();
        const next=stamp(E.pinMaterial(cat,cfg,base,input.material.id,input.material.categoryId,input.replace||''));
        if (fresh) {cards.push(next);cfg.batchCount=Math.max(cfg.batchCount,cards.length);}
        else cards[index]=next;
      }
      break;
    }
    case 'template-text': return {data:fromTemplate(snapshot())};
    case 'preview':
      return {data:input.id ? output(snapshot()) : cards.map((c,i)=>'【Idea '+(i+1)+'】\n'+output(c)).join('\n\n')};
    default: throw Error('未知手动抽取操作。');
  }
  // Pins normally survive a rule change. Keep opt-in subjects within the chosen scope.
  for (const id of ['restricted','cosplay']) {
    if (categories[id]?.enabled && !cfg.categories[id]?.enabled &&
        cards.some(c => c.tokens.some(t => t.categoryId === id && t.locked))) {
      const name = db.categories.find(c => c.id === id).name;
      throw Error('请先解锁「' + name + '」的素材，再切换规则或关闭该分类。');
    }
  }
  const workspace = {settings:cfg,results:cards};
  if (cycle?.seen.size) workspace.sceneCycle = {key:cycle.key, ids:[...cycle.seen]};
  return {workspace,view:{...view(),message}};
}
if (require.main === module) {
  const {action,body,oc}=JSON.parse(fs.readFileSync(0,'utf8'));
  manual(process.argv[2],action,body,oc).then(result=>process.stdout.write(JSON.stringify(result)))
    .catch(err=>{process.stderr.write(err.message);process.exitCode=1;});
}
