# ADB-SIDELOAD-TEST-REPORT — HOST

Harness: `tests/host_adb_sideload_harness.sh`

| Caso | Resultado |
|---|---|
| Recepção válida + SHA-256 | PASS |
| Recepção interrompida (partial) | PASS |
| Sem ficheiro final se interrompido | PASS |
| Pacote corrompido | PASS |
| Falha de armazenamento (RO) | PASS |
| Falha extract truncado | PASS |
| Disconnect clear | PASS |
| Reconnect re-receive | PASS |
| Hand-off installer (sem flash) | PASS |
| Recusa write partição | PASS |
| Política ADB preserved | PASS |

**SUMMARY: 11/11 PASS** (HOST only)
