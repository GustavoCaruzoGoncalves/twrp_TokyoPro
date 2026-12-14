# Level 9.15.1 — Hardware

**SHA-256:** `29a1b5ab9cbd19e0cea6e83f9400714c7e0f6b842945c6e7ec3aa1a74ffd9b52`  
**Logs:** `logs/level9.15/hardware/04-flash-9151.log`, `05-smoke-9151.txt`, `06-tee-9151.txt`

## Fixes vs L9.15

| Item | Antes | Depois |
|------|-------|--------|
| tee HIDL | `@1.1` (ausente) | `@1.0` **running** |
| gatekeeper | `.trustonic` (ausente) | stock path **running** |
| hidl allocator | path errado | `/system/bin/hw/…` **running** |
| controller | `busy=1` / `bootstrap=0` | `busy=0` / `bootstrap=1` / `daemon=1` |

## Stack

Todos running: allocator, mobicore, tee@1.0, teeregistry, KM, GK.  
Persist RW gate OK. Sem HALTED nesta sessão.

## Residual

STH2 ainda: `Partition 1 not found` → `failed to format partition 1` (~4,7s).  
`tee.swd=0` / `tee.km=0` — causa residual além da corrida RO / paths.
