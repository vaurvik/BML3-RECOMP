#!/usr/bin/env python3
"""Inspect one candidate submenu record using separately supplied research tools.

The third-party repository is not vendored; its dig_extract and textscan modules
must be supplied explicitly. No game files are written.
"""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--archive', type=Path, required=True)
    parser.add_argument('--tools', type=Path, required=True)
    args = parser.parse_args()
    sys.path.insert(0, str(args.tools.resolve()))
    import dig_extract
    import textscan

    archive = args.archive.read_bytes()
    digest = hashlib.sha256(archive).hexdigest()
    if digest != 'fcb7231f686abf3e2f0cc752ec2fa81e71151bf2e36c5bb7d4014bdb2ad20026':
        raise ValueError('The archive hash does not match the examined game data')
    entries = dig_extract.read_header(archive)

    def subfile(entry, kind):
        record = entries[entry]
        data = dig_extract.load_entry(archive, record)
        if len(data) != record[1] * 2048 or record[2] * 16 > len(data):
            raise ValueError('Invalid decompressed entry size')
        found = []
        for index in range(record[2]):
            typ, size, offset, _ = struct.unpack_from('<4I', data, index * 16)
            if offset + size > len(data):
                raise ValueError('Subfile is outside the decompressed entry')
            if typ == kind:
                found.append((index, offset, data[offset:offset + size]))
        if len(found) != 1:
            raise ValueError(f'Expected one subfile of type {kind}, got {len(found)}')
        return record, found[0]

    table_record, (table_index, table_offset, table_data) = subfile(296, 2)
    font_record, (font_index, font_offset, font_data) = subfile(405, 3)
    rows = textscan.parse_strings(table_data)
    font = textscan.parse_glyphs(font_data)
    if not rows or not font:
        raise ValueError('Research tools did not recognize the table or glyph data')
    row = rows[0]
    decoded = ''.join(font['chars'].get(c, f'{{unknown:{c:04x}}}') if c < 0x8000
                      else f'{{control:{c:04x}}}' for c in row)
    result = {
        'archive_sha256': digest,
        'table': {'entry': 296, 'archive_record': table_record, 'sub_index': table_index,
                  'entry_offset': table_offset, 'length': len(table_data),
                  'sha256': hashlib.sha256(table_data).hexdigest(), 'row_count': len(rows)},
        'candidate_font': {'entry': 405, 'archive_record': font_record, 'sub_index': font_index,
                           'entry_offset': font_offset, 'length': len(font_data),
                           'sha256': hashlib.sha256(font_data).hexdigest(), 'glyph_count': font['count'],
                           'cell': font['cell'], 'texture': font['tex']},
        'row': 0, 'codes': [f'{c:04x}' for c in row], 'decoded_with_candidate_font': decoded,
    }
    print(json.dumps(result, ensure_ascii=True, indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
