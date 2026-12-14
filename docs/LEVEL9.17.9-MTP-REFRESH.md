# Level 9.17.9 — MTP refresh (Alternativa A)

## Escolha

**Remove + Add** from storage already registered via pipe MTP (`MTP MESSAGE REMOVE STORAGE` / `MTP MESSAGE ADD STORAGE`).

Do not use Alternative B (`Disable MTP`/`Enable MTP`): `Disable MTP` does `sys. usb.config=adb`, kills the MTP process and drops the host session.

## APIs TWRP 12.1 usadas

| API | File |
|-----|---------|
| `Add_Remove_MTP_Storage(Part, REMOVE/ADD)` | `partitionmanager.cpp` |
| `mtppipe_thread` → `remove_storage` / `addStorage` | `mtp/ffs/mtp_MtpServer.cpp` |
| `MtpServer::sendStoreRemoved` / `sendStoreAdded` | `mtp/ffs/MtpServer.cpp` |
| `MtpStorage::createDB()` | rescan do path |

## New function

`TWPartitionManager::Refresh_MTP_Storage_After_FBE()`

Gates:

1. `tokyopro.fbe.ce=1` e `tokyopro.fbe.sdcard=1`
2. Plaintext markers: existence of `INNM` / `Android` / `Download` under `/data/media/0` or `/sdcard` (without login user names)
3. `mtppid` and `mtp write fd` valid; otherwise `tokyopro. mtp.refresh pending=1`
4. Impotence: `tokyopro. mtp.refreshed=1` → no-op success

## Logs

`MTP_REFRESH_START` → `MTP_REFRESH_CE_CONFIRMED` → `MTP_STORAGE_REMOVE` → `MTP_STORAGE_ADD` → `MTP_REFRESH_COMPLETE`  
Falhas: `MTP_REFRESH_FAILED reason=…`

## Race Add_All vs refresh

In `mtp MtpServer.cpp`, ADD with existing storage ID does `remove storage` before the new `addStorage` (evita duplicate storages).
