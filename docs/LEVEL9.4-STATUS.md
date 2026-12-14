# TWRP Level 9.4 — status

**Date:** 2026-12-11  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
**Tamanho:** 32 MiB  
* ==References====External links==
**Flash:** **non** — device remains in Level 9.3
**Branch:** `level9.4-trustonic-autostart`

## Causa raiz corrigida

`ro.hardware=mt6762` → just `init.recovery. mt6762.rc` loads.
L9.3 imported Trustonic only in 'mt6765.rc' (never used).
L9.4 importa Trustonic no `mt6762.rc` + limpa CRLF + gate de ramdisk.

## Delivery criteria (build)

| Criteria | Estado |
|----------|--------|
| Compilation 32 MiB | OK |
| SHA-256 | OK |
| Ramdisk auditado | PASS |
| Import Trustonic no RC carregado | comprovado no artefato |
| Testes host | PASS |
| Comparison L9.3 | documentada |
| Flash | ** not performed** |

## Limitations/to-dos (next flash)

1. Provar auto-start Trustonic em device  
2. Registo HIDL + op. HAL (session ainda pode ser `res 4`)  
3. RPMB / FBE (trilhas separadas)

## Confirmation

* *No partition was recorded on this Level 9.4.** No 'fastboot flash'.
