#!/usr/bin/env python3
"""Create an isolated 2048-byte-sector English ISO from verified original media.

The upstream patch applier is supplied separately and is not distributed here.
The output contains game data and must not be committed or redistributed.
"""
import argparse
import hashlib
import importlib.util
from pathlib import Path
import shutil

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--raw', type=Path, required=True)
p.add_argument('--iso', type=Path, required=True)
p.add_argument('--patch', type=Path, required=True)
p.add_argument('--applier', type=Path, required=True)
p.add_argument('--out', type=Path, required=True)
a = p.parse_args()
expected = {'raw':'8ffb468c087c61fd5e8fddd63fe68c26f84be6f52f6d8fceda70531fadf6acb7',
            'iso':'a0c61c34236486bc694a6a1e37e2bc75b67c1a13f96b25ae30691c4322b9dc22',
            'patch':'ea50e827cf0f0a3105f2c4417a352837087273a2c00bf49112e9d946f094047b'}
for name in expected:
    path = getattr(a, name)
    h = hashlib.file_digest(path.open('rb'), 'sha256').hexdigest()
    if h != expected[name]: raise ValueError(name + ' hash mismatch')
if a.out.exists(): raise ValueError('Output must not exist')
if a.out.resolve().is_relative_to(a.raw.resolve().parent): raise ValueError('Output must be outside the original directory')
with a.applier.open('rb') as f:
    if hashlib.file_digest(f, 'sha256').hexdigest() != '9d232798a74fa0246faf58c066c6f4ca78cfc285c7a269b3c233a0370e19ff24':
        raise ValueError('Unexpected upstream applier revision')
spec = importlib.util.spec_from_file_location('upstream_bl3_applier', a.applier)
upstream = importlib.util.module_from_spec(spec)
spec.loader.exec_module(upstream)
meta, payload = upstream.load_patch(str(a.patch))
plan, sectors = [], set()
with a.raw.open('rb') as raw, a.iso.open('rb') as iso:
    for info in meta['files']:
        lba, size = upstream.find_file(raw, info['name'])
        if size != info['size']: raise ValueError('File size mismatch: ' + info['name'])
        for rel, old_sha, new_sha, offset in info['sectors']:
            pos = rel * 2048
            n = min(2048, size - pos)
            sector = lba + rel
            if n <= 0 or offset < 0 or offset + n > len(payload) or sector in sectors:
                raise ValueError('Bad or duplicate sector')
            sectors.add(sector)
            iso.seek(sector * 2048)
            original = iso.read(n)
            replacement = payload[offset:offset+n]
            if hashlib.sha1(original).hexdigest() != old_sha: raise ValueError('Original sector mismatch')
            if hashlib.sha1(replacement).hexdigest() != new_sha: raise ValueError('Replacement sector mismatch')
            plan.append((sector, n, offset, new_sha))
print('Verified',len(plan),'original and replacement sectors across',len(meta['files']),'files',flush=True)
created = False
try:
    with a.out.open('xb') as dest:
        created = True
        with a.iso.open('rb') as src:
            shutil.copyfileobj(src, dest, 8 * 1024 * 1024)
        for sector, n, offset, _ in plan:
            dest.seek(sector * 2048)
            dest.write(payload[offset:offset+n])
    with a.out.open('rb') as dest:
        for sector,n,_,expected_sha in plan:
            dest.seek(sector * 2048)
            if hashlib.sha1(dest.read(n)).hexdigest() != expected_sha: raise ValueError('Output verification failed')
except BaseException:
    if created: a.out.unlink(missing_ok=True)
    raise
with a.out.open('rb') as f: print('output sha256',hashlib.file_digest(f,'sha256').hexdigest(),flush=True)
