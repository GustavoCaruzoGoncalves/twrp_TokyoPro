#!/usr/bin/env python3
"""Level 9.4 — fail if ramdisk/tree RC import chain is broken.

Checks CRLF/BOM, ro.hardware → init.recovery.${hw}.rc → import trustonic,
service + script + VINTF KM fragment, no forced keymaster_ver.
"""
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
    bad: list[tuple[str, str]] = []
    files: list[Path] = []
    for pat in ("*.rc", "*.sh"):
        files.extend(base.rglob(pat))
    for name in ("prop.default", "default.prop"):
        for cand in (base / name, base / "system" / name):
            if cand.is_file():
                files.append(cand)
    seen: set[str] = set()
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
        if not line or line.startswith("#"):
            continue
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
    outdir.mkdir(parents=True, exist_ok=True)
    unpack = ROOT / "scripts" / "unpack_bootimg_min.py"
    subprocess.check_call([sys.executable, str(unpack), "-o", str(outdir), str(image)])
    rd = outdir / "rd"
    if rd.exists():
        shutil.rmtree(rd)
    rd.mkdir()
    ramdisk = outdir / "ramdisk.cpio"
    raw = gzip.decompress(ramdisk.read_bytes())
    tmp = outdir / "ramdisk.raw"
    tmp.write_bytes(raw)
    subprocess.check_call(
        ["cpio", "-idm"], cwd=rd, stdin=tmp.open("rb"), stderr=subprocess.DEVNULL
    )
    return rd


def audit_root(base: Path, prop_fallback: Path | None = None) -> None:
    print(f"=== audit {base} ===")
    bad = scan_crlf_bom(base)
    if bad:
        for rel, iss in bad:
            print(f"  BAD {rel}: {iss}")
        fail(f"{len(bad)} file(s) with CRLF/BOM under {base}")
    ok("no CRLF/BOM in .rc/.sh/prop.default")

    hw = None
    for cand in (base / "prop.default", base / "default.prop"):
        hw = read_prop(cand, "ro.hardware") or hw
    if hw is None and prop_fallback:
        hw = read_prop(prop_fallback, "ro.hardware")
    if not hw:
        fail("ro.hardware not found")
    ok(f"ro.hardware={hw}")

    hw_rc = base / f"init.recovery.{hw}.rc"
    if not hw_rc.is_file():
        fail(f"missing {hw_rc.name}")
    ok(f"hardware RC present: {hw_rc.name}")

    imps = imports_of(hw_rc)
    trust = "/init.recovery.trustonic.rc"
    if trust not in imps:
        fail(f"{hw_rc.name} does not import {trust}; got {imps}")
    ok(f"{hw_rc.name} imports {trust}")

    for imp in imps:
        path = base / imp.lstrip("/")
        if not path.is_file():
            fail(f"imported file missing: {imp}")
    ok(f"all {len(imps)} imports resolve")

    trc = base / "init.recovery.trustonic.rc"
    text = trc.read_text(encoding="utf-8", errors="replace")
    if "service tokyopro_trustonic_start" not in text:
        fail("trustonic.rc missing service tokyopro_trustonic_start")
    if "start tokyopro_trustonic_start" not in text:
        fail("trustonic.rc missing start tokyopro_trustonic_start")
    ok("trustonic.rc defines + starts tokyopro_trustonic_start")

    script = base / "system/bin/tokyopro_trustonic_start.sh"
    if not script.is_file():
        fail("missing tokyopro_trustonic_start.sh")
    ok("starter script present")

    km = base / "vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml"
    if not km.is_file():
        fail("missing VINTF keymaster@4.0.xml")
    ok("VINTF keymaster@4.0.xml preserved")

    for cand in (base / "prop.default", base / "default.prop"):
        if cand.is_file() and re.search(r"(?m)^keymaster_ver=", cand.read_text(errors="replace")):
            fail(f"forced keymaster_ver in {cand}")
    ok("no forced keymaster_ver")


def compare_l93(rd: Path, l93_img: Path) -> None:
    if not l93_img.is_file():
        print("SKIP compare L9.3 (image missing)")
        return
    with tempfile.TemporaryDirectory(prefix="l93cmp-") as td:
        old = unpack_image(l93_img, Path(td))
        fstab_new = next((p for p in rd.rglob("recovery.fstab") if p.is_file()), None)
        if fstab_new and "fileencryption=aes-256-xts:aes-256-cts:v2" not in fstab_new.read_text(
            errors="replace"
        ):
            fail("fstab lost FBE flags")
        ok("fstab still has FBE xts:cts:v2")
        for label, base in (("L9.4", rd), ("L9.3", old)):
            if not (base / "vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml").is_file():
                fail(f"{label} missing KM VINTF")
        ok("L9.3 and L9.4 retain KM VINTF")
        new_imps = imports_of(rd / "init.recovery.mt6762.rc")
        old_imps = imports_of(old / "init.recovery.mt6762.rc")
        if "/init.recovery.trustonic.rc" not in new_imps:
            fail("L9.4 mt6762 missing trustonic import")
        ok(f"L9.4 mt6762 imports trustonic (L9.3 mt6762 had {old_imps})")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", type=Path)
    ap.add_argument("--prop", type=Path)
    ap.add_argument("--ramdisk", type=Path)
    ap.add_argument("--image", type=Path)
    ap.add_argument(
        "--compare-l93",
        type=Path,
        default=ROOT / "builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img",
    )
    args = ap.parse_args()
    if not any([args.tree, args.ramdisk, args.image]):
        ap.error("specify --tree and/or --ramdisk/--image")
    if args.tree:
        audit_root(args.tree, args.prop)
    if args.ramdisk:
        audit_root(args.ramdisk)
        compare_l93(args.ramdisk, args.compare_l93)
    if args.image:
        with tempfile.TemporaryDirectory(prefix="l94img-") as td:
            rd = unpack_image(args.image, Path(td))
            audit_root(rd)
            compare_l93(rd, args.compare_l93)
    print("RESULT: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
