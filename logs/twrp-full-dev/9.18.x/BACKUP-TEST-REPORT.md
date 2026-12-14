# BACKUP-TEST-REPORT — HOST

Harness: `tests/host_backup_restore_harness.sh`

| Caso | Resultado |
|---|---|
| backup boot/recovery/dtbo/vbmeta | PASS |
| recusa backup persist | PASS |
| MANIFEST escrito | PASS |
| backup selectivo | PASS |
| compressão roundtrip | PASS |

Parte restore no mesmo harness (ver RESTORE-*).  
**Backup físico dispositivo: NOT TESTED**
