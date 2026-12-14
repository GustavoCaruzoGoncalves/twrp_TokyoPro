# MTP-IMPLEMENTATION-CHANGES — 9.18.0

| Ficheiro | Mudança |
|---|---|
| `mtp/ffs/mtp_MtpServer.cpp` | `wait_mtp_reconnect_settle()`; loop pós-`run()` usa settle em vez de wait-ready imediato |
| `MtpDevHandle.cpp` | **inalterado** (reuse fd 9.17.13) |
| `MtpServer.cpp` run/rebuild | **inalterado** (close-before-reopen) |

Regressão exclusive-open: `tests/mtp_exclusive_open_regression.out` **10/10 PASS**.  
Reconnect sim: `tests/mtp_reconnect_sim.out` **10/10 PASS**.
