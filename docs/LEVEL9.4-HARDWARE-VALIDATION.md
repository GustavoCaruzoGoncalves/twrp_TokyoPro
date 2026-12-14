# Level 9.4 — validação em hardware

**Serial:** `EYDYTOAQAYLROBWO` · **Artefato SHA:** `e5cce19e…05b3`  
**Logs:** `logs/level9.4-flash-20261211/`

## Critérios

| Critério | Resultado |
|----------|-----------|
| **A. Recovery** | **OK** — `3.7.1_12-TokyoPro-level9.4-exp`, UI, `fts_ts`, ADB `mtp,adb`, mapper, fstab |
| **B. Trustonic import** | **OK** — serviço registado via `mt6762.rc` |
| **B. Auto-start persistente** | **PARCIAL** — inicia no boot (dmesg); processos morrem depois |
| **C. keymaster_ver** | **OK** — `4.x` natural |
| **C. HIDL + op. HAL** | **FALHA / não comprovado** — `open session res 4` |
| **D. FBE** | **não avaliado como sucesso** — fscrypt fail; HAL não operacional |

## Operações realizadas

1. Verificação hash L9.4 / rollback L9.3  
2. Flash **exclusivo** `recovery` em LK (`is-userspace: no`)  
3. Readback recovery = hash artefato  
4. Smoke + diagnóstico Trustonic/KM/RPMB/FBE (RO)  

## Operações **não** realizadas

Flash noutras partições · wipe/format · escrita RPMB · rollback (desnecessário)

## Nota pré-flash

Utilizador reportou boot em recovery **stock** antes de recolocar no bootloader. Dump live pré-flash falhou (sem ADB no stock / sem `fetch` no LK). Rollback L9.3 validado em disco.
