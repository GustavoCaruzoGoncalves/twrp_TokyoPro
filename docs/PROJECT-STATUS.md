# FINAL PROJECT STATUS — TWRP TokyoPro

**Status:** **9.18.x FROZEN**  
**Freeze date:** 2026-12-14  
**Device:** TECTOY ON TokyoPro 5029Y / MT6765 / k62v1_64_bsp  
**Stock firmware on device:** v4FBP-0  
**Recovery on device:** stock (`b3d2457f…`)

---

## Latest TWRP candidate

| Field | Value |
|-------|-------|
| File | `9.18.x/builds/TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img` (local) |
| SHA-256 | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| Size | 33554432 |
| Base | TWRP 3.7.1_12 |
| Runtime version | `3.7.1_12-TokyoPro-level9.18.1-FULL-DEV` |
| Residual flash auth | **NO** — experimental image; device returned to stock |

---

## Hardware session 9.18.1 (summary)

| Item | Result |
|------|--------|
| Flash + readback | PASS |
| Boot / GUI / Touch / ADB | PASS |
| Persist RO | PASS |
| MTP (enum, xfer, hash, reconnect, exclusive-open) | PASS |
| Boot image backup | PASS (no restore) |
| ADB Sideload TEST-ONLY | PASS |
| ZIP Install (file) | PARTIAL |
| Crypto | PARTIAL (`DETECTION_ERROR`) |
| Stock rollback | PASS |
| Android / Magisk 28.1 / Trustonic / TEE=0 | PASS |
| `POST-9.18.1-ROLLBACK-PIN` | **PASS** |

Detailed report: `logs/twrp-full-dev/9.18.1/DEVICE-TEST-REPORT.md` (and `docs/HARDWARE-VALIDATION-9.18.1.md`)

---

## Frozen timeline (do not modify)

| Level | SHA-256 | Note |
|-------|---------|------|
| 9.17.11 | `ce428b9179bcf8b4e481fd31b8688dd7f5ea740e4c915bfe9796816dd606c024` | RO-inspect |
| 9.17.12 | `e75a2744002e59716faba8d79f29d3cc7b2b0a3d057bd559941db9fd5082c5e6` | RO-mtp (EBUSY) |
| 9.17.13 | `a21cfd968d262cf3145991ef1de28f6252337d8b9e2b1d95f3751134822a7203` | MTP-FULL-PASS |
| 9.18.0 | `fab6f91e9a861eb7294053b4a4085a96af25707a44f5c4e4d261ddfe0340410b` | crypto honesty + MTP polish (HOST) |
| 9.18.1 | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` | backup/ZIP/sideload HW |
| Stock recovery | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` | v4FBP-0 — **installed** |

---

## Device protection state

Confirmed at freeze (read-only):

- `boot_completed=1`, model `TECTOY_5029Y`, incremental `v4FBP-0`
- Stock recovery hash `b3d2457f…`
- Magisk 28.1 + `tokyopro_tee_fix`
- Mobicore / Trustonic KM / Gatekeeper / TEE — PASS; TEE HALTED = 0
- Post-rollback PIN: **PASS**

**Do not flash, wipe, format, or restore without new explicit authorization.**

---

## Project priority after TWRP

1. Kernel 4.19  
2. Custom ROM TokyoPro  

TWRP stays **frozen recovery/install infrastructure**.  
Do not mix kernel/ROM changes into this tree without documented technical need.

---

## Do not do automatically

- Do not start 9.18.2 / 9.19.0  
- Do not “fix” FBE / crypto / ZIP / GSI without an explicit request  
- Do not overwrite immutable images or reports  
EOF

