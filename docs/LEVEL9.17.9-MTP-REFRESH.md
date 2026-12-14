# Level 9.17.9 — MTP refresh (Alternativa A)

## Escolha

**Remove + Add** do storage já registrado via pipe MTP (`MTP_MESSAGE_REMOVE_STORAGE` / `MTP_MESSAGE_ADD_STORAGE`).

Não usar Alternativa B (`Disable_MTP`/`Enable_MTP`): `Disable_MTP` faz `sys.usb.config=adb`, mata o processo MTP e derruba a sessão host.

## APIs TWRP 12.1 usadas

| API | Arquivo |
|-----|---------|
| `Add_Remove_MTP_Storage(Part, REMOVE/ADD)` | `partitionmanager.cpp` |
| `mtppipe_thread` → `remove_storage` / `addStorage` | `mtp/ffs/mtp_MtpServer.cpp` |
| `MtpServer::sendStoreRemoved` / `sendStoreAdded` | `mtp/ffs/MtpServer.cpp` |
| `MtpStorage::createDB()` | rescan do path |

## Função nova

`TWPartitionManager::Refresh_MTP_Storage_After_FBE()`

Gates:

1. `tokyopro.fbe.ce=1` e `tokyopro.fbe.sdcard=1`
2. Marcadores plaintext: existência de `DCIM` / `Android` / `Download` sob `/data/media/0` ou `/sdcard` (sem logar nomes de usuário)
3. `mtppid` e `mtp_write_fd` válidos; senão `tokyopro.mtp.refresh_pending=1`
4. Idempotência: `tokyopro.mtp.refreshed=1` → no-op sucesso

## Logs

`MTP_REFRESH_START` → `MTP_REFRESH_CE_CONFIRMED` → `MTP_STORAGE_REMOVE` → `MTP_STORAGE_ADD` → `MTP_REFRESH_COMPLETE`  
Falhas: `MTP_REFRESH_FAILED reason=…`

## Race Add_All vs refresh

Em `mtp_MtpServer.cpp`, ADD com storage ID já existente faz `remove_storage` antes do novo `addStorage` (evita storages duplicados).
