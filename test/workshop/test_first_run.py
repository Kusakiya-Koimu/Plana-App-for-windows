from collections import Counter
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'windows/workshop'))
from idea_store import DEFAULT_PRESETS
from migrate import migrate
from worker import LauncherModel, Workspace, engine


class FirstRunTest(unittest.TestCase):
    def test_damaged_source_can_be_retried_with_builtin_library(self):
        with tempfile.TemporaryDirectory() as folder:
            source = Path(folder)/'old'
            target = Path(folder)/'new'
            migrate(source, builtin=True)
            catalog = json.loads((source/'idea-library.json').read_bytes())['catalogFile']
            (source/catalog).write_bytes(b'[{')
            with self.assertRaisesRegex(ValueError, '使用内置素材库'):
                migrate(target, source)
            self.assertFalse(target.exists())
            self.assertEqual((source/catalog).read_bytes(), b'[{')
            self.assertTrue(migrate(target, builtin=True))
            self.assertEqual(Workspace(target, LauncherModel(self.fail)).library.catalog()['total'], 85916)

    def test_import_keeps_the_previous_version_image_when_switching_cards(self):
        with tempfile.TemporaryDirectory() as folder:
            source, target = Path(folder)/'old', Path(folder)/'new'
            migrate(source, builtin=True)
            work = source/'.data-work'
            work.mkdir(exist_ok=True)
            image = work/'earlier.png'
            image.write_bytes(b'earlier')
            (work/'unrelated.png').write_bytes(b'unrelated')
            previous = dict(id='a', characters=[], imagePath=str(image))
            current = dict(id='b', brief='修改后的委托', characters=[], previous=previous)
            session = work/'constellation-session.json'
            original = json.dumps(dict(phase='ready', cards=[current])).encode()
            session.write_bytes(original)

            migrate(target, source)
            stars = Workspace(target, LauncherModel(self.fail)).stars
            stars.start('switch', {'id': 'b'})
            self.assertEqual(stars.image('a'), target/'.data-work'/'earlier.png')
            self.assertEqual(stars.image('a').read_bytes(), b'earlier')
            self.assertFalse((target/'.data-work'/'unrelated.png').exists())
            self.assertEqual(session.read_bytes(), original)

    def test_bundled_library_works_without_an_oc_or_online_model(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)/'workshop'
            self.assertFalse(migrate(root))
            self.assertFalse(root.exists())
            self.assertTrue(migrate(root, builtin=True))
            w = Workspace(root, LauncherModel(self.fail))
            catalog = w.library.catalog()
            data = w.store.read()
            self.assertEqual({p.name for p in root.iterdir()}, {
                'idea-library.json', 'idea-reviewed-data.json', 'idea-relations.json.gz',
                json.loads((root/'idea-library.json').read_bytes())['catalogFile'],
            })
            self.assertEqual(catalog['total'], 85916)
            self.assertEqual(len(catalog['categories']), 48)
            self.assertEqual(len(catalog['rulePresets']), 43)
            self.assertEqual(catalog['presets'], DEFAULT_PRESETS)
            self.assertEqual(len(catalog['presets']), 6)
            self.assertNotIn('sceneHistory', data)
            self.assertFalse(data['settings']['note'])
            self.assertFalse(data['favorites'])
            self.assertFalse(data['settings']['selected'])
            self.assertFalse(data['settings']['useOC'])
            self.assertFalse(data['lastResults'])
            self.assertEqual(w.library.search({'status':'common'})['total'], 5209)
            self.assertEqual(w.library.search({'status':'reviewed'})['total'], 66145)
            self.assertEqual(w.library.search({'status':'archived'})['total'], 14562)
            state = w.manual('state', {})
            self.assertEqual(state['settings']['materialScope'], 'common')
            self.assertGreater(state['eligible'], 0)
            result = w.manual('deal', dict(revision=state['revision']))
            self.assertEqual(len(result['cards']), 6)
            for card in result['cards']:
                self.assertFalse(card['characters'])
                self.assertEqual(len(card['tokens']), 2)
            # Neither setup nor importing into another directory loses the saved batch.
            self.assertTrue(migrate(root, builtin=True))
            other = Path(folder)/'copy'
            self.assertTrue(migrate(other, root))
            copy = Workspace(other, LauncherModel(self.fail))
            self.assertEqual(copy.manual('state', {})['cards'], result['cards'])

    def test_bundled_ideas_and_restricted_combinations_have_their_own_ranges(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)/'workshop'
            migrate(root, builtin=True)
            data = Workspace(root, LauncherModel(self.fail)).store.read()
            rules = {r['id']:r['settings'] for r in data['rulePresets']}
            scene = rules['inspiration-scenes']
            self.assertEqual((scene['themeCount'],scene['visualCount']), (1,1))
            self.assertEqual({key for key,v in scene['categories'].items() if v['enabled']},
                             {'scene_ideas','composition','perspective','viewpoint','technique',
                              'lighting','light_effects','palette'})
            materials = data['materials']
            self.assertEqual(sum('scene_ideas' in m['categoryIds'] for m in materials), 369)
            self.assertEqual(sum('outfit_ideas' in m['categoryIds'] for m in materials), 76)
            restricted = [r for r in rules.values() if r['categories'].get('restricted', {}).get('enabled')]
            self.assertEqual(len(restricted), 10)
            self.assertFalse(any(r.get('direction') for r in restricted))
            combinations = {m['id']:m for m in materials
                            if any(s.startswith('atlas18-') for s in m.get('sourceIds', []))}
            self.assertEqual(len(combinations), 236)
            counts = Counter()
            for rule in restricted:
                purpose = rule['categories']['restricted']['purpose']
                for mid, entry in combinations.items():
                    if purpose in entry['uses']:
                        counts[mid] += 1
                        self.assertTrue(entry['exactPeople'])
                        self.assertEqual(entry['minPeople'], rule['count'])
            self.assertEqual(counts, dict.fromkeys(combinations, 1))

    def test_outfit_references_are_separate_from_ready_to_wear_and_oc_safe(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)/'workshop'
            migrate(root, builtin=True)
            data = Workspace(root, LauncherModel(self.fail)).store.read()
            rules = {r['id']: r['settings']['categories'] for r in data['rulePresets']}
            self.assertEqual([k for k, v in rules.items() if v.get('cosplay', {}).get('enabled')],
                             ['plana-outfit-reference'])
            self.assertTrue(rules['plana-outfit-set']['outfit_ideas']['required'])
            refs = [m for m in data['materials'] if 'cosplay' in m['categoryIds']]
            looks = [m for m in refs if not m.get('freeCastOnly')]
            self.assertEqual(len(looks), 123)
            self.assertTrue(all('仅穿搭细节' in m['uses'] and not m['aliases'] for m in looks))
            self.assertTrue(all('服装参考：' not in m['label'] for m in looks))

    def test_each_bundled_rule_can_draw_in_its_supported_scopes(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)/'workshop'
            migrate(root, builtin=True)
            rules = json.loads((root/'idea-library.json').read_bytes())['rulePresets']
            batches = {'common': [], 'reviewed': []}
            for rule in rules:
                settings = rule['settings']
                self.assertFalse(settings.get('selected'))
                if settings['categories'].get('restricted', {}).get('enabled'):
                    self.assertEqual(settings['materialScope'], 'reviewed')
                else:
                    batches['common'].append(dict(rule=rule['id'], scope='common', size=6))
                batches['reviewed'].append(dict(rule=rule['id'], scope='reviewed', size=6))
            self.assertEqual((len(batches['common']), len(batches['reviewed'])), (33,43))
            # A single run deduplicates identical cards across both scopes.
            for scope, group in batches.items():
                with self.subTest(scope=scope):
                    result = engine(root, dict(cast=[], noCast=True, records=[], batches=group, seen=[]))
                    self.assertEqual(Counter(c['rule'] for c in result['cards']),
                                     {b['rule']: b['size'] for b in group})
