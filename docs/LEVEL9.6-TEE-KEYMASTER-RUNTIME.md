# Level 9.6 — TEE / Keymaster / RPMB / FBE runtime

## MCP / TEE (boot automático L9.6)

| Observação | Valor |
|------------|-------|
| Daemon conectado na 1ª fase | sim (`admin_open` TGID 568) |
| MCP **res 32** | **não observado** |
| MCP **res 8** | **não observado** |
| MCP **res 4** | **não observado** |
| Sintoma | `wait_mcp_notification` 10…50s → timeout **-62** |
| Estado SWd | **TEE HALTED** (`t-base-MTK-A64-Android-410a-V107-…`) |
| fault / uuid | `faultRec.cause=2`; uuid ≈ `07050501…00000020` |
| Após HALT | `mcp_cmd` invalid response / sending failed; `admin_release` |

Conclusão: com persist original RO o padrão L9.5 (`DOWNGRADE_NOT_AUTHORIZED` → `NO_MORE_SESSIONS`) **não** se reproduziu; surgiu **travamento do TEE**.

## Keymaster / HIDL

| Item | Resultado |
|------|-----------|
| `keymaster_ver=4.x` | PASS (VINTF) |
| Processo KM | não iniciado |
| TA / sessão | não |
| Registro HIDL | não comprovado |
| Operação HAL | não |

## RPMB (separado)

- `rpmb_gp_open_session` → `result(11)` TIMEOUT; depois `result(15)` DAEMON_UNREACHABLE  
- Sem escrita RPMB

## FBE

`fscrypt_initialize_systemwide_keys returned fail` ×3 — esperado sem HAL operacional. Sem wipe/format.

## Nota

Não se declara TEE/KM/FBE aprovados. Persist RO + gate = sucesso independente.
