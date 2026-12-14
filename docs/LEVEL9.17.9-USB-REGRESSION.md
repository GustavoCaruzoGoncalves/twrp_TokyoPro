# Level 9.17.9 — USB / ADB regression notes

## Por que não Disable_MTP

`TWPartitionManager::Disable_MTP()`:

- `sys.usb.config=none` → `adb`
- `kill(mtppid)`
- Host GVFS perde o device (`Couldn't find matching udev device` observado na 9.17.8 ao togglear USB)

Isso viola o requisito: ADB estável + sem reconectar cabo.

## O que a Alternativa A preserva

- `sys.usb.config` permanece `mtp,adb`
- Processo MTP (`twrpMtp` / FFS) continua
- Apenas mensagens no `mtp_write_fd` pipe
- Eventos MTP `STORE_REMOVED` / `STORE_ADDED` para o host

## Limite do host

Alguns file managers só redesenham a árvore após o evento MTP ou um refresh da janela.  
**Reconexão física do cabo não é necessária** se o gadget USB não for reconfigurado.

## Testes de regressão USB (após flash autorizado)

| Teste | Esperado |
|-------|----------|
| ADB `get-state` durante refresh | `recovery` contínuo |
| `sys.usb.config` | `mtp,adb` inalterado |
| Segundo `Refresh_MTP_Storage_After_FBE` | idempotente (`already_done=1`) |
| Transferência host↔device | PASS |
