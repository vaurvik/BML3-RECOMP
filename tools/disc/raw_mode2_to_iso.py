#!/usr/bin/env python3
"""Convert a verified raw MODE2 Form 1 track to a 2048-byte-sector ISO.

Refuses unsupported or malformed sectors and never overwrites an output file.
"""
import argparse
from pathlib import Path

RAW = 2352
SYNC = b"\x00" + b"\xff" * 10 + b"\x00"

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    if args.source.stat().st_size % RAW:
        raise ValueError("Input length is not a multiple of 2352 bytes")
    with args.source.open("rb") as source, args.destination.open("xb") as output:
        sector = 0
        while raw := source.read(RAW):
            if (len(raw) != RAW or raw[:12] != SYNC or raw[15] != 2
                    or raw[16:20] != raw[20:24] or raw[18] & 0x20):
                raise ValueError(f"Unsupported or malformed sector {sector}; incomplete output must be discarded")
            output.write(raw[24:2072])
            sector += 1
    print(f"Converted {sector} MODE2 Form 1 sectors")

if __name__ == "__main__":
    main()
