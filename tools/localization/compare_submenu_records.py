#!/usr/bin/env python3
"""Compare the known submenu text and candidate font using separately supplied tools."""
import argparse
import hashlib
import struct
import sys
from pathlib import Path

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--original', type=Path, required=True)
p.add_argument('--patched', type=Path, required=True)
p.add_argument('--tools', type=Path, required=True, help='Directory containing dig_extract.py and textscan.py')
a = p.parse_args()
sys.path.insert(0, str(a.tools.resolve()))
import dig_extract  # third-party research tools are not included in this repository
import textscan

def inspect(path):
    data = path.read_bytes()
    entries = dig_extract.read_header(data)
    def subfile(index, kind):
        record = entries[index]
        decoded = dig_extract.load_entry(data, record)
        matches = []
        for i in range(record[2]):
            typ, size, offset, _ = struct.unpack_from('<4I', decoded, i * 16)
            if offset + size > len(decoded):
                raise ValueError('Invalid subfile bounds')
            if typ == kind:
                matches.append(decoded[offset:offset + size])
        if len(matches) != 1:
            raise ValueError('Expected exactly one matching subfile')
        return matches[0]
    table = subfile(296, 2)
    font_data = subfile(405, 3)
    rows, font = textscan.parse_strings(table), textscan.parse_glyphs(font_data)
    if not rows or not font:
        raise ValueError('Could not parse text or candidate font')
    print('archive', path, 'sha256', hashlib.sha256(data).hexdigest())
    print('table size', len(table), 'sha256', hashlib.sha256(table).hexdigest(), 'rows', len(rows))
    print('candidate font sha256', hashlib.sha256(font_data).hexdigest(), 'glyphs', font['count'], 'cell', font['cell'])
    for i, row in enumerate(rows):
        decoded = ''.join(font['chars'].get(c, '?') if c < 0x8000 else '<%04x>' % c for c in row)
        print('row', i, 'codes', ','.join('%04x' % c for c in row), 'mapped', ascii(decoded))

inspect(a.original)
inspect(a.patched)
