"""Small paged views of the same library used by the sampler."""
import json
from idea_store import encoded, normalized


def signature(m):
    fields = [m['label'], sorted(m['categoryIds']), m.get('minPeople', 1), sorted(m.get('aliases', []))]
    if m.get('exactPeople'):
        fields.append(True)
    return encoded(fields).decode()


class NativeLibrary:
    def __init__(self, store):
        self.store = store
        self.key = None
        self.rows = ()

    def catalog(self):
        data = self.store.read()
        result = {k: data[k] for k in ('revision', 'categories', 'rulePresets', 'presets')}
        limited = {mid for r in data['rulePresets']
                   for c in r['settings'].get('categories', {}).values() if c['enabled']
                   for mid in c.get('materialIds', [])}
        result['ruleMaterials'] = {m['id']: m['label'] for m in data['materials'] if m['id'] in limited}
        result['total'] = len(data['materials'])
        return result

    def search(self, params):
        data = self.store.read()
        path = self.store.root/'idea-reviewed-data.json'
        key = (data['revision'], path.stat().st_mtime_ns if path.exists() else None)
        if key != self.key:
            reviews = json.loads(path.read_text('utf8'))['items'] if path.exists() else {}
            reviews.update(data.get('settings', {}).get('materialReviews', {}))
            rows = []
            for m in data['materials']:
                review = reviews.get(m['id'])
                status = review[1] if review and review[0] == signature(m) else 'pending'
                rows.append((m, normalized(' '.join([m['label'], *m.get('aliases', [])])), status))
            self.rows, self.key = rows, key
        query = normalized(params.get('q', ''))
        also_match = set(params.get('alsoMatch', '').splitlines())
        category = params.get('category')
        family = params.get('family')
        family_ids = None
        if family:
            family_ids = {c['id'] for c in data['categories']
                          if c.get('family') == family and c['group'] == params.get('group')}
        status = params.get('status')
        matches = [(m, s) for m, terms, s in self.rows if (not query or query in terms or m['label'] in also_match)
                   and (not category or category in m['categoryIds'])
                   and (family_ids is None or not family_ids.isdisjoint(m['categoryIds']))
                   and (not status or status == s)]
        start = max(0, int(params.get('page', '0'))) * 40
        return {'total':len(matches), 'revision':data['revision'],
                'rows':[dict(m, status=s) for m,s in matches[start:start+40]]}
