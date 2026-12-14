# TWRP Level 9.4 — status

**Data:** 2026-12-11  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
**Tamanho:** 32 MiB  
**Versão:** `3.7.1_12-TokyoPro-level9.4-exp`  
**Flash:** **não** — dispositivo permanece em Level 9.3  
**Branch:** `level9.4-trustonic-autostart`

## Causa raiz corrigida

`ro.hardware=mt6762` → só `init.recovery.mt6762.rc` carrega.  
L9.3 importava Trustonic só em `mt6765.rc` (nunca usado).  
L9.4 importa Trustonic no `mt6762.rc` + limpa CRLF + gate de ramdisk.

## Critérios de entrega (build)

| Critério | Estado |
|----------|--------|
| Compilação 32 MiB | OK |
| SHA-256 | OK |
| Ramdisk auditado | PASS |
| Import Trustonic no RC carregado | comprovado no artefato |
| Testes host | PASS |
| Comparação L9.3 | documentada |
| Flash | **não realizado** |

## Limitações / pendências (próximo flash)

1. Provar auto-start Trustonic em device  
2. Registo HIDL + op. HAL (session ainda pode ser `res 4`)  
3. RPMB / FBE (trilhas separadas)

## Confirmação

**Nenhuma partição foi gravada neste Level 9.4.** Sem `fastboot flash`.
