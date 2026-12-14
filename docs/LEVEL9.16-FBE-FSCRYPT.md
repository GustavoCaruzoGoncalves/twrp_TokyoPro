# Level 9.16 — FBE / fscrypt

**Log:** `logs/level9.16/fbe/02-fbe-device.txt`

## Configuração

| Item | Valor |
|------|-------|
| `ro.crypto.state` | `encrypted` |
| `ro.crypto.type` | `file` |
| `fbe.contents` | `aes-256-xts` |
| `fbe.filenames` | `aes-256-cts:v2` |
| fstab `/data` | `f2fs` + `fileencryption=aes-256-xts:aes-256-cts:v2` |
| metadata | `md_udc` (p16) montável RO; dirs `vold`, `password_slots`, `gsi` |
| Kernel host note | device: F2FS+FS_ENCRYPTION (build TWRP) |

## Montagem

`/dev/block/mmcblk0p50` → `/data` **f2fs rw** com árvore visível (`app`, `dalvik-cache`, `media`, `unencrypted/key`, …).

## Descriptografia

| Aspecto | Resultado |
|---------|-----------|
| Reconhecimento FBE | **PASS** |
| fscrypt v2 flags | **PASS** (props + fstab) |
| Mount filesystem | **PASS** |
| Conteúdo CE legível | **FAIL** — `/data/media/0` com nomes opacos FBE; sem `/data/system/users` |
| UI / pedido de credencial | **NOT TESTED** (sem interação) |
| Camada bloqueio CE | **credencial usuário / CE unlock** (não KM ausente; KM/TA up) |

Não foi fornecida/autorizada credencial do proprietário nesta etapa.
