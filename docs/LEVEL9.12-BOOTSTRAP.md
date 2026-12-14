# Level 9.12 — Bootstrap Trustonic e `-r`

## Proven function of `-r`

Evidence**static** (`mcDriverDaemon --help` / strings):

```
-r DRIVER   secure driver to load at start-up (may be repeated)
            path .drbin OU UUID
```

** No** is the path of `Store 1. tf` (this is `--P1`).
Influence on the SPS mount: **indirect**(SWd drives), not proven as an isolated cause of HALTED.

## Stock vs TWRP L9.12

| | Stock | TWRP L9.12 |
|--|-------|------------|
| Start | `trustonic.rc` class core | `tokyopro_trustonic_start` → `start mobicore` |
| `--P1` | `/mnt/vendor/persist/mcRegistry` | igual |
| `-r` | lista longa stock | **inalterada vs L9.6** (subconjunto + 0715/0717) |
| Persist | RW | RO |
| Auth env | + `/date/winder` post-crypto | `MC_AUTH_TOKEN_PATH` persist/backup |

L9.12 **not** changes the list `-r` by attempt (documented uncertainty; stock alignment = candidate L9.13 with auth).

## Bootstrap changes in this version

- Gate deixa de exigir 18432  
- Requires `persist.available' plus `ready`
- Props `tee.daemon/swd/km` separated; only `daemon` can go to 1
- Sem claims de Secure World / KM  
