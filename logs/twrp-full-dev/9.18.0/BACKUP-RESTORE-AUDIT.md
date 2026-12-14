# BACKUP-RESTORE-AUDIT — 9.18.0 (HOST)

## Estado

| Item | Evaluation |
|---|---|
| Motor TWRP backup/restore | Presente (PARTIAL) |
| Boot/recovery/dtbo/vbmeta | `backup=1` / `flashimg=1` no fstab |
| system/vendor/product/odm | logical super — backup TWRP standard (risco/complexidade) |
| userdata | Montable unencrypted on baseline; possible media backup, **not**validated HW |
| Persist | RO — not** backup/write in this policy |
| Hash/verify | TWRP digests available; not exercised TokyoPro 9.17. x |
| Uncompatible return | Sem gate TokyoPro extra ainda |

## Recommended protections (future 9,18.1)

1. Recusar restore de imagem com size ≠ partition size.  
2. Recusar gravar em persist/nvdata/nvram sem auth.  
3. Explicit warning if `tokyopro.crypto.state
4. Do not restore stock recovery without confirmation (already outside normal IU).

## This phase

**No** Backup/restore executed on the device.
Classification: **PARTIAL** (generic code) / **NOT VALIDATED HW**.
