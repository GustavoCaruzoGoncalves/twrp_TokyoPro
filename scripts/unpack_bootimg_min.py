#!/usr/bin/env python3
"""Minimal unpacker for Android boot header v2 images."""
from __future__ import annotations

import argparse
import struct
from pathlib import Path


def align(value: int, page: int) -> int:
    return (value + page - 1) // page * page


def unpack(path: Path, outdir: Path) -> None:
    data = path.read_bytes()
    if data[0:8] != b"ANDROID!":
        raise SystemExit("not ANDROID! image")
    kernel_size = struct.unpack_from("<I", data, 8)[0]
    ramdisk_size = struct.unpack_from("<I", data, 16)[0]
    second_size = struct.unpack_from("<I", data, 24)[0]
    page_size = struct.unpack_from("<I", data, 36)[0]
    header_version = struct.unpack_from("<I", data, 40)[0]
    outdir.mkdir(parents=True, exist_ok=True)

    offset = page_size
    kernel = data[offset : offset + kernel_size]
    offset = align(offset + kernel_size, page_size)
    ramdisk = data[offset : offset + ramdisk_size]
    offset = align(offset + ramdisk_size, page_size)
    second = data[offset : offset + second_size] if second_size else b""
    if second_size:
        offset = align(offset + second_size, page_size)

    (outdir / "kernel").write_bytes(kernel)
    (outdir / "ramdisk.cpio").write_bytes(ramdisk)
    if second:
        (outdir / "second").write_bytes(second)

    meta = [
        f"header_version={header_version}",
        f"page_size={page_size}",
        f"kernel_size={kernel_size}",
        f"ramdisk_size={ramdisk_size}",
    ]

    if header_version >= 1:
        recovery_dtbo_size, recovery_dtbo_offset, header_size = struct.unpack_from(
            "<IQI", data, 1632
        )
        meta += [
            f"recovery_dtbo_size={recovery_dtbo_size}",
            f"recovery_dtbo_offset={recovery_dtbo_offset}",
            f"header_size={header_size}",
        ]
        if recovery_dtbo_size and recovery_dtbo_offset:
            dtbo = data[recovery_dtbo_offset : recovery_dtbo_offset + recovery_dtbo_size]
            (outdir / "recovery_dtbo.img").write_bytes(dtbo)

    if header_version >= 2:
        dtb_size = struct.unpack_from("<I", data, 1648)[0]
        # DTB follows after previous payload pages; compute from layout
        # After second comes recovery dtbo only if embedded by offset; for v2 standard
        # mkbootimg places: header | kernel | ramdisk | second | recovery_dtbo | dtb
        # Prefer reading at end of previous section when offset fields are used.
        # When recovery_dtbo_offset points into image, dtb typically follows that blob page-aligned.
        if header_version >= 1 and recovery_dtbo_size and recovery_dtbo_offset:
            dtb_off = align(recovery_dtbo_offset + recovery_dtbo_size, page_size)
        else:
            dtb_off = offset
        dtb = data[dtb_off : dtb_off + dtb_size]
        (outdir / "dtb").write_bytes(dtb)
        meta.append(f"dtb_size={dtb_size}")
        meta.append(f"dtb_offset={dtb_off}")

    (outdir / "meta.txt").write_text("\n".join(meta) + "\n", encoding="utf-8")
    print(f"unpacked to {outdir}")
    print("\n".join(meta))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("image", type=Path)
    ap.add_argument("-o", "--outdir", type=Path, required=True)
    args = ap.parse_args()
    unpack(args.image, args.outdir)


if __name__ == "__main__":
    main()
