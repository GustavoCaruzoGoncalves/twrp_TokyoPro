# Level 9.16 — FBE / fscrypt

**Log:** `logs/level9.16/fbe/02-fbe-device.txt`

## Settings

| Item | Valor |
|------|-------|
| `ro.crypto.state` | `encrypted` |
| `ro.crypto.type` | `file` |
| `fbe.contents` | `aes-256-xts` |
| `fbe.filenames` | `aes-256-cts:v2` |
| fstab `/data` | `f2fs` + `fileencryption=aes-256-xts:aes-256-cts:v2` |
| metadata | `md udc` (p16) mountable RO; dirs `vold`, `password slots`, `gsi` |
| Kernel host note | device: F2FS+FS_ENCRYPTION (build TWRP) |

## Assembly

`/dev/block/mmcblk0p50` → `/data` **f2fs rw** with visible tree (`app`, `dalvik-cache`, `media`, `unencrypted/key`, ...).

## Descriptografia

| Aspecto | Result |
|---------|-----------|
| Reconhecimento FBE | **PASS** |
| fscrypt v2 flags | **PASS** (props + fstab) |
| Mount filesystem | **PASS** |
| EC legible content | **FAIL** — `/data/media/0` com nomes opacos FBE; sem `/data/system/users` |
| UI / pedido de credencial | **NOT TESTED** (no interaction) |
| Camada bloqueio CE | **Credential user / CE unlock** (not missing KM; KM/TA up) |

It was not provided/authorized owner's credentials at this stage.
