#!/usr/bin/env python3
"""Collect successful observed main-program misses into a conservative AOT manifest."""
import argparse
import hashlib
import json
import re
import struct
from pathlib import Path

EXPECTED = '7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d'
MISS = re.compile(r'\[ee-live[^\]]*\] no translated code at (0x[0-9A-Fa-f]+) \(the program.s own code, not reached by the build\)')
EVENT = re.compile(r'\[ee-live[^\]]*\]')
SUCCESS = re.compile(r'\[ee-live[^\]]*\] switched in after [0-9.]+ s \(')


def elf_ranges(data):
    if len(data) < 52 or data[:7] != b'\x7fELF\x01\x01\x01':
        raise ValueError('Expected a 32-bit little-endian ELF')
    machine = struct.unpack_from('<H', data, 18)[0]
    phoff = struct.unpack_from('<I', data, 28)[0]
    phentsize, phnum = struct.unpack_from('<HH', data, 42)
    if machine != 8 or phentsize < 32 or phoff + phentsize * phnum > len(data):
        raise ValueError('Unexpected ELF machine or program header table')
    ranges = []
    for i in range(phnum):
        kind, offset, vaddr, _, filesz, _, flags, _ = struct.unpack_from('<8I', data, phoff + i * phentsize)
        if kind == 1 and flags & 1:
            if offset + filesz > len(data):
                raise ValueError('ELF segment outside file')
            ranges.append((vaddr, vaddr + filesz, offset))
    if not ranges:
        raise ValueError('No file-backed executable segments')
    return ranges


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--elf', required=True, type=Path)
    parser.add_argument('--out', required=True, type=Path, help='new output directory')
    parser.add_argument('logs', nargs='+', type=Path, help='trusted local runner stderr logs')
    a = parser.parse_args()
    data = a.elf.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != EXPECTED:
        raise ValueError('ELF SHA-256 does not match the tested game')
    ranges = elf_ranges(data)
    observed = {}
    rejected = []
    log_meta = []
    for path in sorted(a.logs, key=lambda p: str(p)):
        raw = path.read_bytes()
        log_meta.append({'path': str(path), 'sha256': hashlib.sha256(raw).hexdigest()})
        pending = None
        for line in raw.decode('utf-8', errors='replace').splitlines():
            match = MISS.search(line)
            if match:
                pending = int(match.group(1), 16)
                continue
            if not EVENT.search(line):
                continue
            if pending is not None and SUCCESS.search(line):
                pc = pending
                hit = [off + pc - lo for lo, hi, off in ranges if lo <= pc and pc + 4 <= hi]
                if pc & 3 or len(hit) != 1 or data[hit[0]:hit[0]+4] == b'\0'*4:
                    rejected.append({'address': f'0x{pc:08X}', 'log': str(path), 'reason': 'not aligned, uniquely file-backed executable, or nonzero'})
                else:
                    entry = observed.setdefault(pc, {'address': f'0x{pc:08X}', 'file_offset': hit[0], 'first_word_le': data[hit[0]:hit[0]+4].hex(), 'logs': []})
                    if str(path) not in entry['logs']:
                        entry['logs'].append(str(path))
            pending = None
    if not observed:
        raise ValueError('No successful main-program misses found')
    a.out.mkdir(parents=True, exist_ok=False)
    entries = [observed[k] for k in sorted(observed)]
    (a.out / 'entries.txt').write_text(''.join(e['address'] + '\n' for e in entries), encoding='ascii', newline='\n')
    manifest = {'format': 1, 'elf_sha256': digest, 'framework_revision': '157e1781de61c1b338986a8f6350024838c048f1', 'qualification': 'successful live miss and ELF location only; original bytes were not compared to guest memory', 'logs': log_meta, 'entries': entries, 'rejected': rejected}
    (a.out / 'manifest.json').write_text(json.dumps(manifest, indent=2, sort_keys=True) + '\n', encoding='utf-8', newline='\n')
    print(f"{len(entries)} qualified entries; {len(rejected)} rejected; output {a.out}")


if __name__ == '__main__':
    main()
