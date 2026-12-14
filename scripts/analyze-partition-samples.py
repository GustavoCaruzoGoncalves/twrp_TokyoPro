#!/usr/bin/env python3
"""Read-only analysis of partition head samples."""
from pathlib import Path
import struct
import sys

def entropy(b: bytes) -> float:
    if not b:
        return 0.0
    from collections import Counter
    import math
    c = Counter(b)
    n = len(b)
    return -sum((v / n) * math.log2(v / n) for v in c.values())

def analyze(path: Path):
    data = path.read_bytes()
    nz = sum(1 for x in data if x)
    print(f"\n=== {path.name} ({len(data)} bytes) ===")
    print(f"nonzero={nz} ({100*nz/max(len(data),1):.2f}%) entropy~{entropy(data[:65536]):.3f}")
    print(f"head16={data[:16].hex()}")
    # F2FS magic @ 0x400
    if len(data) >= 0x404:
        mag = struct.unpack_from("<I", data, 0x400)[0]
        print(f"u32@0x400={mag:#x} (f2fs=0xf2f52010)")
    if len(data) >= 0x43a:
        em = struct.unpack_from("<H", data, 0x438)[0]
        print(f"u16@0x438={em:#x} (ext4=0xef53)")
    # LP metadata magic
    for off in (0, 0x1000, 0x3000):
        if len(data) >= off + 8:
            sig = data[off : off + 8]
            if sig[:4] == b"\x67\x44\x6c\x61" or sig == b"gDla\x00\x00\x00\x00" or b"GPL" in data[off:off+16]:
                print(f"possible LP-ish at {off:#x}: {sig!r}")
            if data[off : off + 4] == b"\x28\x02\x00\x00" or data[off:off+8] == b"\x00\x00\x00\x00\x00\x00\x00\x00":
                pass
    # Android sparse
    if data[:4] == b"\x3a\xff\x26\xed":
        print("ANDROID SPARSE magic")
    if data[:8] == b"ANDROID!":
        print("boot ANDROID! header")
    # LP geometry/metadata common: "gDla" little-endian for LpMetadataGeometry
    idx = data.find(b"gDla")
    if idx >= 0:
        print(f"LP geometry magic 'gDla' at {idx:#x}")
    idx = data.find(b"\x30\x50\x4c\x41")  # 0x414c5030 PLA0?
    # Search printable crypto/fstab strings in sample
    import re
    strs = set()
    for m in re.finditer(rb"[\x20-\x7e]{6,80}", data[: min(len(data), 2_000_000)]):
        s = m.group().decode()
        if any(k in s.lower() for k in ("encrypt", "fbe", "f2fs", "trustonic", "keymaster", "vendor", "fstab", "mobicore", "gatekeeper")):
            strs.add(s)
    for s in sorted(strs)[:40]:
        print(f"  str: {s}")

def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    for p in sorted(root.rglob("*.bin")):
        analyze(p)

if __name__ == "__main__":
    main()
