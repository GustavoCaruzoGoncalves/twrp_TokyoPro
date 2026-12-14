# TWRP Level 9.3 — status

**Data:** 2026-12-11  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img`  
**SHA-256:** `be55f1069c14b5521d47ae391df7ad40d44627fdb76b67b53bb32c660b40aeb2`  
**Versão:** `3.7.1_12-TokyoPro-level9.3-exp`  
**Flash:** **sim** (só `recovery`, `EYDYTOAQAYLROBWO`)  
**Recovery no aparelho:** Level 9.3-exp  

Docs: `LEVEL9.3-HARDWARE-VALIDATION.md`, `LEVEL9.3-KEYMASTER-DISCOVERY-FIX.md`, `LEVEL9.3-INIT-SEQUENCE.md`, `LEVEL9.3-TEST-RESULTS.md`  
Logs: `logs/level9.3-flash-20261211/`

## Resultado runtime

| Etapa | Resultado |
|-------|-----------|
| Pré-checks / flash | OKAY EXIT 0 |
| Smoke | OK (paridade L9.2) |
| Descoberta KM VINTF | **OK** — `Found version 4.0` → `keymaster_ver=4.x` |
| Trustonic auto | **FALHA** — `mt6765.rc` CRLF quebra `import` |
| Trustonic manual | processos OK; KM session `res 4` |
| Op. HAL / fscrypt | **FALHA** |
| RPMB | `res 4` / `result(6)` (RO) |
| Rollback | não necessário |

## Critério principal

| Parte | Estado |
|-------|--------|
| Descobrir KM 4.0 sem forçar | **CUMPRIDO** |
| Utilizar HAL de forma efetiva | **NÃO** (TEE session / RPMB) |

## Level 9.4

1. LF-only em `init.recovery.mt6765.rc` (já corrigido na árvore; falta rebuild/flash)  
2. Auto-start Trustonic antes do decrypt  
3. Diagnóstico RPMB separado  

## Preservados

L9-prep `5531b619…` · L9.1 `18c21881…` · L9.2 `6975c5cf…` · L9.3 `be55f106…`
