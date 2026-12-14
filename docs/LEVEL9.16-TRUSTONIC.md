# Level 9.16 — Trustonic / Secure World

**Baseline Store (pré-ciclos):** `fa35c16d…e24e7` · 18432 · SFS4 · auth `1b708f7b…2630`  
**Cmdline:** `--P1 /mnt/vendor/persist/mcRegistry -r 020f -r 0512` (inalterado vs 9.15.3)

## Evidência por boot

1. `admin_open` (~4,5s)
2. `Mounting partition 1` (1ª tentativa falha / “corrupted”)
3. `Partition 1 successfully formatted` (~4,7s)
4. KM TA + GK TA sobem
5. RPMB `mc_ret=0` (~6,9s)
6. Props: `tee.daemon=1` `tee.swd=1` `tee.km=1`

## Comunicação

| Item | Resultado |
|------|-----------|
| Daemon↔driver | **PASS** (`admin_open`) |
| Sessões MCP pós-fix | **PASS** (res4=0) |
| TAs KM/GK | **PASS** (banners tee_log) |
| Persistência partition 1 | **FAIL** (reformat todo boot) |
| HALTED | **PASS** (ausente) |

## Timeline típica

Ver `logs/level9.16/stability/boot-*.txt`.
