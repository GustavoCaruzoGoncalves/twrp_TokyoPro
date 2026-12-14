# MTP-IMPLEMENTATION-CHANGES — 9.18.0

| File | Change |
|---|---|
| `mtp/ffs/mtp_MtpServer.cpp` | `wait mtp reconnect sett()`; loop post-run()` uses settle instead of immediate wait-ready |
| `MtpDevHandle.cpp` | **inalterado** (reuse fd 9.17.13) |
| `MtpServer.cpp` run/rebuild | **inalterado** (close-before-reopen) |

Exclusive-open return: `tests/mtp exclusive open regression. out**10/10 PASS**.
Reconnect sim: `tests/mtp_reconnect_sim.out` **10/10 PASS**.
