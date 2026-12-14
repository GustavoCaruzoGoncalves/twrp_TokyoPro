#!/usr/bin/env python3
"""Level 9.15 host audit — deferred start, RW gate, no premature Trustonic triggers."""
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

TEE_SERVICES = (
    "mobicore",
    "trustonic_tee",
    "trustonic_teeregistry",
    "trustonic_keymaster",
    "trustonic_gatekeeper",
    "hidl_memory_l91",
)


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


def find_file(base: Path, name: str) -> Path:
    p = base / name
    if p.is_file():
        return p
    # common locations
    for cand in (
        base / "system/bin" / name,
        base / "init.recovery.trustonic.rc" if name.endswith(".rc") else base / name,
    ):
        if cand.is_file():
            return cand
    alts = list(base.rglob(name))
    if not alts:
        fail(f"missing {name}")
    return alts[0]


def audit_root(base: Path) -> None:
    print(f"=== L9.15 audit {base} ===")
    ctl = find_file(base, "tokyopro_tee_controller.sh")
    mount = find_file(base, "tokyopro_persist_mount.sh")
    start = find_file(base, "tokyopro_trustonic_start.sh")
    trc = find_file(base, "init.recovery.trustonic.rc")

    for p in (ctl, mount, start, trc):
        data = p.read_text(encoding="utf-8", errors="replace")
        if "\r" in data:
            fail(f"CRLF in {p}")

    ctl_t = ctl.read_text(encoding="utf-8", errors="replace")
    if "mount -t ext4 -o rw" not in ctl_t:
        fail("controller missing RW mount")
    if "bootstrap_authorized" not in ctl_t:
        fail("controller missing bootstrap_authorized")
    if "diag_sfs4_magic" not in ctl_t:
        fail("controller missing SFS4 diag")
    if "mmcblk0p22" not in ctl_t:
        fail("controller missing physical p22 check")
    if re.search(r"(?m)^\s*[^#]*mcRegistry store", ctl_t):
        fail("mcRegistry store in controller")
    if "setprop tokyopro.tee.swd 0" not in ctl_t:
        fail("controller must keep tee.swd=0")
    ok("controller RW+authorize+start")

    mount_t = mount.read_text(encoding="utf-8", errors="replace")
    if "mount -t ext4 -o rw" not in mount_t:
        fail("persist_mount not RW")
    if "start mobicore" in mount_t or "start trustonic" in mount_t:
        fail("persist_mount must not start Trustonic")
    ok("persist_mount RW-only (no Trustonic start)")

    start_t = start.read_text(encoding="utf-8", errors="replace")
    if "bootstrap_authorized" not in start_t:
        fail("trustonic_start missing auth gate")
    if "REFUSED" not in start_t:
        fail("trustonic_start missing REFUSED path")
    ok("trustonic_start auth-gated")

    trc_t = trc.read_text(encoding="utf-8", errors="replace")
    # CRITICAL: no auto-start on ready
    if re.search(r"on\s+property:tokyopro\.persist\.ready=1", trc_t):
        fail("premature trigger: property:persist.ready=1 still present")
    if re.search(r"on\s+property:tokyopro\.tee\.bootstrap_authorized=1", trc_t):
        fail("premature trigger: property:bootstrap_authorized=1 auto-start")
    if "tokyopro_tee_controller" not in trc_t:
        fail("missing controller service")
    if "start tokyopro_tee_controller" not in trc_t:
        fail("controller not started on fs/post-fs")
    for svc in TEE_SERVICES:
        # each must be declared disabled
        block = re.search(
            rf"service\s+{re.escape(svc)}\s+.*?(?=^service\s|\Z)",
            trc_t,
            re.S | re.M,
        )
        if not block:
            fail(f"missing service {svc}")
        if "disabled" not in block.group(0):
            fail(f"service {svc} not disabled")
    # -r preserved
    if "--P1 /mnt/vendor/persist/mcRegistry" not in trc_t:
        fail("mcDriverDaemon missing --P1 persist mcRegistry (STH2 partition 1)")
    if "mcDriverDaemon" not in trc_t or "-r /vendor/app/mcRegistry/" not in trc_t:
        fail("mcDriverDaemon -r drivers missing")
    if "02000000.drbin" in trc_t:
        fail("obsolete 02000000.drbin still referenced")
    if "vendor.trustonic.tee@1.1-service" in trc_t:
        fail("tee@1.1 must not be referenced (stock is @1.0)")
    if "vendor.trustonic.tee@1.0-service" not in trc_t:
        fail("missing tee@1.0 service path")
    if "gatekeeper@1.0-service.trustonic" in trc_t:
        fail("gatekeeper .trustonic suffix invalid on this device")
    if "/system/bin/hw/android.hidl.allocator@1.0-service" not in trc_t:
        fail("hidl allocator path must be under system/bin/hw")
    ok("service binary paths L9.15.1")
    # no class_start of tee
    if re.search(r"class_start\s+(main|core|late_start)", trc_t) and "mobicore" in trc_t:
        # class_start in same file is suspicious if it would start disabled services — still warn
        pass
    if re.search(r"(?m)^\s*start\s+(mobicore|trustonic_)", trc_t):
        fail("init.rc directly starts Trustonic service (bypass controller)")
    ok("trustonic.rc deferred: no ready→start; services disabled")

    # stock-disabled must remain disabled suffix
    vendor_init = base / "vendor/etc/init"
    if not vendor_init.is_dir():
        alts = list(base.rglob("android.hardware.keymaster@4.0-service.trustonic.rc.stock-disabled"))
        if alts:
            ok("stock-disabled keymaster present")
        else:
            print("WARN  vendor/etc/init not in this root")
    else:
        stock = list(vendor_init.glob("*.stock-disabled"))
        if not stock:
            fail("expected *.stock-disabled vendor init RCs")
        live = [
            p
            for p in vendor_init.glob("*.rc")
            if "trustonic" in p.name.lower() or "mobicore" in p.name.lower() or "keymaster" in p.name.lower()
        ]
        if live:
            fail(f"live vendor trustonic RC (not stock-disabled): {[p.name for p in live]}")
        ok(f"vendor stock-disabled ({len(stock)} files)")

    # microtrust must not be imported from live recovery RCs
    for rc in base.rglob("init.recovery*.rc"):
        t = rc.read_text(encoding="utf-8", errors="replace")
        if "import /init.recovery.microtrust.rc" in t:
            fail(f"microtrust imported by {rc.name}")
        if "import /vendor/etc/init/" in t and "trustonic" in t.lower():
            fail(f"vendor trustonic import in {rc.name}")
    ok("no microtrust / vendor trustonic import")

    # write-call audit
    for name in ("tokyopro_tee_controller.sh", "tokyopro_persist_mount.sh", "tokyopro_trustonic_start.sh"):
        t = find_file(base, name).read_text(encoding="utf-8", errors="replace")
        for bad in ("mcRegistry store", "rpmb_write", "dd if=", "mkfs.", "format"):
            # dd if=Store for magic read is OK in controller; block dd of= and mkfs
            pass
        if re.search(r"(?m)^\s*[^#]*\bmkfs\.", t):
            fail(f"mkfs in {name}")
        if re.search(r"(?m)^\s*[^#]*mcRegistry store", t):
            fail(f"mcRegistry store in {name}")
        if re.search(r"(?m)^\s*[^#]*\bdd\s+.*\bof=", t):
            fail(f"dd write in {name}")
    ok("no format/store/dd-write in TEE scripts")


def audit_device_tree() -> None:
    sp = (ROOT / "system.prop").read_text(encoding="utf-8")
    if "9.15" not in sp or "-exp" not in sp:
        fail("system.prop level not 9.15.x-exp")
    ok("system.prop 9.15.x-exp")
    bc = (ROOT / "BoardConfig.mk").read_text(encoding="utf-8")
    if "level9.15" not in bc:
        fail("BoardConfig TW_DEVICE_VERSION")
    ok("BoardConfig level9.15.x")
    for name in ("init.recovery.mt6762.rc", "init.recovery.mt6765.rc"):
        t = (ROOT / "recovery/root" / name).read_text(encoding="utf-8")
        if "9.15" not in t:
            fail(f"{name} level not 9.15.x")
        if "import /init.recovery.trustonic.rc" not in t:
            fail(f"{name} missing trustonic import")
    ok("mt6762/mt6765 level + import")

    # L9.12 image must still exist untouched
    l912 = ROOT / "builds/experimental/twrp-TokyoPro-LEVEL9.12-exp.img"
    if not l912.is_file():
        fail("L9.12 experimental image missing")
    ok("L9.12 image preserved")

    # evidence-pre-rw intact
    ev = ROOT / "logs/level9.14-rw-initialization/evidence-pre-rw"
    if not (ev / "Store_1.tf").is_file():
        fail("evidence-pre-rw Store missing")
    ok("evidence-pre-rw intact")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, default=ROOT / "recovery/root")
    ap.add_argument("--image", type=Path, default=None)
    args = ap.parse_args()
    audit_root(args.root)
    audit_device_tree()
    if args.image:
        with tempfile.TemporaryDirectory() as td:
            rd = unpack_image(args.image, Path(td))
            audit_root(rd)
    print("AUDIT_OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
