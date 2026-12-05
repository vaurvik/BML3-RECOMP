#!/usr/bin/env python3
"""Inspect the observed MSG.MGC text table without writing game data."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path


def inspect(data):
    text = data.decode('shift_jis', errors='strict')
    rows = text.splitlines()
    entries = []
    other = []
    for number, row in enumerate(rows, 1):
        if '\t' not in row:
            other.append({'line': number, 'length': len(row)})
            continue
        key, value = row.split('\t', 1)
        if not key or not key.isascii():
            raise ValueError(f'Invalid key on line {number}')
        entries.append((key, value))
    counts = Counter(key for key, _ in entries)
    return {
        'sha256': hashlib.sha256(data).hexdigest(),
        'bytes': len(data),
        'line_count': len(rows),
        'entry_count': len(entries),
        'unique_keys': len(counts),
        'duplicate_keys': {k: n for k, n in sorted(counts.items()) if n > 1},
        'duplicate_keys_with_distinct_values': [k for k, n in sorted(counts.items())
                                                  if n > 1 and len({v for key, v in entries if key == k}) > 1],
        'entries_with_literal_backslash_n': sum('\\n' in v for _, v in entries),
        'crlf_count': data.count(b'\r\n'),
        'non_tab_lines': other,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('file', type=Path)
    args = parser.parse_args()
    print(json.dumps(inspect(args.file.read_bytes()), indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
