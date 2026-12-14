# Level 9.13 — Flash recovery-only + readback

**Data:** 2026-12-11  
**Serial:** EYDYTOAQAYLROBWO · `TECTOY_5029Y`  
**Logs:** `logs/level9.13-hardware-validation/`

## Pré-flash

| Check | Resultado |
|-------|-----------|
| Serial / modelo | OK |
| Estado | TWRP **L9.6** (sistema stock intacto; não userspace Android) |
| L9.12 SHA | `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940` MATCH |
| L9.6 rollback | `47c9bf12…bdec` MATCH |
| L9.4 alt | `e5cce19e…05b3` MATCH |
| Destino | `recovery` → `mmcblk0p4` (32 MiB) |
| Backup pré | dd RO → MATCH L9.6 |

## Flash

```
fastboot flash recovery …/LEVEL9.12-exp.img
Sending/Writing OKAY  flash_rc=0
```

**Só** `recovery`. Sem recovery2/boot/super/persist/…

## Readback

SHA `a84c7306eeb646fa5b073640416c857246162541170ce05408554cfb49b37940` → **READBACK_MATCH**

## Boot

`ro.twrp.tokyopro.level=9.12-exp` · `ro.twrp.version=3.7.1_12-TokyoPro-level9.12-exp` · ADB recovery · USB `mtp,adb` · dynamic partitions `true`

## Rollback

**Não executado** — L9.12 inicializou.
