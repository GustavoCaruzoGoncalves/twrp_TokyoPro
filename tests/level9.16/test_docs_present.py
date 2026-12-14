#!/usr/bin/env python3
"""L9.16 — presença de docs e SHA baseline 9.15.3."""
from pathlib import Path
import hashlib
import unittest

ROOT = Path(__file__).resolve().parents[2]
DOCS = [
    "LEVEL9.16-INDEX.md",
    "LEVEL9.16-STABILITY.md",
    "LEVEL9.16-TRUSTONIC.md",
    "LEVEL9.16-KEYMASTER.md",
    "LEVEL9.16-FBE-FSCRYPT.md",
    "LEVEL9.16-RPMB.md",
    "LEVEL9.16-RECOVERY-FUNCTIONS.md",
    "LEVEL9.16-SECURITY-AUDIT.md",
    "LEVEL9.16-NEXT-STEPS.md",
]
SHA = "1ca09d3f742d65fbe78d3e7592a035c06d1b28ed4f8d5322dd8ac1198086ed96"


class TestL916(unittest.TestCase):
    def test_docs(self):
        for name in DOCS:
            self.assertTrue((ROOT / "docs" / name).is_file(), name)

    def test_image_sha(self):
        img = ROOT / "builds/experimental/twrp-TokyoPro-LEVEL9.15.3-exp.img"
        self.assertTrue(img.is_file())
        h = hashlib.sha256(img.read_bytes()).hexdigest()
        self.assertEqual(h, SHA)

    def test_stability_log(self):
        s = (ROOT / "logs/level9.16/stability/summary.txt").read_text(encoding="utf-8")
        self.assertIn("PASS_TEE_3", s)
        self.assertIn("DONE_3_CYCLES", s)


if __name__ == "__main__":
    unittest.main(verbosity=2)
