# Level 9.12 — Persist gate

## Causa do gate L9.6 (18432)

| Item | Valor |
|------|-------|
| Origin | Inspection RO L9.5 in serial `EYDYTOAQAYLROBWO` (`Store 1.tf` = 18432, hash `d63acfae...`) |
| Code | `EXPECT_STORE_BYTES=18432` em `tokyopro_persist_mount.sh` |
| Intent | Fingerprint of “original stock” pre-boot Android |
| Falha | Stock reescreveu Store → **4096 / SFS4**; gate → `ready=0` → Trustonic nem arranca |

## Fluxo L9.12

```
early-fs mkdir mountpoint
    → on fs/post-fs: tokyopro_persist_mount.sh
        → mount ext4 RO mmcblk0p22
        → auth == 152
        → store size ∈ [4096,65536] ∧ %512==0
        → Magic SPS4 (diagnosis)
        → persist.available=1, persist.ready=1
        → tee.daemon/swd/km = 0
    → property ready=1 → tokyopro_trustonic_start.sh
        → start mobicore/tee/… (sem escrita persist)
        → tee.daemon=1 se init.svc.mobicore running
        → tee.swd=0 tee.km=0 (not claimed)
```

## Propriedades

| Prop | Significado |
|------|-------------|
| `tokyopro.persist.available` | Physical RO + files + auth + SFS4 diag |
| `tokyopro.persist.ready` | Eligible for ** try** bootstrap ( |
| `tokyopro.persist.store_magic` | `SFS4` / `none` |
| `tokyopro.persist.store_struct` | `diag_sfs4_magic` / `empty` / `truncated` / `unknown_magic` / … |
| `tokyopro.tee.daemon` | processo `mobicore` running |
| `tokyopro.tee.swd` | Secure World ready — Only future with proof** |
| `tokyopro.tee.km` | Keymaster ready — only future with proof** |

## What DOES NOT

- Aceitar vazio / magic desconhecido / tmpfs / RW  
- Declare valid SFS
- Escrever persist / `mcRegistry store` / RPMB  
