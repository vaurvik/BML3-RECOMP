#!/usr/bin/env python3
"""Build a conservative English AOT seed list from reviewed observed PCs.

Japanese inputs are addresses, not native cache binaries; the English and
Japanese first 16 bytes must agree. English logs must contain only the boot ELF.
This does not prove runtime memory bytes match the ELF or cover every path.
"""
import argparse, hashlib, importlib.util, json
from pathlib import Path

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--english-elf',type=Path,required=True)
p.add_argument('--original-elf',type=Path,required=True)
p.add_argument('--japanese-entries',type=Path,required=True)
p.add_argument('--out',type=Path,required=True)
p.add_argument('logs',nargs='+',type=Path)
a=p.parse_args()
original=a.original_elf.read_bytes(); english=a.english_elf.read_bytes()
for data,digest in ((original,'7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d'),(english,'4ff1711a5717fdcf97b9612d73e4799c5be791ee814a9bdc1c2b92a944bb84ff')):
    if hashlib.sha256(data).hexdigest()!=digest: raise ValueError('Unexpected ELF hash')
spec=importlib.util.spec_from_file_location('ee_collector',Path(__file__).parents[1]/'interactive/collect-ee-misses.py')
collector=importlib.util.module_from_spec(spec);spec.loader.exec_module(collector)
ranges=collector.elf_ranges(english)
if collector.elf_ranges(original) != ranges: raise ValueError('Executable ELF mappings differ')
def offset(pc):
    found=[off+pc-lo for lo,hi,off in ranges if lo<=pc and pc+16<=hi]
    if pc&3 or len(found)!=1:raise ValueError('Not one aligned file-backed address: '+hex(pc))
    return found[0]
entries={}
for value in a.japanese_entries.read_text().split():
    pc=int(value,16);off=offset(pc)
    if english[off:off+16]!=original[off:off+16] or english[off:off+4]==bytes(4):raise ValueError('Japanese observed entry changed: '+hex(pc))
    entries.setdefault(pc,set()).add('japanese-observed-first-16-match')
logs=[]
for path in a.logs:
    raw=path.read_bytes(); logs.append({'path':str(path),'sha256':hashlib.sha256(raw).hexdigest()})
    text=raw.decode('utf-8',errors='replace')
    if '[exec] started ' in text or 'the game started another program' in text:raise ValueError('Log contains another program; cannot attribute PCs safely')
    pending=None
    for line in text.splitlines():
        match=collector.MISS.search(line)
        if match: pending=int(match.group(1),16);continue
        if not collector.EVENT.search(line):continue
        if pending is not None and collector.SUCCESS.search(line):
            off=offset(pending)
            if english[off:off+4]!=bytes(4):entries.setdefault(pending,set()).add('english-observed-success')
        pending=None
if not entries:raise ValueError('No entries')
a.out.mkdir(parents=True,exist_ok=False)
(a.out/'entries.txt').write_text(''.join(f'0x{pc:08X}\n' for pc in sorted(entries)),encoding='ascii',newline='\n')
manifest={'english_elf_sha256':hashlib.sha256(english).hexdigest(),'japanese_elf_sha256':hashlib.sha256(original).hexdigest(),'japanese_entries_sha256':hashlib.sha256(a.japanese_entries.read_bytes()).hexdigest(),'logs':logs,'entries':[{'pc':f'0x{pc:08X}','sources':sorted(entries[pc])} for pc in sorted(entries)],'caveat':'First 16 matching bytes or successful observed miss only; runtime bytes and full function identity are not proven.'}
(a.out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
print(len(entries),'qualified seed addresses;',sum('english-observed-success' in v for v in entries.values()),'observed in English runs')
