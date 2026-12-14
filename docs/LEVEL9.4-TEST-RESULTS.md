# Level 9.4 — test results (host; no flash)

**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
**32 MiB** · `TokyoPro-level9.4-exp`

## Pre-build

| Suite | Result |
|-------|-----------|
| `audit_ramdisk_rc.py --tree` | PASS |
| L9.3 discovery host tests | PASS |

## Post-build

| Suite | Result |
|-------|-----------|
| `audit_ramdisk_rc.py --image L9.4` | PASS |
| `audit_ramdisk_rc.py --image L9.3` | FAIL (esperado: CRLF + mt6762 sem Trustonic) |

## Device

**Not executed** — unauthorised flash. The device remains at L9.3.

## Preservation

| Level | SHA-256 |
|-------|---------|
| 9-prep | `5531b619…d65f` |
| 9.2 | `6975c5cf…76d1` |
| 9.3 | `be55f106…aeb2` |
| 9.4 | `e5cce19e…05b3` |
