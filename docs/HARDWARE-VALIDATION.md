# HARDWARE VALIDATION — TokyoPro TWRP

Required distinction: **HW** = device; **HOST** = build/test machine (offline).

## Consolidated matrix (through 9.18.1)

| Area | Class | Where |
|------|--------|------|
| Recovery flash + SHA readback | PASS | HW 9.17.11–13, 9.18.1 |
| Boot GUI / Touch / ADB | PASS | HW |
| Persist RO | PASS | HW |
| MTP enum + H2D/D2H + hash + reconnect + exclusive-open | PASS | HW 9.17.13, 9.18.1 |
| Boot image backup | PASS | HW 9.18.1 (no restore) |
| ADB Sideload TEST-ONLY | PASS | HW 9.18.1 |
| ZIP Install (`twrp install` file) | PARTIAL | HW 9.18.1 (USB oscillation) |
| Literal crypto `UNENCRYPTED` | PARTIAL | HW 9.18.1 → `DETECTION_ERROR` |
| FBE unlock | NOT SUPPORTED | policy + HW |
| Physical restore | NOT TESTED | forbidden in sessions |
| Android 17 GSI boot | NOT SUPPORTED | HOST analysis |
| Crypto/MTP regression sims | PASS | HOST |
| ZIP/sideload/backup harnesses | PASS | HOST |
| Stock rollback + Magisk + Trustonic + TEE=0 | PASS | HW |
| `POST-9.18.1-ROLLBACK-PIN` | PASS | HW |

Detail 9.18.1: [`HARDWARE-VALIDATION-9.18.1.md`](HARDWARE-VALIDATION-9.18.1.md)  
Baseline: [`TWRP-9.18.1-BASELINE.md`](TWRP-9.18.1-BASELINE.md)  
Hashes: [`../builds/IMMUTABLE-IMAGE-MANIFEST.md`](../builds/IMMUTABLE-IMAGE-MANIFEST.md)
EOF