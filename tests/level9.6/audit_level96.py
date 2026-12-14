#!/usr/bin/env python3
"""Level 9.6 host audit — persist RO policy + Trustonic lifecycle in tree/ramdisk/image."""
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


def scan_crlf_bom(base: Path) -> list[tuple[str, str]]:
    bad = []
    files = list(base.rglob("*.rc")) + list(base.rglob("*.sh"))
    for name in ("prop.default", "default.prop"):
        for cand in (base / name, base / "system" / name):
            if cand.is_file():
                files.append(cand)
    seen = set()
    for p in files:
        if not p.is_file():
            continue
        key = str(p.resolve())
        if key in seen:
            continue
        seen.add(key)
        data = p.read_bytes()
        issues = []
        if data.startswith(b"\xef\xbb\xbf"):
            issues.append("BOM")
        cr = data.count(b"\r")
        if cr:
            issues.append(f"CR count={cr}")
        if issues:
            try:
                rel = str(p.relative_to(base))
            except ValueError:
                rel = str(p)
            bad.append((rel, "; ".join(issues)))
    return bad


def read_prop(path: Path, key: str) -> str | None:
    if not path.is_file():
        return None
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if line.startswith(key + "="):
            return line.split("=", 1)[1].strip()
    return None


def imports_of(rc: Path) -> list[str]:
    out = []
    for line in rc.read_text(encoding="utf-8", errors="replace").splitlines():
        s = line.strip()
        if s.startswith("import "):
            out.append(s.split(None, 1)[1].strip())
    return out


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


def audit_root(base: Path, prop_fallback: Path | None = None) -> None:
    print(f"=== L9.6 audit {base} ===")
    bad = scan_crlf_bom(base)
    if bad:
        for rel, iss in bad:
            print(f"  BAD {rel}: {iss}")
        fail(f"{len(bad)} CRLF/BOM file(s)")
    ok("no CRLF/BOM")

    hw = None
    for cand in (base / "prop.default", base / "default.prop"):
        hw = read_prop(cand, "ro.hardware") or hw
    if hw is None and prop_fallback:
        hw = read_prop(prop_fallback, "ro.hardware")
    if not hw:
        fail("ro.hardware missing")
    ok(f"ro.hardware={hw}")

    hw_rc = base / f"init.recovery.{hw}.rc"
    if not hw_rc.is_file():
        fail(f"missing {hw_rc.name}")
    if "/init.recovery.trustonic.rc" not in imports_of(hw_rc):
        fail(f"{hw_rc.name} missing trustonic import")
    ok(f"{hw_rc.name} imports trustonic")

    trc = (base / "init.recovery.trustonic.rc").read_text(encoding="utf-8", errors="replace")
    mount_sh = base / "system/bin/tokyopro_persist_mount.sh"
    start_sh = base / "system/bin/tokyopro_trustonic_start.sh"
    if not mount_sh.is_file():
        fail("missing tokyopro_persist_mount.sh")
    if not start_sh.is_file():
        fail("missing tokyopro_trustonic_start.sh")
    ok("persist mount + trustonic start scripts present")

    mt = mount_sh.read_text(encoding="utf-8", errors="replace")
    for needle in (
        "ro,nosuid,nodev,noexec,noatime",
        "/dev/block/by-name/persist",
        "tokyopro.persist.ready",
        "not fabricating",
        "refusing tmpfs",
    ):
        if needle not in mt:
            fail(f"persist mount script missing policy marker: {needle}")
    if re.search(r"mount\s+-t\s+\S+\s+-o\s+[^\n]*\brw\b", mt):
        fail("persist mount script appears to allow rw")
    ok("persist mount is RO-only with no tmpfs fallback")

    st = start_sh.read_text(encoding="utf-8", errors="replace")
    if re.search(r"mcDriverDaemon.*&|/vendor/bin/hw/.*&", st):
        fail("trustonic start still background-forks HAL/daemon")
    if 'start "$name"' not in st:
        fail('trustonic start must call init start "$name"')
    if "tokyopro.persist.ready" not in st:
        fail("trustonic start must require persist.ready")
    ok("trustonic start uses init start + persist gate (no daemon forks)")

    for svc in (
        "service mobicore ",
        "service trustonic_keymaster ",
        "service trustonic_tee ",
        "service trustonic_teeregistry ",
        "service hidl_memory_l91 ",
    ):
        if svc not in trc:
            fail(f"missing {svc.strip()}")

    blocks = re.split(r"(?m)^service ", trc)
    for block in blocks[1:]:
        name = block.split(None, 1)[0]
        body = block
        if name in (
            "mobicore",
            "trustonic_keymaster",
            "trustonic_tee",
            "trustonic_teeregistry",
            "trustonic_gatekeeper",
            "hidl_memory_l91",
        ):
            head = "\n".join(body.splitlines()[:20])
            if re.search(r"(?m)^\s*oneshot\s*$", head):
                fail(f"service {name} must not be oneshot (init must supervise)")
    ok("Trustonic HALs/daemon are init-supervised (not oneshot)")

    if "service tokyopro_persist_mount " not in trc:
        fail("missing persist mount service")
    if "start tokyopro_persist_mount" not in trc:
        fail("persist mount not started from RC")
    if "on property:tokyopro.persist.ready=1" not in trc:
        fail("Trustonic not gated on persist.ready")
    ok("RC order: persist mount → property → trustonic bootstrap")

    if "mkdir /mnt/vendor/persist/mcRegistry" in trc:
        fail("early-fs must not mkdir mcRegistry on persist")
    if "mkdir /mnt/vendor/persist/backup" in trc:
        fail("early-fs must not mkdir backup on persist")
    ok("no fake persist subdirs created before mount")

    if "setenv MC_AUTH_TOKEN_PATH /mnt/vendor/persist/backup" not in trc:
        fail("mobicore missing MC_AUTH_TOKEN_PATH setenv")
    ok("MC_AUTH_TOKEN_PATH set on mobicore")

    km = base / "vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml"
    if not km.is_file():
        fail("VINTF KM fragment missing")
    ok("VINTF keymaster@4.0 preserved")

    for cand in (base / "prop.default", base / "default.prop"):
        if cand.is_file() and re.search(
            r"(?m)^keymaster_ver=", cand.read_text(errors="replace")
        ):
            fail(f"forced keymaster_ver in {cand}")
    ok("no forced keymaster_ver")

    mt6762 = base / "init.recovery.mt6762.rc"
    if mt6762.is_file() and "9.6-exp" not in mt6762.read_text(errors="replace"):
        fail("mt6762.rc level not 9.6-exp")
    ok("level marker 9.6-exp in hardware RC")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", type=Path)
    ap.add_argument("--prop", type=Path)
    ap.add_argument("--image", type=Path)
    args = ap.parse_args()
    if not args.tree and not args.image:
        ap.error("need --tree and/or --image")
    if args.tree:
        audit_root(args.tree, args.prop)
    if args.image:
        with tempfile.TemporaryDirectory(prefix="l96img-") as td:
            rd = unpack_image(args.image, Path(td))
            audit_root(rd)
            l94 = ROOT / "builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img"
            if l94.is_file():
                ok(f"L9.4 artifact preserved: {l94.name}")
            fstab = next((p for p in rd.rglob("recovery.fstab") if p.is_file()), None)
            if fstab and "fileencryption=aes-256-xts:aes-256-cts:v2" not in fstab.read_text(
                errors="replace"
            ):
                fail("fstab lost FBE flags")
            if fstab:
                ok("fstab FBE flags preserved")
    print("RESULT: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
