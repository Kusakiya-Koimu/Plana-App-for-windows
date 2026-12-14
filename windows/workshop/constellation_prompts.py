"""Keep launcher-owned style text out of model-written generation fields."""
import re


STYLE_IDS = ('launcher:style:positive', 'launcher:style:negative')
MARKER = re.compile(r'</?\s*(?:artist|style)\s*>|(?<!\w)artist\s*:(?!:)', re.I)
STYLE_BLOCK = re.compile(r'<(artist|style)\s*>([^<>]*)</\1\s*>', re.I)
ARTIST_TAG = r'artist[ \t]*:[ \t]*[\w.()\\-]+'
LITERAL = r'\bTEXT\s*:\s*"(?:\\.|[^"\\])*"'
FLAGS = re.I | re.S


def preset_pattern(content):
    # Compare complete comma-separated tags, allowing the model to reflow whitespace.
    tags = content.strip(' \r\t\n,').split(',')
    return r'\s*,\s*'.join(r'\s+'.join(map(re.escape, tag.split())) for tag in tags)


def clean_field(value, fragments):
    parts = [preset_pattern(s) for s in fragments]
    for fragment in fragments:
        for block in STYLE_BLOCK.finditer(fragment):
            parts.append(preset_pattern(block.group()))
            body = block[2].strip(' ,\r\t\n')
            if ',' in body:
                parts.append(preset_pattern(body))
    parts.extend((r'<artist\s*>[^<>]*</artist\s*>', r'<style\s*>\s*</style\s*>',
                  ARTIST_TAG, r'[+-]?(?:\d+(?:\.\d+)?|\.\d+)::\s*' + ARTIST_TAG + r'\s*::'))
    # Consume a trailing separator so removing a block between two tags keeps them separate.
    whole = r'(?<![^,\n])[^\S\n]*(?:' + '|'.join(p for p in parts if p) + r')(?=\s*(?:,|\n|$))[^\S\n]*,?'
    pattern = re.compile(f'(?P<literal>{LITERAL})|(?P<remove>{whole})|(?P<marker>{MARKER.pattern})', FLAGS)
    conflict = ''

    def replace(match):
        nonlocal conflict
        if match.group('remove') is not None:
            return ''
        if match.group('marker') is not None:
            conflict = match.group()
        return match.group()

    cleaned = pattern.sub(replace, value)
    if cleaned != value:
        cleaned = cleaned.strip(' ,\t\r\n')
    return cleaned, conflict


def prepare_scene_fields(request, fixed, context, rewrite, *, allow_empty_roles=False):
    saved = {row['id']: row['content'].strip() for row in fixed if row['id'] in STYLE_IDS}
    for row in fixed:
        content = row['content'].strip()
        if row['id'] not in STYLE_IDS and content and (
                MARKER.search(re.sub(LITERAL, '', content, flags=FLAGS)) or content in saved.values()):
            raise ValueError(f'固定词「{row.get("name") or row["id"]}」也提供了画风，请核对启用的固定词。')

    fields = [('画面', request), *((f'角色{i}', c) for i, c in enumerate(request['characters'], 1))]
    pending = {}
    for name, obj in fields:
        for field, style_id in zip(('prompt', 'negative_prompt'), STYLE_IDS):
            # A lone tag can describe a character or mean the opposite on the other side.
            fragments = [s for k, s in saved.items() if s and
                         (',' in s.strip(', ') or (obj is request and k == style_id))]
            label = name + ('正向' if field == 'prompt' else '负向')
            original = obj[field]
            cleaned, marker = clean_field(original, fragments)
            if marker or (field == 'prompt' and not cleaned.strip() and (obj is request or not allow_empty_roles)):
                pending[label] = (obj, field, fragments)
            else:
                obj[field] = cleaned
    if pending:
        updates = rewrite(context, {label: obj[field] for label, (obj, field, _) in pending.items()})
        for label, (obj, field, fragments) in pending.items():
            cleaned, marker = clean_field(updates[label], fragments)
            if marker:
                raise ValueError(f'{label}改写后仍包含「{marker}」，本次未提交。')
            if field == 'prompt' and not cleaned.strip():
                raise ValueError(f'{label}移除画风后缺少画面或角色描述，本次未提交。')
            obj[field] = cleaned
