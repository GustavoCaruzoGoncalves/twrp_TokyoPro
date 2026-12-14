#!/usr/bin/env python3
"""Level 9.12 — testes do gate (fixtures sintéticas; sem device I/O)."""
from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))

from persist_gate_lib import (  # noqa: E402
    AUTH_BYTES,
    STORE_MAX_BYTES,
    STORE_MIN_BYTES,
    PersistMountInfo,
    StoreStruct,
    classify_store_bytes,
    classify_store_path,
    evaluate_persist_gate,
    synthetic_sfs4,
)

RO_PHYS = PersistMountInfo(
    "/dev/block/mmcblk0p22", "/mnt/vendor/persist", "ext4", "ro,seclabel,nosuid,nodev,noexec,noatime"
)
RW_PHYS = PersistMountInfo(
    "/dev/block/mmcblk0p22", "/mnt/vendor/persist", "ext4", "rw,seclabel,nosuid,nodev,noatime"
)
TMPFS = PersistMountInfo("tmpfs", "/mnt/vendor/persist", "tmpfs", "rw,seclabel")


class TestStoreFixtures(unittest.TestCase):
    def test_01_sfs4_4096(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        self.assertEqual(a.struct, StoreStruct.DIAG_SFS4_MAGIC)
        self.assertEqual(a.magic, "SFS4")
        self.assertTrue(a.ready)
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "1")
        self.assertEqual(r["tokyopro.persist.available"], "1")
        self.assertEqual(r["tokyopro.tee.swd"], "0")
        self.assertEqual(r["tokyopro.tee.km"], "0")

    def test_02_sfs4_18432_synthetic(self):
        """Fixture sintética do tamanho histórico — NÃO afirma conteúdo real do device."""
        a = classify_store_bytes(synthetic_sfs4(18432))
        self.assertEqual(a.struct, StoreStruct.DIAG_SFS4_MAGIC)
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "1")

    def test_03_absent(self):
        a = classify_store_bytes(None)
        self.assertEqual(a.struct, StoreStruct.ABSENT)
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")

    def test_04_empty(self):
        a = classify_store_bytes(b"")
        self.assertEqual(a.struct, StoreStruct.EMPTY)
        self.assertEqual(evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)["tokyopro.persist.ready"], "0")

    def test_05_truncated(self):
        a = classify_store_bytes(b"SFS4" + b"\x00" * 100)
        self.assertEqual(a.struct, StoreStruct.TRUNCATED)
        self.assertFalse(a.ready)

    def test_06_unknown_magic(self):
        data = bytearray(synthetic_sfs4(4096))
        data[0:4] = b"XXXX"
        a = classify_store_bytes(bytes(data))
        self.assertEqual(a.struct, StoreStruct.UNKNOWN_MAGIC)
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")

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
            self.assertEqual(
                evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)["tokyopro.persist.ready"],
                "0",
            )

    def test_10_read_error(self):
        a = classify_store_bytes(None, read_error=True)
        self.assertEqual(a.struct, StoreStruct.READ_ERROR)

    def test_11_tmpfs(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=TMPFS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")
        self.assertEqual(r["tokyopro.persist.store_struct"], StoreStruct.TMPFS.value)

    def test_12_physical_ro(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "1")
        self.assertEqual(r["tokyopro.persist.opts"], RO_PHYS.opts)

    def test_13_physical_rw(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=RW_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")
        self.assertEqual(r["tokyopro.persist.store_struct"], StoreStruct.UNSAFE_RW.value)

    def test_14_structural_fail_bad_align(self):
        # 4100 = in [min,max] but not 512-aligned
        data = bytearray(b"SFS4" + b"\x00" * (4100 - 4))
        a = classify_store_bytes(bytes(data))
        self.assertEqual(a.struct, StoreStruct.BAD_ALIGN)
        self.assertEqual(
            evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)["tokyopro.persist.ready"],
            "0",
        )

    def test_15_daemon_not_tee_ready(self):
        """Daemon ativo não é modelado como swd/km — props ficam 0 no evaluate."""
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.tee.daemon"], "0")
        self.assertEqual(r["tokyopro.tee.swd"], "0")
        self.assertEqual(r["tokyopro.tee.km"], "0")

    def test_16_swd_not_implied(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertNotEqual(r.get("tokyopro.tee.swd"), "1")

    def test_17_hidl_not_implied(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.tee.km"], "0")

    def test_ready_not_single_historic_size(self):
        for sz in (4096, 8192, 12288, 18432, 24576, 65536):
            a = classify_store_bytes(synthetic_sfs4(sz))
            self.assertEqual(a.struct, StoreStruct.DIAG_SFS4_MAGIC, sz)
            self.assertEqual(
                evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)["tokyopro.persist.ready"],
                "1",
                sz,
            )

    def test_magic_alone_insufficient_without_mount(self):
        a = classify_store_bytes(synthetic_sfs4(4096))
        r = evaluate_persist_gate(mount=None, store=a, auth_size=AUTH_BYTES)
        self.assertEqual(r["tokyopro.persist.ready"], "0")

    def test_size_alone_insufficient_without_magic(self):
        data = b"\x00" * 4096
        a = classify_store_bytes(data)
        self.assertEqual(a.struct, StoreStruct.UNKNOWN_MAGIC)
        self.assertEqual(
            evaluate_persist_gate(mount=RO_PHYS, store=a, auth_size=AUTH_BYTES)["tokyopro.persist.ready"],
            "0",
        )

    def test_no_write_side_effects(self):
        """Classifiers are pure — no filesystem mutation on synthetic bytes."""
        before = synthetic_sfs4(4096)
        classify_store_bytes(before)
        self.assertEqual(before, synthetic_sfs4(4096))


class TestShellConstantsMirror(unittest.TestCase):
    def test_shell_constants(self):
        sh = (ROOT / "recovery/root/system/bin/tokyopro_persist_mount.sh").read_text(encoding="utf-8")
        self.assertIn(f"STORE_MIN_BYTES={STORE_MIN_BYTES}", sh)
        self.assertIn(f"STORE_MAX_BYTES={STORE_MAX_BYTES}", sh)
        self.assertIn("EXPECT_AUTH_BYTES=152", sh)
        self.assertNotIn("EXPECT_STORE_BYTES=18432", sh)
        self.assertIn("diag_sfs4_magic", sh)
        self.assertIn("tokyopro.persist.available", sh)
        self.assertIn("tokyopro.tee.swd", sh)


class TestTrustonicBootstrapScript(unittest.TestCase):
    def test_does_not_claim_swd_km(self):
        sh = (ROOT / "recovery/root/system/bin/tokyopro_trustonic_start.sh").read_text(encoding="utf-8")
        self.assertIn("setprop tokyopro.tee.swd 0", sh)
        self.assertIn("setprop tokyopro.tee.km 0", sh)
        self.assertIn("tokyopro.persist.available", sh)
        self.assertNotRegex(sh, r"(?m)^\s*[^#]*mcRegistry store")
        self.assertNotRegex(sh, r"(?m)^\s*[^#]*\bfwrite\b")


if __name__ == "__main__":
    unittest.main(verbosity=2)
