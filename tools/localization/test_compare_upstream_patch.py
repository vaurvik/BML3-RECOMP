import hashlib
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest
import zlib

SCRIPT = Path(__file__).with_name('compare_upstream_patch.py')
NAMES = ('CDDATA.DIG', 'SLPM_626.43', 'MSG.MGC', 'DFPOP1W9.24G')

class PatchComparisonTests(unittest.TestCase):
    def run_fixture(self, *, bad_original=False, duplicate=False):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            files = root / 'files'
            files.mkdir()
            old, new = b'A' * 2048, b'B' * 2048
            old_hash, new_hash = hashlib.sha1(old).hexdigest(), hashlib.sha1(new).hexdigest()
            items = []
            for name in NAMES:
                (files / name).write_bytes(old)
                sector = [0, '0' * 40 if bad_original else old_hash, new_hash, 0]
                items.append({'name': name, 'size': len(old), 'sectors': [sector, sector] if duplicate else [sector]})
            meta = json.dumps({'files': items}).encode()
            patch = root / 'patch.bl3p'
            patch.write_bytes(b'BL3PATCH' + struct.pack('<I', len(meta)) + meta + zlib.compress(new))
            output = root / 'out'
            result = subprocess.run([sys.executable, str(SCRIPT), str(patch), str(files), str(output)], capture_output=True, text=True)
            if not bad_original and not duplicate:
                self.assertEqual(result.returncode, 0, result.stderr)
                for name in NAMES:
                    self.assertEqual((files / name).read_bytes(), old)
                    self.assertEqual((output / name).read_bytes(), new)
            else:
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse((output / NAMES[0]).exists())
                self.assertEqual((files / NAMES[0]).read_bytes(), old)

    def test_verified_copy(self): self.run_fixture()
    def test_rejects_original_mismatch(self): self.run_fixture(bad_original=True)
    def test_rejects_duplicate_sector(self): self.run_fixture(duplicate=True)

if __name__ == '__main__': unittest.main()
