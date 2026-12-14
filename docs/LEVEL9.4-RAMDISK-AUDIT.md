# Level 9.4 — auditoria do ramdisk

## Ferramenta

`tests/level9.4/audit_ramdisk_rc.py`

| Modo | Uso |
|------|-----|
| `--tree recovery/root` | pré-build |
| `--image LEVEL9.4-exp.img` | pós-build (obrigatório) |

## L9.3 empacotado (referência negativa)

10 ficheiros com CR, incluindo:
- `init.recovery.mt6762.rc` (19)
- `init.recovery.mt6765.rc` (26) — import Trustonic morto + CRLF
- `smartlog` / `usb` / `ueventd` / scripts diag

Gate: **FAIL**.

## L9.4 empacotado

| Check | Resultado |
|-------|-----------|
| CRLF/BOM | PASS (0) |
| `ro.hardware=mt6762` | PASS |
| `mt6762.rc` → Trustonic | PASS |
| Imports resolvem | PASS |
| service + start | PASS |
| script starter | PASS |
| VINTF KM 4.0 | PASS |
| sem `keymaster_ver=` forçado | PASS |
| fstab FBE vs L9.3 | PASS |
| comparação import mt6762 | L9.3 só smartlog; L9.4 + trustonic |

Caminhos analisados: todos `*.rc` / `*.sh` / `prop.default` sob o root do ramdisk desempacotado.
