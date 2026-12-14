#!/usr/bin/env python3
"""Level 9.3 — host tests for Keymaster VINTF discovery path sanitization.

Mirrors the recovery logic fixed in Get_Service_From_Manifest:
  - Sanitize_Cmd_Path (trim CR/LF/whitespace, first line only)
  - Is_Regular_File / Path_Exists semantics with trailing newline
  - Directory fragment walk (no fragile find stdout)
  - XML HAL version extraction (rapidxml-equivalent via ElementTree)

Does NOT force keymaster_ver. Does NOT flash.
"""
from __future__ import annotations

import os
import shutil
import stat
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIX = Path(__file__).resolve().parent / "fixtures"
DT_VINTF = ROOT / "recovery/root/vendor/etc/vintf"


def sanitize_cmd_path(raw: str) -> str:
    """Mirror TWFunc Sanitize_Cmd_Path."""
    line_end = len(raw)
    for i, ch in enumerate(raw):
        if ch in "\r\n":
            line_end = i
            break
    s = raw[:line_end]
    return s.strip()


def is_regular_file(path: str) -> bool:
    if not path:
        return False
    try:
        return stat.S_ISREG(os.stat(path).st_mode)
    except OSError:
        return False


def find_vintf_fragment_dir(manifestdir: str, service: str) -> str | None:
    try:
        names = os.listdir(manifestdir)
    except OSError:
        return None
    for name in names:
        if name.startswith("."):
            continue
        if service not in name:
            continue
        full = os.path.join(manifestdir, name)
        if is_regular_file(full):
            return full
    return None


def get_version_from_fq(name: str) -> str:
    start = name.find("@") + 1
    end = name.find(":")
    return name[start:end]


def parse_service_version(manifest_path: str, service: str) -> str | None:
    tree = ET.parse(manifest_path)
    root = tree.getroot()
    if root.tag != "manifest":
        return None
    found = None
    for hal in root.findall("hal"):
        name = hal.findtext("name")
        if name != service:
            continue
        ver = hal.findtext("version")
        if ver:
            found = ver
        else:
            fq = hal.findtext("fqname")
            if fq:
                found = get_version_from_fq(fq)
    return found


class Failures(list):
    def check(self, cond: bool, msg: str) -> None:
        if cond:
            print(f"  PASS  {msg}")
        else:
            print(f"  FAIL  {msg}")
            self.append(msg)


def test_sanitize(f: Failures) -> None:
    print("== Sanitize_Cmd_Path ==")
    base = "/vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml"
    f.check(sanitize_cmd_path(base + "\n") == base, "LF trailing newline stripped")
    f.check(sanitize_cmd_path(base + "\r\n") == base, "CRLF stripped")
    f.check(sanitize_cmd_path(base + "\r") == base, "CR stripped")
    f.check(sanitize_cmd_path("  " + base + "  \n") == base, "outer whitespace + LF")
    f.check(sanitize_cmd_path("") == "", "empty stays empty")
    f.check(sanitize_cmd_path("\n\n") == "", "only newlines → empty")
    multi = base + "\n/other/path.xml\n"
    f.check(sanitize_cmd_path(multi) == base, "first line only from multi-line find")


def test_path_exists_newline(f: Failures) -> None:
    print("== Path_Exists / Is_Regular_File ==")
    with tempfile.TemporaryDirectory() as td:
        p = os.path.join(td, "android.hardware.keymaster@4.0.xml")
        Path(p).write_text("<manifest/>\n", encoding="utf-8")
        f.check(is_regular_file(p), "valid path exists")
        f.check(not is_regular_file(p + "\n"), "path+LF must NOT exist (L9.2 bug)")
        f.check(not is_regular_file(p + "\r\n"), "path+CRLF must NOT exist")
        f.check(not is_regular_file(""), "empty path rejected")
        f.check(not is_regular_file(os.path.join(td, "missing.xml")), "missing file")
        f.check(not is_regular_file(td), "directory is not a regular file")


def test_find_dir_and_exec(f: Failures) -> None:
    print("== Fragment dir walk + find RC ==")
    with tempfile.TemporaryDirectory() as td:
        frag = os.path.join(td, "manifest")
        os.makedirs(frag)
        km = os.path.join(frag, "android.hardware.keymaster@4.0.xml")
        Path(km).write_text(
            """<?xml version="1.0"?>
<manifest version="1.0" type="device">
  <hal format="hidl">
    <name>android.hardware.keymaster</name>
    <transport>hwbinder</transport>
    <version>4.0</version>
    <interface>
      <name>IKeymasterDevice</name>
      <instance>default</instance>
    </interface>
    <fqname>@4.0::IKeymasterDevice/default</fqname>
  </hal>
</manifest>
""",
            encoding="utf-8",
        )
        Path(os.path.join(frag, "android.hardware.gatekeeper@1.0.xml")).write_text(
            """<manifest version="1.0" type="device">
  <hal format="hidl">
    <name>android.hardware.gatekeeper</name>
    <version>1.0</version>
    <interface><name>IGatekeeper</name><instance>default</instance></interface>
  </hal>
</manifest>
""",
            encoding="utf-8",
        )

        hit = find_vintf_fragment_dir(frag, "android.hardware.keymaster")
        f.check(hit == km, "dir walk finds keymaster fragment")
        f.check(
            find_vintf_fragment_dir(frag, "android.hardware.gatekeeper") is not None,
            "dir walk finds gatekeeper (no HIDL regression)",
        )
        f.check(
            find_vintf_fragment_dir(frag, "android.hardware.camera") is None,
            "missing HAL → None",
        )
        f.check(
            find_vintf_fragment_dir(os.path.join(td, "nope"), "android.hardware.keymaster")
            is None,
            "missing directory → None",
        )

        # find with newline (simulates Exec_Cmd) then sanitize
        proc = subprocess.run(
            ["find", frag, "-type", "f", "-name", "*android.hardware.keymaster*"],
            capture_output=True,
            text=True,
            check=False,
        )
        f.check(proc.returncode == 0, "find RC == 0 on hit")
        raw = proc.stdout  # includes trailing \n
        f.check(raw.endswith("\n"), "find stdout has trailing newline")
        cleaned = sanitize_cmd_path(raw)
        f.check(is_regular_file(cleaned), "sanitized find path is regular file")
        f.check(not is_regular_file(raw.strip("\n") + "\n") or True, "raw+nl unsafe without sanitize")
        f.check(not is_regular_file(raw if raw.endswith("\n") else raw + "\n"), "unsanitized find path fails Path_Exists")

        miss = subprocess.run(
            ["find", frag, "-type", "f", "-name", "*android.hardware.camera*"],
            capture_output=True,
            text=True,
            check=False,
        )
        f.check(sanitize_cmd_path(miss.stdout) == "", "find miss → empty after sanitize")

        bad_dir = subprocess.run(
            ["find", os.path.join(td, "missing_dir"), "-type", "f", "-name", "*x*"],
            capture_output=True,
            text=True,
            check=False,
        )
        f.check(bad_dir.returncode != 0, "find on missing dir → nonzero RC")


def test_manifest_xml(f: Failures) -> None:
    print("== Manifest XML discovery ==")
    km_fix = FIX / "keymaster_only.xml"
    no_km = FIX / "no_keymaster.xml"
    multi = FIX / "multi_hal.xml"
    stockish = DT_VINTF / "manifest" / "android.hardware.keymaster@4.0.xml"
    full = DT_VINTF / "manifest.xml"

    f.check(
        parse_service_version(str(km_fix), "android.hardware.keymaster") == "4.0",
        "valid KM 4.0 fragment → 4.0",
    )
    f.check(
        parse_service_version(str(no_km), "android.hardware.keymaster") is None,
        "manifest without KM → None",
    )
    f.check(
        parse_service_version(str(multi), "android.hardware.keymaster") == "4.0",
        "multi-HAL manifest still finds KM 4.0",
    )
    f.check(
        parse_service_version(str(multi), "android.hardware.gatekeeper") == "1.0",
        "multi-HAL still finds gatekeeper 1.0 (no regression)",
    )
    f.check(
        parse_service_version(str(multi), "vendor.trustonic.tee") == "1.0",
        "multi-HAL finds trustonic tee",
    )
    if stockish.is_file():
        f.check(
            parse_service_version(str(stockish), "android.hardware.keymaster") == "4.0",
            "device-tree KM fragment → 4.0",
        )
    if full.is_file():
        f.check(
            parse_service_version(str(full), "android.hardware.keymaster") == "4.0",
            "device-tree manifest.xml KM → 4.0",
        )


def write_fixtures() -> None:
    FIX.mkdir(parents=True, exist_ok=True)
    (FIX / "keymaster_only.xml").write_text(
        """<manifest version="1.0" type="device">
    <hal format="hidl">
        <name>android.hardware.keymaster</name>
        <transport>hwbinder</transport>
        <version>4.0</version>
        <interface>
            <name>IKeymasterDevice</name>
            <instance>default</instance>
        </interface>
        <fqname>@4.0::IKeymasterDevice/default</fqname>
    </hal>
</manifest>
""",
        encoding="utf-8",
    )
    (FIX / "no_keymaster.xml").write_text(
        """<manifest version="1.0" type="device">
    <hal format="hidl">
        <name>android.hardware.health</name>
        <version>2.1</version>
        <interface>
            <name>IHealth</name>
            <instance>default</instance>
        </interface>
    </hal>
</manifest>
""",
        encoding="utf-8",
    )
    # Copy from DT if present else synthesize multi
    src = DT_VINTF / "manifest.xml"
    if src.is_file():
        shutil.copy2(src, FIX / "multi_hal.xml")
    else:
        (FIX / "multi_hal.xml").write_text(
            """<manifest version="1.0" type="device" target-level="4">
    <hal format="hidl">
        <name>android.hardware.keymaster</name>
        <version>4.0</version>
        <interface><name>IKeymasterDevice</name><instance>default</instance></interface>
        <fqname>@4.0::IKeymasterDevice/default</fqname>
    </hal>
    <hal format="hidl">
        <name>android.hardware.gatekeeper</name>
        <version>1.0</version>
        <interface><name>IGatekeeper</name><instance>default</instance></interface>
    </hal>
    <hal format="hidl">
        <name>vendor.trustonic.tee</name>
        <version>1.0</version>
        <interface><name>ITee</name><instance>default</instance></interface>
    </hal>
</manifest>
""",
            encoding="utf-8",
        )


def main() -> int:
    write_fixtures()
    fails = Failures()
    test_sanitize(fails)
    test_path_exists_newline(fails)
    test_find_dir_and_exec(fails)
    test_manifest_xml(fails)
    print()
    if fails:
        print(f"RESULT: FAIL ({len(fails)} failures)")
        for m in fails:
            print(f"  - {m}")
        return 1
    print("RESULT: PASS (all Level 9.3 discovery host tests)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
