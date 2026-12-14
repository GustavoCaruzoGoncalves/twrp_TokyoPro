# Level 9.12 — Persist gate

## Causa do gate L9.6 (18432)

| Item | Valor |
|------|-------|
| Origem | Inspeção RO L9.5 no serial `EYDYTOAQAYLROBWO` (`Store_1.tf` = 18432, hash `d63acfae…`) |
| Código | `EXPECT_STORE_BYTES=18432` em `tokyopro_persist_mount.sh` |
| Intenção | Fingerprint do “original stock” pré-boot Android |
| Falha | Stock reescreveu Store → **4096 / SFS4**; gate → `ready=0` → Trustonic nem arranca |

## Fluxo L9.12

```
early-fs mkdir mountpoint
    → on fs/post-fs: tokyopro_persist_mount.sh
        → mount ext4 RO mmcblk0p22
        → auth == 152
        → store size ∈ [4096,65536] ∧ %512==0
        → magic SFS4 (diagnóstico)
        → persist.available=1, persist.ready=1
        → tee.daemon/swd/km = 0
    → property ready=1 → tokyopro_trustonic_start.sh
        → start mobicore/tee/… (sem escrita persist)
        → tee.daemon=1 se init.svc.mobicore running
        → tee.swd=0 tee.km=0 (não reivindicados)
```

## Propriedades

| Prop | Significado |
|------|-------------|
| `tokyopro.persist.available` | RO físico + ficheiros + auth + SFS4 diag |
| `tokyopro.persist.ready` | elegível para **tentar** bootstrap (≠ TEE válido) |
| `tokyopro.persist.store_magic` | `SFS4` / `none` |
| `tokyopro.persist.store_struct` | `diag_sfs4_magic` / `empty` / `truncated` / `unknown_magic` / … |
| `tokyopro.tee.daemon` | processo `mobicore` running |
| `tokyopro.tee.swd` | Secure World ready — **só futuro com prova** |
| `tokyopro.tee.km` | Keymaster ready — **só futuro com prova** |

## O que NÃO faz

- Aceitar vazio / magic desconhecido / tmpfs / RW  
- Declarar SFS “válido”  
- Escrever persist / `mcRegistry store` / RPMB  
