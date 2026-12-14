'use strict';

// Read-only adapter for the same sampling and association engine as the Idea UI.
const fs = require('node:fs');
const path = require('node:path');
const {gunzipSync} = require('node:zlib');

function loadLibrary(root) {
  const read = name => fs.readFileSync(path.join(root, name), 'utf8');
  const E = require('./idea-engine.js');
  const db = JSON.parse(read('idea-library.json'));
  db.materials = JSON.parse(read(db.catalogFile));
  const review = JSON.parse(read('idea-reviewed-data.json'));
  const pool = options => E.reviewedCatalog(
    db, review, options.materialScope || 'common', options.materialReviews || {},
  );
  let relations;
  function lookup(material) {
    if (!relations) {
      relations = JSON.parse(gunzipSync(fs.readFileSync(path.join(root,'idea-relations.json.gz'))));
      relations.byName = new Map(relations.tags.map((name, i) => [name, i]));
    }
    const data = relations;
    const audited = Object.hasOwn(data.bindings, material.id);
    return E.relationTags(material, data.bindings).flatMap(name => {
      const [source, categories] = audited
        ? [name, data.domains[material.id]] : data.queryTags[name] || [name, null];
      const id = data.byName.get(source);
      if (id === undefined || !data.rows[id].length) return [];
      const row = data.rows[id], matches = [];
      for (let i = 0; i < row.length; i += 3) {
        matches.push({tag: data.tags[row[i]], count: row[i + 1], kind: row[i + 2]});
      }
      return [{source, matches, categories, bindings: data.bindings}];
    });
  }
  return {
    E, db, pool,
    related: (idea, options) => E.cardRelatedMaterials(pool(options), options, idea, lookup, db),
  };
}

module.exports = {loadLibrary};
