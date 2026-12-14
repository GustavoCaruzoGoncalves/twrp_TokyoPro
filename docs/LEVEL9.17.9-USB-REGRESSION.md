# Level 9.17.9 — USB / ADB regression notes

## Why not Disable MTP

`TWPartitionManager::Disable_MTP()`:

- `sys.usb.config=none` → `adb`
- `kill(mtppid)`
- Host GVFS perde o device (`Couldn't find matching udev device` observado na 9.17.8 ao togglear USB)

That violates the requirement: ADB stable + without reconnecting cable.

## O que a Alternativa A preserva

- `sys.usb.config` permanece `mtp,adb`
- Processo MTP (`twrpMtp` / FFS) continua
- Messages only in `mtp write fd` pipe
- Eventos MTP `STORE_REMOVED` / `STORE_ADDED` para o host

## Limite do host

Some file managers only redesign the tree after the MTP event or a window refresh.
* * Physical cable reconnection is not required** if the USB gadget is not reconfigured.

## USB regression tests (after authorized flash)

| Teste | Esperado |
|-------|----------|
| ADB `get-state' during refresh | 'recovery' continuous |
| `sys.usb.config` | `mtp,adb` inalterado |
| Segundo `Refresh_MTP_Storage_After_FBE` | idempotente (`already_done=1`) |
| Transfer host↔device | PASS |
