'use strict';

const fs = require('node:fs');
const {loadLibrary} = require('./idea-library.cjs');

const events = [];
const ranges = {};
async function run(input) {
  const {E, db, pool, related} = loadLibrary(process.argv[2]);
  // Only a star deal has a second pass that checks the OC's overall likeness.
  // This process owns its in-memory catalog. Keep identity and named roles restricted.
  for (const m of db.materials) {
    if (m.freeCastOnly && m.categoryIds.length === 1 && m.categoryIds[0] === 'appearance' &&
        m.uses?.includes('自由外形')) m.freeCastOnly = false;
  }
  const presets = new Map(db.rulePresets.map(p => [p.id, p]));
  if (!input.noCast && !input.cast.every(id => input.records.some(c => c.id === id))) {
    throw Error('选定的角色形态已变更。');
  }

  // Two rules may tell different stories with the same cast and materials.
  // Keep duplicate detection across scopes of the same rule.
  const signature = (rule, card) => [rule, E.signature(card)];
  const previous = (input.seen || []).map(s => JSON.parse(s));
  const categoryUsage = new Map();
  // Share rotation across this deal's scopes without recording OC history.
  const castUsage = new Map();
  // A form can score at most once per draw. Exhaust new identities before
  // reusing the other cards' cast, and reuse the original cast last.
  const refillSize = 32;
  const offset = 1 + (input.batches?.reduce((n, b) => n + b.size, 0) ?? refillSize);
  for (const name of input.otherCast || []) castUsage.set(E.norm(name), offset);
  for (const name of input.avoidCast || []) castUsage.set(E.norm(name), 2 * offset);

  function settings(rule, scope, size) {
    const preset = presets.get(rule);
    if (!preset) throw Error('抽取规则已经变更，请重新选择预设。');
    const cfg = E.applyRules(db.settings, preset.settings, db.categories);
    Object.assign(cfg, {rulePresetId: rule, materialScope: scope, batchCount: size, varyBatch: true, selected: [],
      allowPartialBatch: true, seenSignatures: previous.filter(([id]) => id === rule).map(([,s]) => s)});
    if (!categoryUsage.has(rule)) categoryUsage.set(rule, new Map());
    cfg.categoryUsage = categoryUsage.get(rule);
    if (input.exploring) cfg.count = input.exploring.count;
    if (input.noCast) cfg.useOC = false;
    else if (input.cast.length) {
      Object.assign(cfg, {useOC: true, selected: input.cast, count: input.cast.length, girlsOnly: false});
    }
    else if (input.randomCast) {
      Object.assign(cfg, {useOC: true, count: preset.settings.count ?? input.randomCount, girlsOnly: input.randomGirls});
    }
    if (cfg.useOC !== false && !input.cast.length) cfg.castUsage = castUsage;
    return cfg;
  }

  // Report the rule's real pool before temporary locks and per-round exclusions.
  function describeRange(rule, scope, cfg, catalog) {
    const key = `${rule}:${scope}`;
    if (ranges[key]) return;
    const {available} = E.drawPreview(catalog, cfg);
    const rows = [];
    const request = [input.note, cfg.direction].filter(Boolean).join(' ');
    if (cfg.mode !== 'category') {
      for (const [name, family] of Object.entries(cfg.families)) {
        if (!family.required) continue;
        const choices = catalog.categories.filter(c => available[c.id]?.active && E.familyMatches(c, name));
        if (choices.some(c => cfg.categories[c.id].required)) continue;
        rows.push({label:`大类${name}至少一项（${choices.map(c => c.name).join('、')}）`, priority:2});
      }
    }
    for (const c of catalog.categories) {
      if (!available[c.id]?.active) continue;
      const {count, examples} = available[c.id];
      const setting = cfg.categories[c.id];
      const required = cfg.mode === 'category' ? setting.count : Number(setting.required);
      const fixed = required && count === 1;
      const mention = request && !fixed && c.id !== 'restricted' &&
        E.candidates(catalog, c, cfg).map(m => E.materialText(m)).find(s => request.includes(s));
      let label = (required ? '必抽' : '') + c.name + count + '项';
      if (required > 1) label = `${c.name}${count}项中抽${required}项`;
      if (fixed && c.id !== 'restricted') label = `固定${c.name}「${examples[0]}」`;
      if (!fixed && count <= 3 && c.id !== 'restricted') label += `（${examples.join('、')}）`;
      else if (mention) label += `（含${mention}）`;
      rows.push({label, priority: (required ? 2 : 0) + (mention ? 1 : 0)});
    }
    rows.sort((a,b) => b.priority - a.priority);
    const summary = [];
    for (const {label, priority} of rows) {
      if (priority < 2 && (summary.length >= 6 || summary.join('、').length + label.length > 119)) break;
      summary.push(label);
    }
    ranges[key] = summary;
  }

  // Offer a few real combinations for a named theme. Mentioning a word
  // (especially in a negative request) never pins it or decides the winner.
  function offerThemes(catalog, cfg, batch) {
    if (!input.note || input.exploring || batch.length < 4) return;
    const hints = [];
    for (const c of catalog.categories) {
      const rule = cfg.categories[c.id];
      if (c.group !== 'theme' || !rule.enabled || !rule.required ||
          c.id === 'restricted' || c.id === 'scene_ideas') continue;
      for (const m of E.candidates(catalog, c, cfg)) {
        const name = c.id === 'events' && m.label.length > 2 ? m.label.replace(/节$/, '') : m.label;
        if (name.length >= 2 && input.note.includes(name)) hints.push({m, category:c.id});
      }
    }
    if (!hints.length) return;
    // Keep the original draw when the suggested pairing already exists.
    const taken = new Set([...cfg.seenSignatures, ...batch.map(E.signature)]);
    const limit = Math.min(3, Math.floor(batch.length / 4));
    for (let i = 0; i < limit; i++) {
      const {m, category} = hints[i % hints.length];
      const at = batch.length - 1 - i;
      const card = batch[at];
      const old = card.tokens.find(t => t.categoryId === category);
      if (!old || card.tokens.some(t => E.norm(t.label) === E.norm(m.label))) continue;
      const next = E.pinMaterial(catalog, cfg, card, m.id, category, old.id);
      const id = E.signature(next);
      if (taken.has(id)) continue;
      taken.add(id);
      next.tokens.find(t => t.id === m.id).locked = false;
      batch[at] = next;
    }
  }

  // Resolve legacy cards against the current, eligible catalog, never against model text.
  function explorationSlots(catalog, cfg) {
    if (!input.exploring) return [];
    const {materials, categories, keep, mode} = input.exploring;
    const locked = [];
    for (const m of materials) {
      const chosen = keep.includes(m.id);
      if (!chosen && mode !== 'reframe') continue;
      const c = catalog.categories.find(c => cfg.categories[c.id].enabled &&
        (!categories[m.id] || c.id === categories[m.id]) && E.candidates(catalog, c, cfg).some(t => t.id === m.id));
      if (!c) throw Error('原素材「' + m.label + '」不在当前预设范围内，请重新选择。');
      if (chosen || c.group === 'theme') locked.push({...m, categoryId:c.id, locked:true, pinned:true});
    }
    if (locked.length === materials.length && locked.length) cfg.batchCount = 1;
    return locked.length ? Array(cfg.batchCount).fill({tokens:locked}) : [];
  }

  function markExactSlots(card, cfg) {
    for (const token of card.tokens) {
      const rule = cfg.categories[token.categoryId];
      const limit = E.materialLimit(rule, cfg.materialScope);
      // Resolve a pin against the catalog first, then restore the scene the user kept.
      if (token.categoryId === 'scene_ideas') {
        const adopted = token.pinned && input.exploring.scenes?.[token.id];
        if (adopted) {
          token.sourceLabel = token.label;
          token.label = adopted;
        } else if (!token.pinned && !limit) {
          token.sceneSeed = true;
        }
      }
      if (cfg.mode === 'category' || limit?.length === 1) {
        token.requiredBy ||= [token.categoryName];
      }
    }
  }

  if (input.batches) {
    const cards = [], seen = new Set(input.seen);
    const cycles = new Map();
    let lastError;
    for (const {rule, scope, size} of input.batches) {
      const cfg = settings(rule, scope, size);
      // Common and reviewed batches in this run share the same scene rotation.
      if (cfg.categories.scene_ideas?.enabled || cfg.categories.restricted?.enabled) {
        if (!cycles.has(rule)) {
          const ids = cfg.seenSignatures.flatMap(s => JSON.parse(s)[2]);
          cycles.set(rule, E.sceneCycle(cfg, [], ids));
        }
        cfg.sceneCycle = cycles.get(rule);
      }
      const catalog = pool(cfg);
      const slots = explorationSlots(catalog, cfg);
      let batch;
      try {
        batch = E.sampleBatch(catalog, cfg, slots, input.records);
      } catch (error) {
        if (input.batches.length === 1) throw error;
        lastError = error;
        events.push({kind: 'unavailable', rule: presets.get(rule).name, message: error.message});
        continue;
      }
      if (input.exploring && batch.length > 1) {
        const original = new Set(input.exploring.materials.map(m => m.id));
        batch = batch.filter(c => c.tokens.length !== original.size || c.tokens.some(t => !original.has(t.id)));
      }
      offerThemes(catalog, cfg, batch);
      describeRange(rule, scope, cfg, catalog);
      const start = cards.length;
      for (const card of batch) {
        markExactSlots(card, cfg);
        const entry = signature(rule, card);
        const id = JSON.stringify(entry);
        if (seen.has(id)) continue;
        seen.add(id);
        previous.push(entry);
        cards.push({card, rule, scope, related: [], signature: id});
      }
      events.push({kind: 'draw', count: batch.length, unique: cards.length - start,
        rule: presets.get(rule).name, scope, locks: slots[0]?.tokens.map(t => t.label) || []});
    }
    if (!cards.length && !input.seen?.length) throw Error(lastError?.message || '没有可抽取的候选，请放宽抽取条件。');
    return {cards};
  }

  const {base, mode, locks, associate} = input;
  const cfg = settings(base.rule, base.scope, refillSize);
  const keepCast = mode !== 'fresh' && base.card.useOC;
  const held = {...base.card, castLocked: keepCast,
    tokens: base.card.tokens.map(t => ({...t, locked: locks.includes(t.id)}))};
  const variants = [base];
  const excluded = new Set(held.tokens.filter(t => !t.locked).map(t => t.id));
  const catalog = pool(cfg);
  describeRange(base.rule, base.scope, cfg, catalog);
  // Keep forced choices in the pool without turning them into user locks.
  const enabled = catalog.categories.filter(c => cfg.categories[c.id].enabled);
  function keepRequired(categories, count) {
    const ids = new Set();
    for (const c of categories) {
      for (const m of E.candidates(catalog, c, cfg)) {
        ids.add(m.id);
        if (ids.size > count) return;
      }
    }
    for (const id of ids) excluded.delete(id);
  }
  for (const c of enabled) {
    const rule = cfg.categories[c.id];
    const count = cfg.mode === 'category' ? rule.count : Number(rule.required);
    if (count) keepRequired([c], count);
  }
  if (cfg.mode !== 'category') {
    for (const [name, rule] of Object.entries(cfg.families)) {
      if (rule.required) keepRequired(enabled.filter(c => cfg[c.group+'Count'] && E.familyMatches(c, name)), 1);
    }
  }
  const seen = new Set(input.seen);
  let batch = [];
  if (excluded.size || (!keepCast && !input.cast.length && cfg.useOC)) {
    // Every open slot gets another material; fixed forms still follow settings().
    const remaining = {...catalog, materials: catalog.materials.filter(m => !excluded.has(m.id))};
    try {
      batch = E.sampleBatch(remaining, cfg, Array(cfg.batchCount).fill(held), input.records);
    } catch (error) {
      if (!/^IDEA \d+：/.test(error.message)) throw error;
      events.push({kind:'unavailable', rule:presets.get(base.rule).name, message:error.message});
    }
    for (const card of batch) {
      markExactSlots(card, cfg);
      const id = JSON.stringify(signature(base.rule, card));
      if (seen.has(id)) continue;
      seen.add(id);
      variants.push({card, signature:id, rule: base.rule, scope: base.scope, related: []});
    }
    events.push({kind:'draw', mode, count:batch.length, unique:variants.length-1,
      locks:held.tokens.filter(t => t.locked).map(t => t.label),
      cast:keepCast || input.cast.length ? base.card.characters.map(c => c.displayName) : []});
  }
  let suggestions = base.related;
  if (associate) {
    const found = (await related(base.card, cfg)).slice(0, 8);
    events.push({kind:'related', target:1, count:found.length});
    suggestions = [...new Map([...found, ...base.related].map(r => [r.id,r])).values()];
  }
  for (const v of variants) {
    const ids = new Set(v.card.tokens.map(t => t.id));
    v.related = suggestions.filter(r => ids.has(r.sourceId) && !ids.has(r.id));
  }
  return {variants};
}

run(JSON.parse(fs.readFileSync(0, 'utf8'))).then(result => {
  process.stdout.write(JSON.stringify({...result, events, ranges}));
}).catch(error => {
  process.stdout.write(JSON.stringify({events, ranges, error: error.message}));
});
