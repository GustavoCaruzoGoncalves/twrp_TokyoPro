#!/usr/bin/env python3
"""Somente LEITURA: captura PreLoader/BROM via VCOM serial e faz dump.

Evita o backend USB/libusb (quebrado neste host Windows).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import subprocess
import sys
import time
from pathlib import Path

import serial.tools.list_ports

MTK_VID = 0x0E8D
MTK_PIDS = {0x0003, 0x2000, 0x2001, 0x2006, 0x2007, 0x20FF}


def find_mtk_ports() -> list[str]:
    ports: list[str] = []
    for p in serial.tools.list_ports.comports():
        if p.vid == MTK_VID and (p.pid in MTK_PIDS or p.pid is not None):
            ports.append(p.device)
            print(f"[catch] found {p.device} vid={p.vid:04x} pid={(p.pid or 0):04x} {p.description}", flush=True)
    return ports


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--outdir", required=True)
    ap.add_argument("--mirror", default="")
    ap.add_argument(
        "--parts",
        default="recovery,recovery2,boot,boot2,vbmeta,vbmeta_system,vbmeta_vendor,dtbo",
    )
    ap.add_argument("--mtkclient", default=r"C:\Users\Administrator\Documents\twrp_TokyoPro\tools\mtkclient")
    ap.add_argument("--python", default=sys.executable)
    ap.add_argument("--wait-secs", type=int, default=180)
    args = ap.parse_args()

    outdir = Path(args.outdir)
    outdir.mkdir(parents=True, exist_ok=True)
    parts = [p.strip() for p in args.parts.split(",") if p.strip()]
    files = [str(outdir / f"{p}.img") for p in parts]

    print("[catch] polling for MediaTek VCOM/BROM serial...", flush=True)
    deadline = time.time() + args.wait_secs
    chosen = None
    while time.time() < deadline:
        found = find_mtk_ports()
        if found:
            chosen = found[0]
            break
        time.sleep(0.05)
    if not chosen:
        print("[catch] timeout waiting for MTK serial port", flush=True)
        return 2

    # Bind immediately to that COM for mtkclient
    # Connection flags MUST follow subcommand `r` (mtkclient argparse quirk).
    cmd = [
        args.python,
        "mtk.py",
        "r",
        "--skipwdt",
        f"--serialport={chosen}",
        ",".join(parts),
        ",".join(files),
    ]
    print("[catch] launching:", " ".join(cmd), flush=True)
    rc = subprocess.call(cmd, cwd=args.mtkclient)
    if rc != 0:
        print(f"[catch] mtk.py exit {rc}", flush=True)
        return rc

    meta = []
    sums = outdir / "SHA256SUMS.txt"
    if sums.exists():
        sums.unlink()
    for f in sorted(outdir.glob("*.img")):
        h = hashlib.sha256(f.read_bytes()).hexdigest()
        meta.append({"file": f.name, "bytes": f.stat().st_size, "sha256": h})
        with sums.open("a", encoding="utf-8") as fh:
            fh.write(f"{h}  {f.name}\n")
        print(f"[catch] {f.name}: {f.stat().st_size} bytes sha256={h}", flush=True)

    (outdir / "manifest.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    (outdir / "METHOD.txt").write_text(
        "\n".join(
            [
                "method: mtkclient read-only via MediaTek VCOM serial",
                f"serial_port: {chosen}",
                "command: mtk.py --skipwdt --serialport=<COM> r <parts> <files>",
                "write_ops: none",
                f"device_serial_expected: EYDYTOAQAYLROBWO",
                f"timestamp_utc: {time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}",
            ]
        )
        + "\n",
        encoding="utf-8",
    )

    if args.mirror:
        mirror = Path(args.mirror)
        mirror.mkdir(parents=True, exist_ok=True)
        for item in outdir.iterdir():
            if item.is_file():
                shutil.copy2(item, mirror / item.name)
        print(f"[catch] mirrored to {mirror}", flush=True)

    print("DUMP_OK", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
