#!/usr/bin/env python3
"""L9.11 — análise estrutural RO de Store_1.tf / authtok no HOST. Sem I/O no device."""
from __future__ import annotations
import argparse, collections, hashlib, math, struct, sys
from pathlib import Path

def entropy(data: bytes) -> float:
    if not data:
        return 0.0
    c = collections.Counter(data)
    n = len(data)
    return -sum((v / n) * math.log2(v / n) for v in c.values())

def analyze(path: Path) -> None:
    data = path.read_bytes()
    print(f"file={path}")
    print(f"size={len(data)}")
    print(f"sha256={hashlib.sha256(data).hexdigest()}")
    print(f"zeros={data.count(0)} entropy={entropy(data):.3f}")
    print(f"header32_hex={data[:32].hex()}")
    if data[:4] == b"SFS4":
        print("magic=SFS4")
        print(f"u16@4={struct.unpack_from('<H', data, 4)[0]} u16@6={struct.unpack_from('<H', data, 6)[0]}")
        print(f"u32@8={struct.unpack_from('<I', data, 8)[0]}")
        print(f"u16@12={struct.unpack_from('<H', data, 12)[0]}")
    nz = [i for i, b in enumerate(data) if b]
    print(f"nonzero_count={len(nz)} nonzero_first={nz[:12]} nonzero_last={nz[-8:]}")

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="+", type=Path)
    args = ap.parse_args()
    for p in args.paths:
        analyze(p)
        print()
    return 0

if __name__ == "__main__":
    sys.exit(main())
