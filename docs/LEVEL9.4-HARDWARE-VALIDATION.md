# Level 9.4 — hardware validation

**Serial:** `EYDYTOAQAYLROBWO` · **Artefato SHA:** `e5cce19e…05b3`  
**Logs:** `logs/level9.4-flash-20261211/`

## Criteria

| Criteria | Result |
|----------|-----------|
| **A. Recovery** | **OK** — `3.7.1_12-TokyoPro-level9.4-exp`, UI, `fts_ts`, ADB `mtp,adb`, mapper, fstab |
| **B. Trustonic import** | **OK** — registered service via `mt6762. rc` |
| **B. Auto-start persistente** | **PARTIAL** — starts on boot (dmesg); processes die later |
| **C. keymaster_ver** | **OK** — `4.x` natural |
| **C. HIDL + op. HAL** | ** FAILURE / unproven** — ‘open session res 4’ |
| **D. FBE** | **not rated as success** — fscrypt fail; Non-operational HAL |

## Operations carried out

1. Hash check L9.4 / rollback L9.3
2. Flash ** Exclusive** `recovery` in LK (`is-userspace: no`)
3. Readback recovery = hash artefato  
4. Smoke + Trustonic/KM/RPMB/FBE diagnosis (RO)

## Operations ** not carried out

Flash in other partitions · wipe/format · RPMB writing · rollback (unnecessary)

## Pre-flash note

User reported boot in recovery **stock**before re-installing in bootloader. Dump live pre-flash failed (without ADB in stock / without 'fetch' in LK). Rollback L9.3 validated on disk.
