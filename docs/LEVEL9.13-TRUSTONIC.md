# Level 9.13 — Trustonic bootstrap (hardware)

## Props operacionais

| Prop | Valor | Nota |
|------|------:|------|
| `tokyopro.tee.bootstrap` | 1 | script concluiu starts |
| `tokyopro.tee.daemon` | 1 | `init.svc.mobicore=running` |
| `tokyopro.tee.swd` | **0** | not claimed |
| `tokyopro.tee.km` | **0** | not claimed |

## Services

`mobicore`, `trustonic_tee`, `teeregistry`, `keymaster`, `gatekeeper` — iniciados.  
KM/GK/daemon ficaram em **D** `mcp_open_session` (bloqueados no MCP).

## Timeline SWd (dmesg)

| t (s) | Evento |
|------:|--------|
| 4.69 | `admin_open` daemon |
| 5.72 | `Mounting partition 1…` → **failed to mount** |
| 5.72 | MCP open session **res 32**; rpmb open fail |
| 5.73 | TA SPT2 starting (t-base 410a) |
| 5.73 | MCP **res 8** |
| 5.76 | `Mounting partition 1…` → **Partition 1 is corrupted** |
| 5.76 | **Formatting partition 1…** → **failed to format** |
| 5.76 | MCP **res 32** |
| 6.73 | `admin release` (1st instance) |
| 9.69 | novo `admin_open` |
| 9.77 | `Mounting partition 1…` (hang) |
| 19.9–60 | `wait_mcp_notification` 10s…**50s** |
| 60.0 | **`TEE HALTED`** |

## Kinibi KM4

HIDL Service ** present process**, but ** non-operational** (locked in MCP; `tee.km=0`). No useful record like vold Kinibi.

## Persist after format attempt

Mount still **RO**; SHA Store **equal** → SWd format **not written on the host (blocked by RO or failed before).
