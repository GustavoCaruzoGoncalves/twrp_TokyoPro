#!/usr/bin/env python3
"""Level 9.15 — testes do gate RW + autorização deferred (fixtures; sem device I/O)."""
from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))

from persist_rw_gate_lib import (  # noqa: E402
    AUTH_BYTES,
    STORE_MAX_BYTES,
    STORE_MIN_BYTES,
    PersistMountInfo,
    StoreStruct,
    classify_store_bytes,
    classify_store_path,
    evaluate_persist_rw_gate,
    may_start_trustonic,
    synthetic_sfs4,
)

RO_PHYS = PersistMountInfo(
    "/dev/block/mmcblk0p22", "/mnt/vendor/persist", "ext4", "ro,seclabel,nosuid,nodev,noatime"
)
RW_PHYS = PersistMountInfo(
    "/dev/block/mmcblk0p22", "/mnt/vendor/persist", "ext4", "rw,seclabel,nosuid,nodev,noatime"
)
TMPFS = PersistMountInfo("tmpfs", "/mnt/vendor/persist", "tmpfs", "rw,seclabel")
WRONG_PART = PersistMountInfo(
    "/dev/block/mmcblk0p10", "/mnt/vendor/persist", "ext4", "rw,seclabel"
)


class TestStoreFixtures(unittest.TestCase):
    def test_01_sfs4_4096_rw(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        self.assertEqual(a.struct, StoreStruct.DIAG_SFS4_MAGIC)
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "1")
        self.assertEqual(r["tokyopro.persist.rw"], "1")
        self.assertEqual(r["tokyopro.tee.bootstrap_authorized"], "1")
        self.assertTrue(may_start_trustonic(r))
        self.assertEqual(r["tokyopro.tee.swd"], "0")
        self.assertEqual(r["tokyopro.tee.km"], "0")

    def test_02_sfs4_18432_rw(self):
        a = classify_store_bytes(synthetic_sfs4(18432))
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "1")
        self.assertTrue(may_start_trustonic(r))

    def test_03_absent(self):
        a = classify_store_bytes(None)
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")
        self.assertFalse(may_start_trustonic(r))

    def test_04_empty(self):
        a = classify_store_bytes(b"")
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")

    def test_05_truncated(self):
        a = classify_store_bytes(b"SFS4" + b"\x00" * 100)
        self.assertEqual(a.struct, StoreStruct.TRUNCATED)

    def test_06_unknown_magic(self):
        data = bytearray(synthetic_sfs4(4096))
        data[0:4] = b"XXXX"
        a = classify_store_bytes(bytes(data))
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.tee.bootstrap_authorized"], "0")

    def test_07_below_min(self):
        a = classify_store_bytes(b"SFS4" + b"\x00" * (STORE_MIN_BYTES - 5))
        self.assertEqual(a.struct, StoreStruct.TRUNCATED)

    def test_08_above_max(self):
        a = classify_store_bytes(synthetic_sfs4(STORE_MAX_BYTES + STORE_MIN_BYTES))
        self.assertEqual(a.struct, StoreStruct.TOO_LARGE)

    def test_09_directory(self):
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "Store_1.tf"
            p.mkdir()
            a = classify_store_path(p)
            self.assertEqual(a.struct, StoreStruct.IS_DIR)

    def test_10_read_error(self):
        a = classify_store_bytes(None, read_error=True)
        self.assertEqual(a.struct, StoreStruct.READ_ERROR)

    def test_11_tmpfs(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=TMPFS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")
        self.assertEqual(r["tokyopro.persist.store_struct"], StoreStruct.TMPFS.value)
        self.assertFalse(may_start_trustonic(r))

    def test_12_physical_ro_refused(self):
        """L9.15: RO NÃO autoriza Trustonic (corrida L9.14)."""
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")
        self.assertEqual(r["tokyopro.persist.rw"], "0")
        self.assertEqual(r["tokyopro.tee.bootstrap_authorized"], "0")
        self.assertEqual(r["tokyopro.persist.store_struct"], StoreStruct.NOT_RW.value)
        self.assertFalse(may_start_trustonic(r))

    def test_13_physical_rw_ok(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "1")
        self.assertEqual(r["tokyopro.persist.rw"], "1")

    def test_14_wrong_partition(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=WRONG_PART, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")
        self.assertFalse(may_start_trustonic(r))

    def test_15_bad_align(self):
        data = bytearray(b"SFS4" + b"\x00" * (4100 - 4))
        a = classify_store_bytes(bytes(data))
        self.assertEqual(a.struct, StoreStruct.BAD_ALIGN)
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")

    def test_16_daemon_not_tee_ready(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.tee.daemon"], "0")
        self.assertEqual(r["tokyopro.tee.swd"], "0")
        self.assertEqual(r["tokyopro.tee.km"], "0")

    def test_17_sfs4_diag_only(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.store_struct"], StoreStruct.DIAG_SFS4_MAGIC.value)
        self.assertEqual(r["tokyopro.persist.store_diagnostic"], "1")

    def test_18_auth_wrong_size(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=100)
        self.assertEqual(r["tokyopro.tee.bootstrap_authorized"], "0")

    def test_19_no_mount(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_rw_gate(mount=None, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")

    def test_20_sizes_matrix(self):
        for sz in (4096, 8192, 12288, 18432, 24576, 65536):
            a = classify_store_bytes(synthetic_sfs4(sz))
            r = evaluate_persist_rw_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
            self.assertEqual(r["tokyopro.persist.ready"], "1", sz)


class TestShellConstantsMirror(unittest.TestCase):
    def test_controller_constants(self):
        sh = (ROOT / "recovery/root/system/bin/tokyopro_tee_controller.sh").read_text(encoding="utf-8")
        self.assertIn(f"STORE_MIN_BYTES={STORE_MIN_BYTES}", sh)
        self.assertIn(f"STORE_MAX_BYTES={STORE_MAX_BYTES}", sh)
        self.assertIn("EXPECT_AUTH_BYTES=152", sh)
        self.assertIn("diag_sfs4_magic", sh)
        self.assertIn("bootstrap_authorized", sh)
        self.assertIn("mount -t ext4 -o rw", sh)
        self.assertNotIn("EXPECT_STORE_BYTES=18432", sh)

    def test_persist_mount_rw(self):
        sh = (ROOT / "recovery/root/system/bin/tokyopro_persist_mount.sh").read_text(encoding="utf-8")
        self.assertIn("mount -t ext4 -o rw", sh)
        self.assertNotIn("ro,nosuid,nodev,noexec,noatime", sh)

    def test_trustonic_refuses_without_auth(self):
        sh = (ROOT / "recovery/root/system/bin/tokyopro_trustonic_start.sh").read_text(encoding="utf-8")
        self.assertIn("bootstrap_authorized", sh)
        self.assertIn("REFUSED", sh)
        self.assertIn("setprop tokyopro.tee.swd 0", sh)
        self.assertIn("setprop tokyopro.tee.km 0", sh)
        self.assertNotRegex(sh, r"(?m)^\s*[^#]*mcRegistry store")


if __name__ == "__main__":
    unittest.main(verbosity=2)
