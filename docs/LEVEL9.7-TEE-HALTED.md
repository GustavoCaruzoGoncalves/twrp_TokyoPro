# Level 9.7 — TEE HALTED

## Definição nesta implementação (GUD 410)

Fonte: `MobiCoreDriver/nq.c` → `nq_dump_status()`; `mci/mcifc.h`:

> `MC_STATUS_HALT` — *MobiCore kernel halted due to an unrecoverable exception.*

Fluxo L9.6:

1. `wait_mcp_notification` falha após 10s×5 (`mcp.c`, `-ETIME`).
2. `nq_signal_tee_hung()`.
3. `nq_handle_tee_crash()` → `nq_dump_status()` imprime **`TEE HALTED`** e lê `fc_info` (haltCode, faultRec, uuid…).

Não é um “flag cosmético” do userspace: o NWd consulta estado estendido do SWd após detectar hung no canal MCP.

## Dump L9.6 (resumo)

| Campo | Valor | Leitura |
|-------|-------|---------|
| flags | `0x80000301` | bit de halt/crash tipicamente set |
| haltCode / haltIp | 0 / 0 | caminho via faultRec |
| faultRec.cause | `0x2` | fault |
| arch.dfsr | `0x92000047` | data abort (síndrome tipo ESR) |
| arch.dfar | `0x10` | VA ~NULL+0x10 |
| mcExcep.uuid | `07050501…0020` | família driver `0705*` |

## Sequência

`admin_open` → SWd `Mounting partition 1…` → silêncio MCP 50s → TEE HALTED → daemon SIGALRM → restart loop.

Secure World **não** continua operacional após o dump.
