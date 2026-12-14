# Level 9.7 — TEE HALTED

## Definition in this implementation (GUD 410)

Source: `MobiCoreDriver/nq.c` → `nq dump status()`; `mci/mcifc. h`:

> `MC_STATUS_HALT` — *MobiCore kernel halted due to an unrecoverable exception.*

Fluxo L9.6:

1. `wait mcp notification` fails after 10s×5 (`mcp.c`, `-ETIME`).
2. `nq_signal_tee_hung()`.
3. `nq handle tee crash()` → `nq dump status()` prints **`TEE HALTED`** and reads `fc info` (haltCode, faultRec, uuid...).

It is not a userspace cosmetic “flag”: the NWd query extended SWd status after detecting hung on the MCP channel.

## Dump L9.6 (summary)

| Campo | Valor | Leitura |
|-------|-------|---------|
| flags | `0x80000301` | bit de halt/crash tipicamente set |
| haltCode / haltIp | 0 / 0 | caminho via faultRec |
| faultRec.cause | `0x2` | fault |
| arch.dfsr | `0x92000047` | date abort (ESR type syndrome) |
| arch.dfar | `0x10` | VA ~NULL+0x10 |
| mcExcep.uuid | `07050501…0020` | family driver `0705* ` |

## Sequence

`admin open` → SWd `Mounting partition 1...` → MCP silence 50s → TEE HALTED → daemon SIGALRM → rest loop.

Secure World is still operational after the dump.
