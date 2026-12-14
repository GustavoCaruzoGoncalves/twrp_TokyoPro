#!/usr/bin/env python3
"""Parse Android boot/recovery image header (v0-v2)."""
from __future__ import annotations

import argparse
import hashlib
import struct
import sys
from pathlib import Path


def parse_bootimg(path: Path) -> None:
    data = path.read_bytes()
    print(f"file: {path}")
    print(f"size: {len(data)}")
    print(f"sha256: {hashlib.sha256(data).hexdigest()}")
    magic = data[0:8]
    print(f"magic: {magic!r} ({magic.hex()})")
    if not magic.startswith(b"ANDROID!"):
        print("Not an ANDROID! boot image")
        return

    kernel_size, kernel_addr = struct.unpack_from("<II", data, 8)
    ramdisk_size, ramdisk_addr = struct.unpack_from("<II", data, 16)
    second_size, second_addr = struct.unpack_from("<II", data, 24)
    tags_addr, page_size = struct.unpack_from("<II", data, 32)
    header_version = struct.unpack_from("<I", data, 40)[0]
    os_version = struct.unpack_from("<I", data, 44)[0]
    name = data[48:64].split(b"\x00", 1)[0]
    cmdline = data[64:576].split(b"\x00", 1)[0]

    print(f"header_version: {header_version}")
    print(f"kernel_size: {kernel_size} kernel_addr: {hex(kernel_addr)}")
    print(f"ramdisk_size: {ramdisk_size} ramdisk_addr: {hex(ramdisk_addr)}")
    print(f"second_size: {second_size} second_addr: {hex(second_addr)}")
    print(f"tags_addr: {hex(tags_addr)} page_size: {page_size}")
    print(f"os_version_raw: {os_version}")
    print(f"name: {name!r}")
    print(f"cmdline: {cmdline!r}")

    if header_version >= 1 and len(data) >= 1648:
        recovery_dtbo_size, recovery_dtbo_offset, header_size = struct.unpack_from(
            "<IQI", data, 1632
        )
        print(
            f"recovery_dtbo_size: {recovery_dtbo_size} "
            f"recovery_dtbo_offset: {recovery_dtbo_offset} "
            f"header_size: {header_size}"
        )
    if header_version >= 2 and len(data) >= 1660:
        dtb_size = struct.unpack_from("<I", data, 1648)[0]
        dtb_addr = struct.unpack_from("<Q", data, 1652)[0]
        print(f"dtb_size: {dtb_size} dtb_addr: {hex(dtb_addr)}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("images", nargs="+", type=Path)
    args = ap.parse_args()
    for img in args.images:
        parse_bootimg(img)
        print("---")
    return 0


if __name__ == "__main__":
    sys.exit(main())
