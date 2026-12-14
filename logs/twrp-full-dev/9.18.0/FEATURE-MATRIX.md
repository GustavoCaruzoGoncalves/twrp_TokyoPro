# FEATURE-MATRIX — 9.18.0-FULL-DEV

Referência HW: **9.17.13**. Itens novos = offline apenas.

| Funcionalidade | Estado 9.18.0 | HW? | Notas |
|---|---|---|---|
| GUI / Touch / ADB | PASS (ref 9.17.13) | Sim (ref) | Sem alteração UI core |
| MTP exclusive-open | PASS (código+sim) | Ref 9.17.13 | Preservado |
| MTP reconnect settle | PARTIAL | Não | Offline PASS; HW pendente |
| Persist RO | PASS | Sim (ref) | fstab RO |
| Detecção crypto honesta | PASS (offline) | Não | Máquina de estados + fstab LIVE |
| Prompt senha crypto | NOT SUPPORTED | — | Correto se UNENCRYPTED |
| FBE unlock | NOT SUPPORTED | — | Stub REFUSED |
| Backup/Restore | PARTIAL | Não | Auditoria only |
| ZIP / Sideload | PARTIAL | Não | Auditoria only |
| Format/Wipe | NOT SUPPORTED (política) | — | Bloqueado |

## Regressão offline vs 9.17.13

| Check | Resultado |
|---|---|
| Strings `reusing fd` | PASS |
| Persist RO no ramdisk | PASS |
| Exclusive-open sim | PASS |
| Crypto sim | PASS |
| Build 32 MiB | PASS |
