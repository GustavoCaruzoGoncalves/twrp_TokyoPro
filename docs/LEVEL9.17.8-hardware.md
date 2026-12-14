# LEVEL 9.17.8 — Hardware validation

**Date:** 2026-12-13  
**Serial:** EYDYTOAQAYLROBWO  
**Image:** `builds/experimental/twrp-TokyoPro-LEVEL9.17.8-exp.img`  
**SHA256:** `23f59498ae31d4db65153cf3e68e8735bcbd4a610c8e28926549b05cc075074b`  
**Flash path:** LK fastboot `flash recovery` + `reboot-recovery` (via `tp_flash_and_recovery`)

## Result: PASS

| Check | Value |
|-------|-------|
| `ro.twrp.tokyopro.level` | `9.17.8-exp` |
| SELinux | `Permissive` (GUI-safe; no forced enforcing) |
| `tokyopro.tee.daemon` | 1 |
| `tokyopro.tee.swd` | 1 |
| `tokyopro.tee.km` | 1 |
| `tokyopro.fbe.de` | 1 |
| `tokyopro.fbe.ce` | 1 |
| persist mcRegistry | 1 |
| `/sdcard` | lists media (DCIM, Download, Pictures, TWRP, …) |
| STH2 | Partition 1 successfully mounted; Store_1.tf 22528 B |
| keystore2 | not running (stub disable) |
| keymaster | `android.hardware.keymaster@4.0-service.trustonic` up |

## Notes

- 9.17.7 (enforcing) remains **do not flash** — display brick.
- 9.17.6 baseline image preserved on disk for BROM/LK restore if needed.
- Evidence: `logs/level9.17.8-hardware/postflash-health.txt`

