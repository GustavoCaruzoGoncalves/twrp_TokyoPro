# Level 9.4 — HAL Keymaster validation (limits)

## What L9.3 has proven in device

- VINTF → `Found version 4.0` → `keymaster ver=4.x` (without force).
- Script manual sobe allocator → mobicore → tee → registry → KM → GK.  
- Banner TA `teeKeyMaster4`; depois **`open session res 4`**.  
- `lshal` **ausente** no recovery.

## O que L9.4 prepara (sem flash)

- Import Trustonic on RC **really loaded**(`mt6762`) → auto-start must register the service.
- Discovery KM L9.3 intact in recovery binary.
- ** No** declares functional HAL: lack of post-flash evidence of:
  1. `init.svc` / processes on boot without manual script
  2. HIDL record (without `lshal`: investigate `hwservicemanager` dump / minimum client)
  3. non-destructive HAL operation successfully
  4. TEE session 

## Ferramentas HIDL no recovery

| Ferramenta | Estado |
|------------|--------|
| `lshal` | not packaged |
| `dumpsys hwservicemanager` | limitado / vazio em L9.3 |
| fd `/dev/hwbinder` no processo KM | observado (≠ registo comprovado) |

You don't invent registration from banner TA.

## RPMB / FBE

Separated. RO only/no wipe. FBE only after proven HAL in runtime (next flash authorization).
