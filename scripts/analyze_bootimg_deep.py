#!/usr/bin/env python3
"""Deep structural analysis of Android boot/recovery images (header v0-v2)."""
from __future__ import annotations

import argparse
import gzip
import hashlib
import json
import struct
import zlib
from pathlib import Path


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def align(value: int, page: int) -> int:
    return (value + page - 1) // page * page


def find_all(data: bytes, needle: bytes, limit: int = 20) -> list[int]:
    out, start = [], 0
    while len(out) < limit:
        i = data.find(needle, start)
        if i < 0:
            break
        out.append(i)
        start = i + 1
    return out


def try_decompress_kernel(kernel: bytes) -> dict:
    info = {"raw_sha256": sha256(kernel), "size": len(kernel), "format": "unknown"}
    if kernel[:2] == b"\x1f\x8b":
        info["format"] = "gzip"
        try:
            raw = gzip.decompress(kernel)
            info["uncompressed_size"] = len(raw)
            info["uncompressed_sha256"] = sha256(raw)
            info["uncompressed_magic"] = raw[:4].hex()
        except Exception as e:  # noqa: BLE001
            info["gzip_error"] = str(e)
    elif kernel[:4] == b"\xfd7zXZ":
        info["format"] = "xz"
    elif kernel[:2] == b"MZ" or kernel[:4] == b"\x7fELF":
        info["format"] = "uncompressed-or-pe"
    # Look for DTB appended to Image.gz-dtb style
    dtb_hits = find_all(kernel, b"\xd0\x0d\xfe\xed", limit=5)
    info["dtb_magic_offsets_in_kernel_blob"] = dtb_hits
    return info


def extract_strings(data: bytes, min_len: int = 6, limit: int = 80) -> list[str]:
    out, cur = [], bytearray()
    for b in data:
        if 32 <= b < 127:
            cur.append(b)
        else:
            if len(cur) >= min_len:
                out.append(cur.decode("ascii", "ignore"))
                if len(out) >= limit:
                    return out
            cur.clear()
    if len(cur) >= min_len and len(out) < limit:
        out.append(cur.decode("ascii", "ignore"))
    return out


def interesting_strings(blobs: list[bytes]) -> list[str]:
    keys = (
        "console=",
        "androidboot",
        "mt676",
        "Tokyo",
        "5029",
        "k62v1",
        "verity",
        "avb",
        "recovery",
        "JRD_",
        "bootopt",
        "fsmgr",
        "overlay",
        "tegra",
        "mediatek",
        "Linux version",
    )
    found = []
    for blob in blobs:
        for s in extract_strings(blob, 5, 5000):
            low = s.lower()
            if any(k.lower() in low for k in keys):
                found.append(s[:200])
    # unique preserve order
    seen, uniq = set(), []
    for s in found:
        if s not in seen:
            seen.add(s)
            uniq.append(s)
    return uniq[:120]


def analyze(path: Path) -> dict:
    data = path.read_bytes()
    report: dict = {
        "path": str(path),
        "size": len(data),
        "sha256": sha256(data),
    }
    if data[:8] != b"ANDROID!":
        report["error"] = "not ANDROID! boot image"
        return report

    kernel_size, kernel_addr = struct.unpack_from("<II", data, 8)
    ramdisk_size, ramdisk_addr = struct.unpack_from("<II", data, 16)
    second_size, second_addr = struct.unpack_from("<II", data, 24)
    tags_addr, page_size = struct.unpack_from("<II", data, 32)
    header_version = struct.unpack_from("<I", data, 40)[0]
    os_version = struct.unpack_from("<I", data, 44)[0]
    name = data[48:64].split(b"\x00", 1)[0].decode("ascii", "ignore")
    cmdline = data[64:576].split(b"\x00", 1)[0].decode("ascii", "ignore")

    # Decode os_version packing: (A << 25) | (B << 18) | (C << 11) | patch_year_month
    a = (os_version >> 25) & 0x7F
    b = (os_version >> 18) & 0x7F
    c = (os_version >> 11) & 0x7F
    y = 2000 + ((os_version >> 4) & 0x7F)
    m = os_version & 0xF

    report.update(
        {
            "header_version": header_version,
            "kernel_size": kernel_size,
            "kernel_addr": hex(kernel_addr),
            "ramdisk_size": ramdisk_size,
            "ramdisk_addr": hex(ramdisk_addr),
            "second_size": second_size,
            "second_addr": hex(second_addr),
            "tags_addr": hex(tags_addr),
            "page_size": page_size,
            "os_version_raw": os_version,
            "os_version_decoded": f"{a}.{b}.{c}",
            "os_patch_level_decoded": f"{y:04d}-{m:02d}",
            "name": name,
            "cmdline": cmdline,
            "implied_kernel_base": hex(kernel_addr - 0x8000)
            if kernel_addr >= 0x8000
            else None,
            "implied_ramdisk_offset": hex(ramdisk_addr - (kernel_addr - 0x8000))
            if kernel_addr >= 0x8000
            else None,
            "implied_tags_offset": hex(tags_addr - (kernel_addr - 0x8000))
            if kernel_addr >= 0x8000
            else None,
        }
    )

    offset = page_size
    kernel = data[offset : offset + kernel_size]
    offset = align(offset + kernel_size, page_size)
    ramdisk = data[offset : offset + ramdisk_size]
    offset = align(offset + ramdisk_size, page_size)
    second = data[offset : offset + second_size] if second_size else b""
    if second_size:
        offset = align(offset + second_size, page_size)

    report["kernel"] = try_decompress_kernel(kernel)
    report["ramdisk"] = {
        "sha256": sha256(ramdisk),
        "size": len(ramdisk),
        "gzip_magic": ramdisk[:2] == b"\x1f\x8b",
        "cpio_or_compressed": True,
    }

    recovery_dtbo = b""
    dtb = b""
    if header_version >= 1 and len(data) >= 1648:
        recovery_dtbo_size, recovery_dtbo_offset, header_size = struct.unpack_from(
            "<IQI", data, 1632
        )
        report["recovery_dtbo_size"] = recovery_dtbo_size
        report["recovery_dtbo_offset"] = recovery_dtbo_offset
        report["header_size"] = header_size
        if recovery_dtbo_size and recovery_dtbo_offset:
            recovery_dtbo = data[
                recovery_dtbo_offset : recovery_dtbo_offset + recovery_dtbo_size
            ]
            report["recovery_dtbo_sha256"] = sha256(recovery_dtbo)
            report["recovery_dtbo_magic"] = recovery_dtbo[:4].hex()

    if header_version >= 2 and len(data) >= 1660:
        dtb_size = struct.unpack_from("<I", data, 1648)[0]
        dtb_addr = struct.unpack_from("<Q", data, 1652)[0]
        report["dtb_size"] = dtb_size
        report["dtb_addr"] = hex(dtb_addr)
        if header_version >= 1 and report.get("recovery_dtbo_size"):
            dtb_off = align(
                report["recovery_dtbo_offset"] + report["recovery_dtbo_size"], page_size
            )
        else:
            dtb_off = offset
        dtb = data[dtb_off : dtb_off + dtb_size]
        report["dtb_offset"] = dtb_off
        report["dtb_sha256"] = sha256(dtb)
        report["dtb_magic"] = dtb[:4].hex()

    # AVB footer at end?
    report["has_avb_footer_magic"] = data[-4096:].find(b"AVBf") >= 0 or data.find(
        b"AVB0"
    ) >= 0
    avb0 = find_all(data, b"AVB0", limit=5)
    avbf = find_all(data, b"AVBf", limit=5)
    report["avb0_offsets"] = avb0
    report["avbf_offsets"] = avbf

    report["interesting_strings"] = interesting_strings(
        [kernel, ramdisk[: min(len(ramdisk), 2_000_000)], dtb, recovery_dtbo, data[:4096]]
    )

    # Trailing padding after payload
    used = len(data)
    for end_candidate in (dtb_off + len(dtb) if dtb else offset,):
        report["payload_end_estimate"] = end_candidate
        report["trailing_bytes"] = max(0, len(data) - end_candidate)
        report["trailing_nonzero"] = any(
            b != 0 for b in data[end_candidate:]
        ) if end_candidate < len(data) else False

    return report


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("images", nargs="+", type=Path)
    ap.add_argument("-o", "--json-out", type=Path)
    args = ap.parse_args()
    reports = [analyze(p) for p in args.images]
    text = json.dumps(reports if len(reports) > 1 else reports[0], indent=2)
    print(text)
    if args.json_out:
        args.json_out.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
