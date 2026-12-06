"""Protect the old campaign and the gradual four/five-pair expansion."""
import hashlib
import json
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from multi_pair_campaign import make_stage

class MultiPairTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.levels=json.loads((ROOT/'data/levels.json').read_text())

    def test_first_180_stages_are_preserved(self):
        digest=hashlib.sha256(json.dumps(self.levels[:180],sort_keys=True).encode()).hexdigest()
        self.assertEqual(digest,'3e8cfcfd9082b3a2c67b8c16a66c3f830fa01778636a6e6349d1be00eb5c00d4')

    def test_extra_pairs_are_introduced_gradually_with_blocks(self):
        for level in self.levels[180:200]:
            with self.subTest(stage=level['id']):
                lanes=4 if level['id']<191 else 5
                self.assertEqual(len(level['deliveries']),lanes)
                self.assertEqual({d['lane'] for d in level['deliveries']},set(range(lanes)))
                self.assertGreaterEqual(sum(t['kind']=='obstacle' for t in level['fixed'].values()),2)
                self.assertTrue(level['exact_inventory'])

    def test_authoring_is_reproducible(self):
        for ident in (181,190,191,200):
            self.assertEqual(make_stage(ident),self.levels[ident-1])

if __name__=='__main__': unittest.main()
