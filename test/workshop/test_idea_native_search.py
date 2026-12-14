import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

WORKSHOP = Path(__file__).resolve().parents[2] / 'windows/workshop'
sys.path.insert(0, str(WORKSHOP))
from idea_native import NativeLibrary, signature


class LibrarySearchTest(unittest.TestCase):
    def test_family_filters_before_paging_and_combines_with_other_filters(self):
        categories = [
            dict(id='a', group='theme', family='场景'),
            dict(id='b', group='theme', family='场景'),
            dict(id='c', group='visual', family='场景'),
            dict(id='d', group='theme', family='人物'),
        ]
        materials = [
            dict(id='cross', label='不属于该组', categoryIds=['c']),
            dict(id='other', label='其他', categoryIds=['d']),
            dict(id='both', label='桥', aliases=['bridge'], categoryIds=['a', 'b']),
            *[dict(id=str(i), label=f'房间{i}', categoryIds=['b']) for i in range(40)],
        ]
        data = dict(revision=1, categories=categories, materials=materials, settings={
            'materialReviews': {'both': [signature(materials[2]), 'common']},
        })
        with tempfile.TemporaryDirectory() as temp:
            library = NativeLibrary(SimpleNamespace(root=Path(temp), read=lambda: data))
            params = dict(family='场景', group='theme')
            page = library.search(params)
            self.assertEqual(page['total'], 41)
            self.assertEqual(len(page['rows']), 40)
            self.assertEqual(page['rows'][0]['id'], 'both')
            self.assertEqual(library.search(dict(params, page='1'))['rows'][0]['id'], '39')
            self.assertEqual(library.search(dict(params, q='bridge', status='common'))['total'], 1)
            self.assertEqual(library.search(dict(params, q='bridge', status='pending'))['total'], 0)
            self.assertEqual(library.search(dict(params, group='visual'))['total'], 1)
            self.assertEqual(library.search(dict(params, family='不存在'))['total'], 0)
            self.assertEqual(library.search(dict(category='a'))['total'], 1)
            self.assertEqual(library.search({})['total'], 43)
