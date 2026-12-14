# FEATURE-MATRIX — 9.18.0-FULL-DEV

Reference HW: **9.17.13**. New items = offline only.

| Funcionalidade | Estado 9.18.0 | HW? | Notas |
|---|---|---|---|
| GUI / Touch / ADB | PASS (ref 9.17.13) | Sim (ref) | No change IU core |
| MTP exclusive-open | PASS (code + yes) | Ref 9.17.13 | Preserved |
| MTP reconnect settle | PARTIAL | No, no, no. | Offline PASS; HW pending |
| Persist RO | PASS | Sim (ref) | fstab RO |
| Honest Crypto Detection | PASS (offline) | No, no, no. | Status machine + fstab LIVE |
| Prompt senha crypto | NOT SUPPORTED | — | Correto se UNENCRYPTED |
| FBE unlock | NOT SUPPORTED | — | Stub REFUSED |
| Backup/Restore | PARTIAL | No, no, no. | Auditoria only |
| ZIP / Sideload | PARTIAL | No, no, no. | Auditoria only |
| Format/Wipe | NOT SUPPORTED (policy) | — | Bloqueado |

## Offline regression vs. 9.17.13

| Check | Result |
|---|---|
| Strings `reusing fd` | PASS |
| Persist RO no ramdisk | PASS |
| Exclusive-open sim | PASS |
| Crypto sim | PASS |
| Build 32 MiB | PASS |
