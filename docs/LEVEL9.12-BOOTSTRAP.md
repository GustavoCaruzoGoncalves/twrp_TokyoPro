# Level 9.12 — Bootstrap Trustonic e `-r`

## Função comprovada de `-r`

Evidência **estática** (`mcDriverDaemon --help` / strings):

```
-r DRIVER   secure driver to load at start-up (may be repeated)
            path .drbin OU UUID
```

**Não** é o path do `Store_1.tf` (isso é `--P1`).  
Influência no mount SFS: **indireta** (drivers SWd), não comprovada como causa isolada do HALTED.

## Stock vs TWRP L9.12

| | Stock | TWRP L9.12 |
|--|-------|------------|
| Start | `trustonic.rc` class core | `tokyopro_trustonic_start` → `start mobicore` |
| `--P1` | `/mnt/vendor/persist/mcRegistry` | igual |
| `-r` | lista longa stock | **inalterada vs L9.6** (subconjunto + 0715/0717) |
| Persist | RW | RO |
| Auth env | + `/data/vendor` pós-crypto | `MC_AUTH_TOKEN_PATH` persist/backup |

L9.12 **não** altera a lista `-r` por tentativa (incerteza documentada; alinhamento stock = candidato L9.13 com auth).

## Mudanças bootstrap nesta versão

- Gate deixa de exigir 18432  
- Exige `persist.available` além de `ready`  
- Props `tee.daemon/swd/km` separadas; só `daemon` pode ir a 1  
- Sem claims de Secure World / KM  
