#!/usr/bin/env python3
"""Summarize bounded runner timing without counting unrelated background compiles."""
import argparse
import re
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('runs', nargs='+', type=Path)
args = parser.parse_args()
for run in args.runs:
    lines = (run / 'stderr.log').read_text(encoding='utf-8', errors='replace').splitlines()
    misses = [line for line in lines if '[ee-live' in line and 'no translated code at ' in line and 'the game waits' in line]
    waits = []
    pending = False
    for line in lines:
        if '[ee-live' not in line:
            continue
        if 'no translated code at ' in line and 'the game waits' in line:
            pending = True
        elif pending:
            match = re.search(r'switched in after ([0-9.]+) s', line)
            if match:
                waits.append(float(match.group(1)))
            pending = False
    time = next((line for line in lines if re.search(r'\[time\] frames .*ms per frame', line)), 'frame interval unavailable')
    audio = next((line for line in lines if '[audio] the device got' in line), 'audio summary unavailable')
    memory = (run / 'memory.txt').read_text().strip().replace('\n', '; ') if (run / 'memory.txt').exists() else 'memory not sampled'
    print(f'{run}\n  misses={len(misses)}, completed_waits={len(waits)}, rounded_total_s={sum(waits):.1f}, max_wait_s={max(waits, default=0):.1f}\n  {time}\n  {audio}\n  {memory}')
