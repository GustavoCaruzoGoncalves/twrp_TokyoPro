# Level 9.13 — Flash recovery-only + readback

**Date:** 2026-12-11  
**Serial:** EYDYTOAQAYLROBWO · `TECTOY_5029Y`  
**Logs:** `logs/level9.13-hardware-validation/`

## Pre-flash

| Check | Result |
|-------|-----------|
| Serial / modelo | OK |
| Estado | TWRP **L9.6** (stock system intact; no Android userspace) |
| L9.12 SHA | `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940` MATCH |
| L9.6 rollback | `47c9bf12…bdec` MATCH |
| L9.4 alt | `e5cce19e…05b3` MATCH |
| Destination | `recovery` → `mmcblk0p4` (32 MiB) |
| Pre backup | dd RO → MATCH L9.6 |

## Flash

```
fastboot flash recovery …/LEVEL9.12-exp.img
Sending/Writing OKAY  flash_rc=0
```

**Just**`recovery'. No recovery2/boot/super/persist/...

## Readback

SHA `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940` → **READBACK_MATCH**

## Boot

`ro.twrp.tokyopro.level=9.12-exp` · `ro.twrp.version=3.7.1_12-TokyoPro-level9.12-exp` · ADB recovery · USB `mtp,adb` · dynamic partitions `true`

## Rollback

**Not executed** — L9.12 initialized.
