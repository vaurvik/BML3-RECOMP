import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).with_name('verify_raw_iso.py')

class RawIsoTests(unittest.TestCase):
    def check(self, invalid=False, mismatch=False):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            payload = bytes(range(256)) * 8
            sector = bytearray(2352)
            sector[:12] = b'\0' + b'\xff' * 10 + b'\0'
            sector[15] = 2
            sector[24:2072] = payload
            if invalid: sector[18] = 0x20
            raw, iso = root/'a.bin', root/'a.iso'
            raw.write_bytes(sector)
            iso.write_bytes(bytes(2048) if mismatch else payload)
            run = subprocess.run([sys.executable, str(SCRIPT), str(raw), str(iso)], capture_output=True, text=True)
            self.assertEqual(run.returncode == 0, not (invalid or mismatch))
            self.assertEqual(raw.read_bytes(), sector)
            if not invalid and not mismatch: self.assertIn(hashlib.sha256(payload).hexdigest(), run.stdout)

    def test_match(self): self.check()
    def test_bad_sector(self): self.check(invalid=True)
    def test_bad_iso(self): self.check(mismatch=True)

if __name__ == '__main__': unittest.main()
