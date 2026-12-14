# Level 9.17.9 — Hardware validation

**Date:** 2026-12-13  
**Serial:** EYDYTOAQAYLROBWO  
**Image:** `builds/experimental/twrp-TokyoPro-LEVEL9.17.9-exp.img`  
**SHA-256:** `6810c1203d3cd3825b32b6025408075a02fefdd2397c6d644d151939b491200d`  
**Flash:** LK `tp_flash_and_recovery`  
**Evidence:** `logs/level9.17.9-hardware/`

## Result: PASS (MTP refresh)

| Check | Result |
|-------|--------|
| Boot recovery / GUI | PASS (`ro.twrp.version` = `3.7.1_12-TokyoPro-level9.17.9-exp`) |
| ADB | PASS (continuous) |
| SELinux | Permissive |
| tee.daemon / swd / km | 1 / 1 / 1 |
| FBE DE / CE / sdcard | 1 / 1 / 1 |
| `/sdcard` adb plaintext | PASS (DCIM, Download, …) |
| STH2 Store_1.tf | PASS (22528 B, Partition 1 mounted) |
| Early host MTP | nomes cifrados (`D4cVSqic…`) — esperado |
| `MTP_REFRESH_COMPLETE` | PASS (~18s; REMOVE+ADD id 65537) |
| Host MTP post-refresh **No plugin** | PASS (Alarms, DCIM, Download, Pictures, …) |
| `sys.usb.config` | `mtp,adb` inalterado |
| Transfer host→device (GVFS) | PASS |
| Transfer device→host (GVFS) | PASS |
| 2º ciclo refresh | `tokyopro.mtp.refreshed=1` (idempotente) |

### Cosmetic note

`system. prop` / init still brought `ro.twrp.tokyopro.level=9.17.8-exp` in this image; `TW DEVICE VERSION` / `ro.twrp.version` were already 9.17.9. Source props fixed to 9.17.9 (next rebuild). Runtime aligned on the test.

### Timeline (even boot, without disconnecting cable)

1. MTP index early → host sees ciphertext
2. HIDL CE unlock + sdcard bind  
3. `MTP_STORAGE_REMOVE` → `MTP_STORAGE_ADD` → `MTP_REFRESH_COMPLETE`  
4. Host lista nomes reais  

