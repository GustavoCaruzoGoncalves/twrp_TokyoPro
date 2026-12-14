# Level 9.6 — STATUS

**Versão:** `3.7.1_12-TokyoPro-level9.6-exp`  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img`  
**SHA-256:** `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec`  
**Tamanho:** 32 MiB  
**Flash:** **REALIZADO** (somente `recovery`, 2026-12-11) — ver `LEVEL9.6-FLASH-RESULTS.md`  
**Recovery no aparelho:** **Level 9.6-exp** (readback MATCH)

## Objetivo

Corrigir as duas causas L9.5:

1. `/mnt/vendor/persist` como tmpfs sem dados stock → **montagem RO** de `by-name/persist` (`mmcblk0p22`).
2. Agregador oneshot a matar o stack → serviços Trustonic **supervisionados pelo init** (`start`, sem `&`).

## Estado técnico

| Área | Estado |
|------|--------|
| Implementação tree | Feita |
| Testes host | PASS |
| Validação mount RO no device (script empurrado a `/tmp`, sem flash) | PASS |
| Compilação + auditoria ramdisk | PASS |
| Runtime persist RO + gate | **PASS** (hardware) |
| Runtime Trustonic/TEE/KM | Persist OK; TEE HALTED; KM não operacional — ver HARDWARE-VALIDATION |
| FBE | Pendente (HAL indisponível) |

## Preservação

- L9.4 img hash intacto: `e5cce19e…05b3`
- Persist: apenas mount RO de teste + umount; sem escrita
- Sem RPMB write / wipe / userdata / metadata
- Sem commit/push git
