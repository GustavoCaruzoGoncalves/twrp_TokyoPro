# ADB-SIDELOAD-TEST-REPORT — HOST

Harness: `tests/host_adb_sideload_harness.sh`

| Caso | Result |
|---|---|
| Acceptance valid + SHA-256 | PASS |
| Reception interrupted (partial) | PASS |
| No end file if interrupted | PASS |
| Pacote corrompido | PASS |
| Falha de armazenamento (RO) | PASS |
| Falha extract truncado | PASS |
| Disconnect clear | PASS |
| Reconnect re-receive | PASS |
| Hand-off installer (sem flash) | PASS |
| Refuse write partition | PASS |
| ADB policy preserved | PASS |

**SUMMARY: 11/11 PASS** (HOST only)
