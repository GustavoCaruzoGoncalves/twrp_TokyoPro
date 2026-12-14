# Level 9.6 — TEE / Keymaster / RPMB / FBE runtime

## MCP/TEE (auto boot L9.6)

| Remarks | Valor |
|------------|-------|
| Daemon conectado na 1ª fase | sim (`admin_open` TGID 568) |
| MCP **res 32** | **not observed** |
| MCP **res 8** | **not observed** |
| MCP **res 4** | **not observed** |
| Sintoma | `wait_mcp_notification` 10…50s → timeout **-62** |
| Estado SWd | **TEE HALTED** (`t-base-MTK-A64-Android-410a-V107-…`) |
| fault / uuid | `faultRec.cause=2`; uuid ≈ `07050501…00000020` |
| After HALT | `mcp_cmd` invalid response / sending failed; `admin_release` |

Conclusion: with original persist RO the pattern L9.5 (`DOWNGRADE NOT AUTHORIZED` → `NO MORE SESSIONS`) **did not reproduce; came up **TEE lock**.

## Keymaster / HIDL

| Item | Result |
|------|-----------|
| `keymaster_ver=4.x` | PASS (VINTF) |
| Processo KM | not started |
| TA/session | no |
| Registro HIDL | unproven |
| Operation HAL | no |

## RPMB (separado)

- `rpmb_gp_open_session` → `result(11)` TIMEOUT; depois `result(15)` DAEMON_UNREACHABLE  
- No RPMB writing

## FBE

`fscrypt_initialize_systemwide_keys returned fail` ×3 — esperado sem HAL operacional. Sem wipe/format.

## Nota

TEE/KM/FBE is not declared approved. Persist RO + gate = independent success.
