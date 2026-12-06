"""Verify that every shipped web sprite retains its original bytes and attribution."""
import hashlib
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / 'assets/kenney'

class AssetIntegrityTests(unittest.TestCase):
    def test_manifest_covers_shipped_art_and_original_hashes(self):
        entries = json.loads((ART/'manifest.json').read_text())
        self.assertEqual({e['file'] for e in entries}, {p.name for p in ART.glob('*.png')})
        self.assertEqual(len(entries), len({e['file'] for e in entries}))
        for entry in entries:
            with self.subTest(file=entry['file']):
                self.assertEqual(hashlib.sha256((ART/entry['file']).read_bytes()).hexdigest(), entry['sha256'])
                self.assertTrue(entry['source_url'].startswith('https://kenney.nl/assets/'))
                self.assertTrue(entry['source_file'].startswith('PNG/'))

    def test_original_licenses_and_export_inclusion(self):
        for license_file in ['LICENSE-buildings.txt', 'LICENSE-landscape.txt', 'LICENSE-ui.txt']:
            self.assertIn('CC0', (ART/license_file).read_text())
        export = (ROOT/'export_presets.cfg').read_text()
        self.assertIn('assets/kenney/*.txt', export)
        self.assertIn('assets/kenney/manifest.json', export)

if __name__ == '__main__':
    unittest.main()
