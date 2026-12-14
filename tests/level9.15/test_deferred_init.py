#!/usr/bin/env python3
"""Level 9.15 — auditoria estática de deferred start / anti-corrida no tree."""
from __future__ import annotations

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RR = ROOT / "recovery/root"
TRC = RR / "init.recovery.trustonic.rc"
CTL = RR / "system/bin/tokyopro_tee_controller.sh"


class TestDeferredInit(unittest.TestCase):
    def test_no_ready_property_trigger(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIsNone(re.search(r"on\s+property:tokyopro\.persist\.ready=1", t))
        self.assertIsNone(re.search(r"on\s+property:tokyopro\.tee\.bootstrap", t))

    def test_controller_on_fs_only_path(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIn("start tokyopro_tee_controller", t)
        self.assertRegex(t, r"on\s+fs\b")
        self.assertRegex(t, r"on\s+post-fs\b")
        # no direct start of tee services from triggers
        self.assertIsNone(re.search(r"(?m)^\s*start\s+(mobicore|trustonic_tee|trustonic_keymaster)\b", t))

    def test_all_tee_services_disabled(self):
        t = TRC.read_text(encoding="utf-8")
        for svc in (
            "mobicore",
            "trustonic_tee",
            "trustonic_teeregistry",
            "trustonic_keymaster",
            "trustonic_gatekeeper",
            "hidl_memory_l91",
            "trustonic_start",
            "tokyopro_persist_mount",
        ):
            m = re.search(rf"service\s+{svc}\s+.*?(?=^service\s|\Z)", t, re.S | re.M)
            self.assertIsNotNone(m, svc)
            self.assertIn("disabled", m.group(0), svc)

    def test_dash_r_preserved(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIn("mcDriverDaemon --P1 /mnt/vendor/persist/mcRegistry", t)
        self.assertIn("-r /vendor/app/mcRegistry/020f0000000000000000000000000000.drbin", t)
        self.assertIn("-r /vendor/app/mcRegistry/05120000000000000000000000000000.drbin", t)
        self.assertNotIn("02000000.drbin", t)
        # must NOT load session-heavy extras by default
        self.assertNotIn("07050000000000000000000000003545.drbin", t)
        self.assertNotIn("05070000000000000000000000000000.drbin", t)

    def test_p1_secure_partition(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIn("--P1 /mnt/vendor/persist/mcRegistry", t)

    def test_controller_idempotent(self):
        t = CTL.read_text(encoding="utf-8")
        self.assertIn("trustonic.bootstrapped", t)
        self.assertIn("ctl.busy", t)
        self.assertIn("idempotent", t)

    def test_controller_no_sleep_as_gate(self):
        """Integer sleep 1 in init.svc polls OK; long sleep-as-sync for persist forbidden."""
        t = CTL.read_text(encoding="utf-8")
        self.assertIsNone(re.search(r"sleep\s+5", t))
        self.assertIsNone(re.search(r"sleep\s+10", t))
        self.assertIsNone(re.search(r"sleep\s+[2-9]\d+", t))
        # must not sleep before RW/authorize as a readiness substitute
        pre = t.split("bootstrap_authorized=1")[0]
        self.assertIsNone(re.search(r"(?m)^\s*sleep\s+", pre))

    def test_controller_independent_of_adb(self):
        t = CTL.read_text(encoding="utf-8")
        self.assertNotIn("adbd", t)
        self.assertNotIn("sys.usb", t)

    def test_stock_disabled_vendor_rcs(self):
        v = RR / "vendor/etc/init"
        disabled = list(v.glob("*.stock-disabled"))
        self.assertGreaterEqual(len(disabled), 4)
        live = [p.name for p in v.glob("*trustonic*.rc") if not p.name.endswith(".stock-disabled")]
        self.assertEqual(live, [])

    def test_microtrust_not_imported(self):
        for rc in (RR / "init.recovery.mt6762.rc", RR / "init.recovery.mt6765.rc"):
            t = rc.read_text(encoding="utf-8")
            self.assertNotIn("microtrust", t)
            self.assertIn("import /init.recovery.trustonic.rc", t)

    def test_direct_trustonic_start_refuses(self):
        sh = (RR / "system/bin/tokyopro_trustonic_start.sh").read_text(encoding="utf-8")
        self.assertIn('getprop tokyopro.tee.bootstrap_authorized)" != "1"', sh)

    def test_level_prop(self):
        # L9.17 supersedes 9.15.3 version tags; invariants above still apply.
        prop = (ROOT / "system.prop").read_text(encoding="utf-8")
        bc = (ROOT / "BoardConfig.mk").read_text(encoding="utf-8")
        self.assertRegex(prop, r"ro\.twrp\.tokyopro\.level=9\.\d+")
        self.assertRegex(bc, r"TW_DEVICE_VERSION := TokyoPro-level9\.")

    def test_stock_binary_paths(self):
        t = TRC.read_text(encoding="utf-8")
        self.assertIn("vendor.trustonic.tee@1.0-service", t)
        self.assertNotIn("tee@1.1-service", t)
        self.assertIn("android.hardware.gatekeeper@1.0-service", t)
        self.assertNotIn("gatekeeper@1.0-service.trustonic", t)
        self.assertIn("/system/bin/hw/android.hidl.allocator@1.0-service", t)


if __name__ == "__main__":
    unittest.main(verbosity=2)
