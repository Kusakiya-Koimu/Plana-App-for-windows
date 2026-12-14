"""Process-owned Idea library. UTF-8 JSON lines on the launcher's private pipes."""
import argparse
import base64
import json
import shutil
import sys
import threading
from pathlib import Path

from functools import partial
from constellation import Studio, engine
from constellation_clients import LauncherModel
from idea_native import NativeLibrary
from idea_store import IdeaStore, encoded, atomic
from migrate import migrate


class Workspace:
    def __init__(self, root, model):
        self.store = IdeaStore(root)
        self.library = NativeLibrary(self.store)
        self.stars = Studio(root, model.ask, partial(model.ask,stage="writer"),model.native)

    def manual(self, action, body, oc_entries=None):
        data = self.store.read()
        oc = None
        if data['settings'].get('useOC', True) and (
                action in ('deal', 'reroll') or (action == 'pin' and body.get('target') == 'new')):
            oc = self.store.ocs(oc_entries)
        result = engine(self.store.root, {'action': action, 'body': body, 'oc': oc}, 'manual_engine.cjs')
        if 'data' in result:
            return result['data']
        view = result['view']
        if 'workspace' in result:
            saved = self.store.mutate('workspace', {**result['workspace'], 'revision': body['revision'], 'revisionOnly': True})
            view['revision'] = saved['revision']
        return view

    def dispatch(self, request):
        path = request['path']
        body = request.get('body')
        if path.startswith('manual/'):
            return self.manual(path.split('/', 1)[1], body or {}, request.get('ocEntries'))
        if body is not None:
            section, action = path.split('/', 1)
            if section == 'ideas':
                return self.store.mutate(action, body)
            if section == 'constellation':
                return self.stars.start(action, body, request.get('ocEntries'),request.get('styles',[]))
        elif path in ('ideas/catalog', 'ideas/builtin'):
            return self.library.catalog()
        elif path == 'ideas/search':
            return self.library.search(request.get('query', {}))
        elif path == 'ideas/export':
            return self.store.read()
        elif path == 'ideas/ocs':
            return self.store.ocs(request.get('ocEntries'))
        elif path == 'constellation/state':
            return self.stars.public()
        elif path.startswith('constellation/image/'):
            image = self.stars.image(path.rsplit('/', 1)[1])
            if not image or not image.is_file():
                raise ValueError('找不到这张成图。')
            return base64.b64encode(image.read_bytes()).decode('ascii')
        raise ValueError('未知 Idea 操作。')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--data-dir',type=Path,required=True)
    parser.add_argument('--list-ocs',action='store_true')
    args=parser.parse_args()
    if args.list_ocs:
        catalogs=[json.loads(p.read_bytes()) for p in (args.data_dir.parent/'external_oc').glob('*/source.json')]
        managed=next((d for d in catalogs if d.get('managed') is True),None)
        if not managed: raise ValueError('Plana 没有可读取的本地 OC 库。')
        entries=[{'id':f['id'],'name':f['name'],'content':f['prompt'],
                  'tags':['OC',c['name'],*c.get('aliases',[]),'归属：'+c.get('owner','')]}
                 for c in managed['catalog']['characters'] for f in c['forms']]
        sys.stdout.buffer.write(encoded(IdeaStore(args.data_dir).ocs(entries)))
        return
    output_lock = threading.Lock()
    def send(frame):
        with output_lock:
            sys.stdout.buffer.write(encoded(frame) + b'\n')
            sys.stdout.buffer.flush()

    model = LauncherModel(send)
    workspace = None
    for line in sys.stdin.buffer:
        request = json.loads(line)
        if 'modelResponse' in request:
            model.receive(request)
            continue
        try:
            if workspace is None:
                if not shutil.which('node'):
                    raise ValueError('灵感工坊需要 Node.js 18 或更高版本。请安装后重新启动 Plana。')
                source = request.get('importFrom')
                if not migrate(args.data_dir, Path(source) if source else None,
                               builtin=request['path'] == 'ideas/builtin'):
                    send({'id': request['id'], 'value': None})
                    continue
                runtime=args.data_dir/'runtime.json'
                location=encoded({'tools':str(Path(__file__).resolve().parent)})
                if not runtime.exists() or runtime.read_bytes()!=location: atomic(runtime,location)
                workspace=Workspace(args.data_dir,model)
            result = {'value': workspace.dispatch(request)}
        except Exception as err:
            result = {'error': str(err) or type(err).__name__}
        send({'id': request['id'], **result})


if __name__ == '__main__':
    main()
