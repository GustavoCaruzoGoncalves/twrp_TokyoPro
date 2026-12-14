#!/usr/bin/env python3
from pathlib import Path
import re
import sys

pats = [
    rb"fileencryption=[^\x00\n]{0,100}",
    rb"keydirectory=[^\x00\n]{0,100}",
    rb"metadata_encryption=[^\x00\n]{0,100}",
    rb"forceencrypt[^\x00\n]{0,60}",
    rb"encryptable[^\x00\n]{0,60}",
    rb"fscrypt[^\x00\n]{0,60}",
    rb"aes-256[^\x00\n]{0,60}",
    rb"md_udc[^\x00\n]{0,40}",
    rb"/metadata[^\x00\n]{0,80}",
    rb"keymaster[^\x00\n]{0,60}",
    rb"gatekeeper[^\x00\n]{0,60}",
    rb"mobicore[^\x00\n]{0,60}",
    rb"trustonic[^\x00\n]{0,60}",
]

def scan(path: Path):
    data = path.read_bytes()
    found = set()
    for pat in pats:
        for m in re.finditer(pat, data):
            found.add(m.group().decode("utf-8", "replace"))
    return found

def main():
    for arg in sys.argv[1:]:
        p = Path(arg)
        print(f"=== {p} ===")
        for s in sorted(scan(p)):
            print(s)

if __name__ == "__main__":
    main()
