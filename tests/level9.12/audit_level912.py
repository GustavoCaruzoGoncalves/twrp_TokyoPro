#!/usr/bin/env python3
"""Level 9.12 host audit — gate props, RO policy, no auto-write, level string."""
from __future__ import annotations

import argparse
import gzip
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def ok(msg: str) -> None:
    print(f"PASS  {msg}")


def fail(msg: str) -> None:
    print(f"FAIL  {msg}")
    raise SystemExit(1)


def unpack_image(image: Path, outdir: Path) -> Path:
    unpack = ROOT / "scripts" / "unpack_bootimg_min.py"
    subprocess.check_call([sys.executable, str(unpack), "-o", str(outdir), str(image)])
    rd = outdir / "rd"
    if rd.exists():
        shutil.rmtree(rd)
    rd.mkdir()
    raw = gzip.decompress((outdir / "ramdisk.cpio").read_bytes())
    tmp = outdir / "ramdisk.raw"
    tmp.write_bytes(raw)
    subprocess.check_call(
        ["cpio", "-idm"], cwd=rd, stdin=tmp.open("rb"), stderr=subprocess.DEVNULL
    )
    return rd


def audit_root(base: Path) -> None:
    print(f"=== L9.12 audit {base} ===")
    mount = base / "system/bin/tokyopro_persist_mount.sh"
    start = base / "system/bin/tokyopro_trustonic_start.sh"
    trc = base / "init.recovery.trustonic.rc"
    for p in (mount, start, trc):
        if not p.is_file():
            # unpacked ramdisk may nest differently
            alts = list(base.rglob(p.name))
            if not alts:
                fail(f"missing {p.name}")
            p = alts[0]
        data = p.read_text(encoding="utf-8", errors="replace")
        if "\r" in data:
            fail(f"CRLF in {p}")
        if p.name == "tokyopro_persist_mount.sh":
            if "EXPECT_STORE_BYTES=18432" in data:
                fail("old fixed-size gate still present")
            if "STORE_MIN_BYTES=4096" not in data:
                fail("missing STORE_MIN_BYTES")
            if "diag_sfs4_magic" not in data:
                fail("missing SFS4 diagnostic struct")
            if "ro,nosuid,nodev,noexec,noatime" not in data:
                fail("missing RO mount opts")
            if re.search(r"\bmount\b.*\brw\b", data):
                fail("RW mount pattern found")
            if "mcRegistry store" in data:
                fail("mcRegistry store in persist script")
            ok("persist_mount gate L9.12")
        if p.name == "tokyopro_trustonic_start.sh":
            if "tee.swd 0" not in data and "tokyopro.tee.swd 0" not in data:
                fail("trustonic_start must keep tee.swd=0")
            if re.search(r"(?m)^\s*[^#]*mcRegistry store", data):
                fail("store write invocation in trustonic_start")
            ok("trustonic_start separated readiness")
        if p.name == "init.recovery.trustonic.rc":
            if "tokyopro.persist.ready=1" not in data:
                fail("missing ready trigger")
            if "service mobicore" not in data:
                fail("missing mobicore service")
            ok("trustonic.rc bootstrap trigger")

    # level prop
    found_level = False
    for cand in base.rglob("*.rc"):
        t = cand.read_text(encoding="utf-8", errors="replace")
        if "ro.twrp.tokyopro.level 9.12-exp" in t or "ro.twrp.tokyopro.level=9.12-exp" in t:
            found_level = True
            break
    prop = base / "system.prop"
    if prop.is_file() and "9.12-exp" in prop.read_text(encoding="utf-8", errors="replace"):
        found_level = True
    # also check device tree system.prop via fallback outside ramdisk
    if not found_level:
        # when auditing recovery/root only
        pass
    if found_level:
        ok("level 9.12-exp present")
    else:
        # soft: device tree audited separately
        print("WARN  level prop not in this root (check device tree)")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, default=ROOT / "recovery/root")
    ap.add_argument("--image", type=Path, default=None)
    args = ap.parse_args()
    audit_root(args.root)
    # also device tree props
    sp = ROOT / "system.prop"
    if "9.12-exp" not in sp.read_text(encoding="utf-8"):
        fail("system.prop level not 9.12-exp")
    ok("system.prop 9.12-exp")
    bc = (ROOT / "BoardConfig.mk").read_text(encoding="utf-8")
    if "level9.12-exp" not in bc:
        fail("BoardConfig TW_DEVICE_VERSION")
    ok("BoardConfig level9.12-exp")
    if args.image:
        with tempfile.TemporaryDirectory() as td:
            rd = unpack_image(args.image, Path(td))
            audit_root(rd)
    print("AUDIT_OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
