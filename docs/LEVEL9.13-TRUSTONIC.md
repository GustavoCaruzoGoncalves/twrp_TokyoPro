# Level 9.13 — Trustonic bootstrap (hardware)

## Props operacionais

| Prop | Valor | Nota |
|------|------:|------|
| `tokyopro.tee.bootstrap` | 1 | script concluiu starts |
| `tokyopro.tee.daemon` | 1 | `init.svc.mobicore=running` |
| `tokyopro.tee.swd` | **0** | não reivindicado |
| `tokyopro.tee.km` | **0** | não reivindicado |

## Serviços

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
| 6.73 | `admin_release` (1ª instância) |
| 9.69 | novo `admin_open` |
| 9.77 | `Mounting partition 1…` (hang) |
| 19.9–60 | `wait_mcp_notification` 10s…**50s** |
| 60.0 | **`TEE HALTED`** |

## Kinibi KM4

Serviço HIDL **processo presente**, mas **não operacional** (preso em MCP; `tee.km=0`). Sem registo útil tipo vold Kinibi.

## Persist após format attempt

Mount ainda **RO**; SHA Store **igual** → format SWd **não** escreveu no host (bloqueado por RO ou falhou antes).
