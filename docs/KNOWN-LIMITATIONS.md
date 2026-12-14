# KNOWN LIMITATIONS — TWRP TokyoPro (frozen 9.18.x)

## NOT SUPPORTED

| Item | Reason |
|------|--------|
| FBE unlock / CE decrypt | Unencrypted baseline; `tokyopro_fbe_unlock` REFUSED; Android PIN ≠ CE |
| Google Android 17 ARM64+GMS GSI boot | Vendor API 29; system.img 3.72 GiB > system logical ~2.33 GiB; HAL/RIL/SELinux risk |
| `fastboot boot` recovery | Not used in the validated flow (ADB+`dd` to `mmcblk0p4`) |
| Restore of persist / RPMB / Store_1.tf / tee / lk / nvram | Absolute security policy |
| Treating GSI ZIP as a TWRP installer | Distribution with `system.img` only — no `update-binary` |

## PARTIAL

| Item | State |
|------|--------|
| Crypto detection | `DETECTION_ERROR` when props say `ro.crypto.state=encrypted` without FBE markers; data still mountable |
| ZIP Installer (Install from file) | Sideload TEST-ONLY PASS; `twrp install` oscillated USB/gadget in that session |
| Backup / Restore | Boot image backup PASS; physical restore **NOT TESTED**; `twrp backup` UI unstable on USB |
| ADB Sideload | PASS only with `TOKYOPRO-RECOVERY-TEST-ONLY.zip` — **not** a production ROM |
| Trustonic in recovery | Preserved on Android; recovery has documented limits (no FBE unlock; opt-in blobs) |

## NOT TESTED (policy / scope)

- Physical restore of any partition  
- ROM / kernel / third-party ZIP install  
- Wipe / Format Data / FBE conversion  
- Sideload of a production package  

## Stable PASS (do not reopen without regression)

- GUI, Touch, ADB, MTP (9.17.13 + 9.18.1)  
- Persist RO in recovery  
- Stock rollback + PIN  
- MTP exclusive-open (`reusing fd`)  

Do not try to resolve these automatically.
EOF

