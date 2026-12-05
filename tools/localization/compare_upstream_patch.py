#!/usr/bin/env python3
"""Compare selected upstream sector patch entries against separately supplied game files.

Outputs are game-derived and must remain private. Never pass original BIN/CUE as output.
The patch format is documented by upstream's MIT-licensed bl3_apply_patch.py; this
standalone inspection utility does not copy that implementation.
"""
import argparse, hashlib, json, struct, zlib
from pathlib import Path

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('patch', type=Path)
p.add_argument('files', type=Path, help='Directory containing extracted original files')
p.add_argument('output', type=Path, help='New directory for private derived files')
a = p.parse_args()
if a.output.exists(): raise SystemExit('Output must be a new directory')
raw = a.patch.read_bytes()
if raw[:8] != b'BL3PATCH': raise SystemExit('Bad patch magic')
n = struct.unpack_from('<I', raw, 8)[0]
meta = json.loads(raw[12:12+n])
data = zlib.decompress(raw[12+n:])
a.output.mkdir(parents=True)
print('patch sha256', hashlib.sha256(raw).hexdigest())
print('title', meta.get('title'))
for name in ('CDDATA.DIG', 'SLPM_626.43', 'MSG.MGC', 'DFPOP1W9.24G'):
    found = [f for f in meta['files'] if f['name'] == name]
    if len(found) != 1: raise ValueError('Missing or duplicate file entry: ' + name)
    info = found[0]
    src = (a.files / name).read_bytes()
    if len(src) != info['size']: raise ValueError('Original file size mismatch: ' + name)
    out = bytearray(src)
    seen = set()
    for rel, old, new, offset in info['sectors']:
        if rel in seen: raise ValueError('Duplicate sector')
        seen.add(rel)
        pos = rel * 2048
        size = min(2048, len(src)-pos)
        if size <= 0 or offset < 0 or offset + size > len(data): raise ValueError('Invalid sector bounds')
        replacement = data[offset:offset+size]
        if hashlib.sha1(src[pos:pos+size]).hexdigest() != old: raise ValueError('Original hash mismatch')
        if hashlib.sha1(replacement).hexdigest() != new: raise ValueError('Replacement hash mismatch')
        out[pos:pos+size] = replacement
    dst = a.output / name
    dst.write_bytes(out)
    print(name, 'sectors', len(seen), 'original sha256', hashlib.sha256(src).hexdigest(), 'patched sha256', hashlib.sha256(out).hexdigest())
