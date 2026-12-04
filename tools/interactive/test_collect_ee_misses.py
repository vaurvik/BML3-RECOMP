import hashlib
import importlib.util
import json
import struct
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

module_path = Path(__file__).with_name('collect-ee-misses.py')
spec = importlib.util.spec_from_file_location('collector', module_path)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)


class ManifestTests(unittest.TestCase):
    def test_qualified_sorted_deduplicated_and_rejected(self):
        data = bytearray(0x110)
        data[:7] = b'\x7fELF\x01\x01\x01'
        struct.pack_into('<H', data, 18, 8)
        struct.pack_into('<I', data, 28, 52)
        struct.pack_into('<HH', data, 42, 32, 1)
        struct.pack_into('<8I', data, 52, 1, 0x100, 0x1000, 0, 16, 16, 5, 4)
        data[0x100:0x108] = bytes.fromhex('0102030405060708')
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            elf = root / 'game.elf'
            elf.write_bytes(data)
            log = root / 'run.log'
            def hit(pc, success=True):
                return (f'[ee-live +1.0s f9] no translated code at {pc} (the program\'s own code, not reached by the build): translating it now, the game waits\n'
                        + ('[ee-live +2.0s f9] switched in after 1.0 s (translate 0.0, compile 0.5, link 0.1)\n' if success else '[ee-live +2.0s f9] failed\n'))
            log.write_text(hit('0x1004') + hit('0x1000') + hit('0x1004') + hit('0x1008') + hit('0x1002') + hit('0x100C', False))
            out = root / 'output'
            args = ['collect-ee-misses.py', '--elf', str(elf), '--out', str(out), str(log)]
            with patch.object(collector, 'EXPECTED', hashlib.sha256(data).hexdigest()), patch.object(sys, 'argv', args):
                collector.main()
                with self.assertRaises(FileExistsError):
                    collector.main()
            self.assertEqual((out / 'entries.txt').read_text(), '0x00001000\n0x00001004\n')
            manifest = json.loads((out / 'manifest.json').read_text())
            self.assertEqual(len(manifest['rejected']), 2)
            self.assertEqual(manifest['entries'][0]['first_word_le'], '01020304')
            self.assertEqual(len(manifest['entries'][1]['logs']), 1)

    def test_invalid_elf_rejected(self):
        with self.assertRaises(ValueError):
            collector.elf_ranges(b'not elf')


if __name__ == '__main__':
    unittest.main()
