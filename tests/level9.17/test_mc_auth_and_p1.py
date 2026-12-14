#!/usr/bin/env python3
"""Level 9.17 — MC_AUTH_TOKEN_PATH + --P1 + minimal -r preserved."""
from __future__ import annotations

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TRC = ROOT / "recovery/root/init.recovery.trustonic.rc"
PROP = ROOT / "system.prop"
BC = ROOT / "BoardConfig.mk"


class TestL917AuthPersistence(unittest.TestCase):
    def test_mc_auth_token_path_setenv(self):
        t = TRC.read_text(encoding="utf-8")
        m = re.search(r"service\s+mobicore\s+.*?(?=^service\s|\Z)", t, re.S | re.M)
        self.assertIsNotNone(m)
        body = m.group(0)
        self.assertIn("setenv MC_AUTH_TOKEN_PATH /mnt/vendor/persist/backup", body)
        self.assertRegex(body, r"(?m)^\s*user\s+system\s*$")
        self.assertRegex(body, r"(?m)^\s*group\s+system\s*$")
        self.assertIn("tokyopro_mobicore_wrap.sh", body)

    def test_p1_and_minimal_r_unchanged(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIn("--P1 /mnt/vendor/persist/mcRegistry", t)
        self.assertIn("020f0000000000000000000000000000.drbin", t)
        self.assertIn("05120000000000000000000000000000.drbin", t)
        self.assertNotIn("07050000000000000000000000003545.drbin", t)
        self.assertNotIn("05070000000000000000000000000000.drbin", t)

    def test_no_persist_ready_autostart(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIsNone(re.search(r"on\s+property:tokyopro\.persist\.ready=1", t))

    def test_version_917(self):
        prop = PROP.read_text(encoding="utf-8")
        bc = BC.read_text(encoding="utf-8")
        self.assertRegex(prop, r"ro\.twrp\.tokyopro\.level=9\.17")
        self.assertRegex(bc, r"level9\.17")

    def test_controller_data_mcregistry_shim(self):
        ctl = (ROOT / "recovery/root/system/bin/tokyopro_tee_controller.sh").read_text(
            encoding="utf-8"
        )
        self.assertIn("ensure_data_vendor_mcregistry", ctl)
        self.assertIn("/data/vendor/mcRegistry", ctl)
        self.assertIn("tmpfs", ctl)
        self.assertIn("00000000.authtokcont", ctl)
        self.assertNotIn("restore_data_mount", ctl)


if __name__ == "__main__":
    unittest.main()
