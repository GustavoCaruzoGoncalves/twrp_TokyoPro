# Level 9.4 — auditoria do ramdisk

## Ferramenta

`tests/level9.4/audit_ramdisk_rc.py`

| Mode | Uso |
|------|-----|
| `--tree recovery/root` | pre-build |
| `--image LEVEL9.4-exp.img` | post-build (required) |

## L9.3 packaged (negative reference)

10 CR files including:
- `init.recovery.mt6762.rc` (19)
- `init.recovery.mt6765.rc` (26) — import Trustonic morto + CRLF
- `smartlog` / `usb` / `ueventd` / scripts diag

Gate: **FAIL**.

## L9.4 empacotado

| Check | Result |
|-------|-----------|
| CRLF/BOM | PASS (0) |
| `ro.hardware=mt6762` | PASS |
| `mt6762.rc` → Trustonic | PASS |
| Imports resolvem | PASS |
| service + start | PASS |
| script starter | PASS |
| VINTF KM 4.0 | PASS |
| without 'keymaster ver=' forced | PASS |
| fstab FBE vs L9.3 | PASS |
| import mt6762 comparison | L9.3 smartlog only; L9.4 + trustonic |

Caminhos analisados: todos `*.rc` / `*.sh` / `prop.default` sob o root do ramdisk desempacotado.
