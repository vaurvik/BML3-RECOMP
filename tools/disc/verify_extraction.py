#!/usr/bin/env python3
"""Compare an ISO listing and extracted files using pycdlib and bsdtar."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path
import pycdlib

class HashSink:
    def __init__(self):
        self.hash = hashlib.sha256()
        self.size = 0

    def write(self, data):
        self.hash.update(data)
        self.size += len(data)
        return len(data)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("iso", type=Path)
    parser.add_argument("directory", type=Path)
    parser.add_argument("inventory", type=Path)
    args = parser.parse_args()
    iso = pycdlib.PyCdlib()
    iso.open(str(args.iso))
    expected, files = set(), []
    try:
        for root, dirs, names in iso.walk(iso_path="/"):
            for directory in dirs:
                expected.add((root.rstrip("/") + "/" + directory).lstrip("/"))
            for name in names:
                path = (root.rstrip("/") + "/" + name.rsplit(";", 1)[0]).lstrip("/")
                if any(part in ("", ".", "..") or ":" in part or "\\" in part for part in path.split("/")):
                    raise ValueError(f"Unsafe path: {path!r}")
                expected.add(path)
                files.append((root.rstrip("/") + "/" + name, path))
        listed = subprocess.check_output(["tar", "-tf", str(args.iso)], text=True, encoding="utf-8").splitlines()
        actual = {name.rstrip("/") for name in listed if name not in (".", "./")}
        if actual != expected:
            raise ValueError(f"Listing mismatch: ISO-only={sorted(expected - actual)}, tar-only={sorted(actual - expected)}")
        inventory = []
        for iso_path, relative in files:
            target = args.directory / relative
            digest = hashlib.sha256()
            with target.open("rb") as f:
                for block in iter(lambda: f.read(1024 * 1024), b""):
                    digest.update(block)
            sink = HashSink()
            iso.get_file_from_iso_fp(sink, iso_path=iso_path)
            if digest.digest() != sink.hash.digest() or target.stat().st_size != sink.size:
                raise ValueError(f"Extracted file mismatch: {relative}")
            inventory.append({"iso_path": iso_path, "size": sink.size, "sha256": digest.hexdigest()})
        args.inventory.write_text(json.dumps(sorted(inventory, key=lambda x: x["iso_path"]), indent=2) + "\n", encoding="utf-8")
        print(f"Verified {len(expected)} paths, {len(files)} files, {sum(i['size'] for i in inventory)} bytes")
    finally:
        iso.close()

if __name__ == "__main__":
    main()
