# Level 9.11 — Stock vs TWRP L9.6

| Componente | Android STOCK | TWRP L9.6 |
|------------|---------------|-----------|
| OS | Android 10 user | Recovery omni eng |
| Persist | **RW** `mmcblk0p22` | **RO** `mmcblk0p22` (when gate OK) |
| Trustonic | running + Kinibi KM4 | problem / gate can abort |
| Store_1.tf no disco | = post-stock RO read status: **4096** / `2ea75d5a...` | Same partition (RO) |
| authtokcont | 152 / `1b708f7b...` (SA measured only in recovery) | idem |
| Binary Daemon | MATCH | MATCH |
| `--P1` | `/mnt/vendor/persist/mcRegistry` | igual |
| `-r` | lista stock completa | lista reduzida + 0715/0717 |
| Auth path | also `/date/seller/mcRegistry` post-crypto | persist/backup |
| SELinux | enforcing | permissive |
| Gate L9.6 | n/a | ==References====External links== |

## Gate L9.6 (impacto novo)

`tokyopro_persist_mount.sh`:

```
EXPECT_STORE_BYTES=18432
… se tamanho ≠ 18432 → fail → ready≠1 → trustonic_start ABORT
```

Observed in L9.11 with already mounted persist RO: `tokyopro.persist.ready=0`, `source=unknown` — consisting with Gate failure after Store change (or props not set on this boot).

* *Consequence:** even with correct physical RO persist, the bootstrap Trustonic L9.6 **refuses** booting while the gate is stuck in 18432.

## Permissions / owner

Equal in inspections: `0600 system:system` for Store and authtok.

## Do not assume

- RW as unique** cause of the historical TEE HALTED
- That 4096 B is “valid for SWd” only because it exists (stock worked ** with** that state in the host — strong indication of validity **for stock**, not proof of SWd mounting under RO)
