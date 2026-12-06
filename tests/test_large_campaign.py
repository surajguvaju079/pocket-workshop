"""Protect existing saves/layouts and the larger-grid chapter progression."""
import hashlib
import json
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from large_campaign import make_stage

class LargerCampaignTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.levels=json.loads((ROOT/'data/levels.json').read_text())
        cls.districts=json.loads((ROOT/'data/districts.json').read_text())

    def test_first_200_stages_remain_unchanged(self):
        digest=hashlib.sha256(json.dumps(self.levels[:200],sort_keys=True).encode()).hexdigest()
        self.assertEqual(digest,'77355ffa0ca8d8f458189db920cf8e6686de5f884bad94be9bb711700deb4bf7')

    def test_grid_growth_and_chapter_structure(self):
        self.assertEqual(len(self.levels),300)
        self.assertEqual(len(self.districts),15)
        self.assertEqual([l['id'] for l in self.levels],list(range(1,301)))
        for level in self.levels[200:]:
            with self.subTest(stage=level['id']):
                self.assertEqual(level['size'],7 if level['id']<=240 else 8)
                self.assertEqual(level['district'],(level['id']-1)//20)
                self.assertEqual(len(level['deliveries']),5)
                self.assertGreaterEqual(sum(t['kind']=='obstacle' for t in level['fixed'].values()),3)
                for cell in (*level['fixed'],*level['solution']):
                    self.assertTrue(all(0<=int(v)<level['size'] for v in cell.split(',')))

    def test_each_new_chapter_is_reproducible(self):
        for ident in (201,220,221,240,241,260,261,280,281,300):
            self.assertEqual(make_stage(ident),self.levels[ident-1])

if __name__=='__main__': unittest.main()
