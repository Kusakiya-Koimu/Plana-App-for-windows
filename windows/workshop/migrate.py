"""First-run setup. Neither option requires launching another application."""
import json
import shutil
import tempfile
from pathlib import Path
from zipfile import ZipFile
from idea_native import NativeLibrary
from idea_store import IdeaStore, encoded


def migrate(target, source=None, *, builtin=False):
    if (target/'idea-library.json').is_file():
        return True
    if not builtin and source is None:
        return False
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as tmp:
        ready = Path(tmp)/'library'
        if builtin:
            with ZipFile(Path(__file__).with_name('materials.zip')) as materials:
                materials.extractall(ready)
        else:
            copy_library(source, ready, target)
            # Read the staged catalog before committing the first-run marker.
            # A broken import must not prevent retrying with the bundled library.
            try:
                NativeLibrary(IdeaStore(ready)).catalog()
                reviews = json.loads((ready/'idea-reviewed-data.json').read_bytes())
                if not isinstance(reviews.get('items'), dict):
                    raise ValueError('缺少素材审核记录')
            except (ValueError, TypeError, AttributeError, KeyError, OSError) as error:
                raise ValueError('素材库内容不完整，请检查原目录或使用内置素材库。') from error
        ready.rename(target)
    return True


def copy_library(source, ready, target):
    if not (source/'idea-library.json').is_file():
        raise ValueError('所选目录中没有找到 idea-library.json。')
    raw = (source/'idea-library.json').read_bytes()
    manifest = json.loads(raw)
    catalog = manifest['catalogFile']
    if Path(catalog).name != catalog:
        raise ValueError('素材库清单的目录文件名不正确。')
    work = ready/'.data-work'
    work.mkdir(parents=True)
    for name in (catalog,'idea-reviewed-data.json','idea-relations.json.gz'):
        shutil.copyfile(source/name,ready/name)
    (ready/'idea-library.json').write_bytes(raw)
    old = source/'.data-work'
    mapping = old/'oc-selection-ids.json'
    if mapping.is_file():
        shutil.copyfile(mapping, work/mapping.name)
    session = old/'constellation-session.json'
    if session.is_file():
        saved = json.loads(session.read_bytes())
        cards = saved['cards']
        for row in [*cards, saved.get('recalled'), *(card.get('previous') for card in cards)]:
            if row and row.get('imagePath'):
                image = Path(row['imagePath'])
                if image.is_file() and image.parent.resolve()==old.resolve():
                    shutil.copyfile(image,work/image.name)
                    row['imagePath'] = str(target/'.data-work'/image.name)
        (work/session.name).write_bytes(encoded(saved))
    if raw != (source/'idea-library.json').read_bytes():
        raise ValueError('原库刚刚有更新，请重试。')
