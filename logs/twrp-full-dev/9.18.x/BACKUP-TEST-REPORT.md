# BACKUP-TEST-REPORT — HOST

Harness: `tests/host_backup_restore_harness.sh`

| Caso | Result |
|---|---|
| backup boot/recovery/dtbo/vbmeta | PASS |
| recusa backup persist | PASS |
| MANIFEST escrito | PASS |
| backup selectivo | PASS |
| roundtrip compression | PASS |

Parte restore no mesmo harness (ver RESTORE-*).  
* * Physical backup device: NOT TESTED**
