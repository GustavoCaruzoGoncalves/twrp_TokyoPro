# Level 9.16 — Trustonic / Secure World

**Baseline Store (precycles):** `fa35c16d...e24e7` · 18432 · SFS4 · auth `1b708f7b...2630`
**Cmdline:** `--P1 /mnt/vendor/persist/mcRegistry -r 020f -r 0512` (inalterado vs 9.15.3)

## Evidence for boot

1. `admin_open` (~4,5s)
2. `Mounting partition 1` (1ª tentativa falha / “corrupted”)
3. `Partition 1 successfully formatted` (~4,7s)
4. KM TA + GK TA sobem
5. RPMB `mc_ret=0` (~6,9s)
6. Props: `tee.daemon=1` `tee.swd=1` `tee.km=1`

## Communication

| Item | Result |
|------|-----------|
| Daemon↔driver | **PASS** (`admin_open`) |
| Post-fix MCP sessions | **PASS** (res4=0) |
| TAs KM/GK | **PASS** (banners tee_log) |
| Persistence partition 1 | **FAIL** (reformat all boot) |
| HALTED | **PASS** (ausente) |

## Typical Timeline

See `logs/level9.16/stability/boot-*.txt`.
