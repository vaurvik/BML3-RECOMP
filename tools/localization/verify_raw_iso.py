#!/usr/bin/env python3
"""Verify that an ISO exactly matches the Mode 2 Form 1 user data of a BIN."""
import argparse
import hashlib
from pathlib import Path

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('raw', type=Path)
p.add_argument('iso', type=Path)
a = p.parse_args()
hash_raw = hashlib.sha256()
count = 0
with a.raw.open('rb') as raw:
    while sector := raw.read(2352):
        if (len(sector) != 2352 or sector[:12] != b'\0' + b'\xff' * 10 + b'\0' or
                sector[15] != 2 or sector[16:20] != sector[20:24] or sector[18] & 0x20):
            raise ValueError('Invalid Mode 2 Form 1 sector: ' + str(count))
        hash_raw.update(sector[24:2072])
        count += 1
with a.iso.open('rb') as iso:
    hash_iso = hashlib.file_digest(iso, 'sha256').hexdigest()
if hash_raw.hexdigest() != hash_iso:
    raise ValueError('BIN and ISO user data differ')
print('Verified', count, 'sectors; SHA-256:', hash_iso)
