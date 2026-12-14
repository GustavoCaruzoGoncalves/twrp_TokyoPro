# Level 9.7 — RPMB

## Códigos (L9.6 com TEE a falhar)

| Código | Enum (API) | Contexto |
|--------|------------|----------|
| `result(11)` | `MC_DRV_ERR_TIMEOUT` | open session após wait MCP |
| `result(15)` | `MC_DRV_ERR_DAEMON_UNREACHABLE` | após admin_release / daemon morto |

Ordem: falha MCP / TEE HALTED **antes** dos retries RPMB com unreachable.

Trilha **separada** de Keymaster. Sem escrita/provisionamento nesta etapa.
