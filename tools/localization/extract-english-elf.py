#!/usr/bin/env python3
"""Extract the verified English boot ELF from a user-owned patched raw disc."""
import argparse
import hashlib
import importlib.util
from pathlib import Path

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--raw', type=Path, required=True)
p.add_argument('--applier', type=Path, required=True)
p.add_argument('--out', type=Path, required=True)
a = p.parse_args()
for path, expected in ((a.raw, '262f391b94069356022ad17344a4e34901d71a1d5f9294baf5532cb646b55145'),
                       (a.applier, '9d232798a74fa0246faf58c066c6f4ca78cfc285c7a269b3c233a0370e19ff24')):
    with path.open('rb') as f:
        if hashlib.file_digest(f, 'sha256').hexdigest() != expected: raise ValueError('Unexpected input hash')
if a.out.resolve().is_relative_to(Path(__file__).resolve().parents[2] / 'original'):
    raise ValueError('Output must not be in an original directory')
spec = importlib.util.spec_from_file_location('upstream_bl3_applier', a.applier)
upstream = importlib.util.module_from_spec(spec)
spec.loader.exec_module(upstream)
with a.raw.open('rb') as f:
    lba, size = upstream.find_file(f, 'SLPM_626.43')
    data = upstream.read_user(f, lba, (size + 2047) // 2048)[:size]
if hashlib.sha256(data).hexdigest() != '4ff1711a5717fdcf97b9612d73e4799c5be791ee814a9bdc1c2b92a944bb84ff':
    raise ValueError('Unexpected extracted ELF')
with a.out.open('xb') as f: f.write(data)
print('Extracted verified English ELF:', a.out)
