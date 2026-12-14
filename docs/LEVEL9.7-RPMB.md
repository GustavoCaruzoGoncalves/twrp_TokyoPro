# Level 9.7 — RPMB

## Codes (L9.6 with TEE failing)

| Code | Enum (API) | Contexto |
|--------|------------|----------|
| `result(11)` | `MC_DRV_ERR_TIMEOUT` | open session after wait MCP |
| `result(15)` | `MC_DRV_ERR_DAEMON_UNREACHABLE` | after admin release / dead daemon |

Ordem: falha MCP / TEE HALTED **antes** dos retries RPMB com unreachable.

Keymaster's separate trail. No writing/provision at this stage.
