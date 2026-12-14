# Level 9.17.9 — INDEX

## Objective

Fix MTP that exported encrypted FBE names (`D4cVSqic...`) after the unlock CE of 9.17.8, **without**reconnect USB without Disable/Enable MTP that drops ADB, and without Trustonic/FBE/GUI regression.

## Baseline

| Item | Valor |
|------|-------|
| Installed (until authorized flash) | **9.17.8-exp** `23f59498…` |
| Segura | **9.17.6-exp** `25a78185…` |
| Proibida | **9.17.7-exp** `f74de7df…` (brick enforcing) |
| This build | **9.17.9-exp** (experimental; **not flashed** in this task) |

## Documentos

| Doc | Tema |
|------|------|
| [MTP-ROOT-CAUSE](LEVEL9.17.9-MTP-ROOT-CAUSE.md) | Causes root and evidence 917.8 |
| [MTP-REFRESH](LEVEL9.17.9-MTP-REFRESH.md) | Alternativa A: Remove+Add |
| [FBE-INTEGRATION](LEVEL9.17.9-FBE-INTEGRATION.md) | Hooks post `tokyopro.fbe.ce/sdcard` |
| [USB-REGRESSION](LEVEL9.17.9-USB-REGRESSION.md) | Why not Disable MTP |
| [HARDWARE-VALIDATION](LEVEL9.17.9-HARDWARE-VALIDATION.md) | Matrix (host NOT TESTED to flash) |

## Restrictions

No flash · no wipe · no RPMB · 9.17.6/7/8 preserved · SELinux permissive recovery.

## Changelog (summary)

- `Refresh_MTP_Storage_After_FBE()` em `partitionmanager.cpp`
- Hooks in `twrp.cpp` after HIDL unlock and after `Enable MTP` (pending)
- ADD idempotente em `mtp_MtpServer.cpp` (replace same storage ID)
- `TW_DEVICE_VERSION := TokyoPro-level9.17.9-exp`
