# TWRP Level 9.3 — status

**Date:** 2026-12-11  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img`  
**SHA-256:** `be55f1069c14b5521d47ae391df7ad40d44627fdb76b67b53bb32c660b40aeb2`  
* *Version:**`3.7.1 12-TokyoPro-level9.3-exp`
**Flash:**Yes**(only `recovery`, `EYDYTOAQAYLROBWO`)
**Recovery on device:** Level 9.3-exp

Docs: `LEVEL9.3-HARDWARE-VALIDATION.md`, `LEVEL9.3-KEYMASTER-DISCOVERY-FIX.md`, `LEVEL9.3-INIT-SEQUENCE.md`, `LEVEL9.3-TEST-RESULTS.md`  
Logs: `logs/level9.3-flash-20261211/`

## Runtime result

| Etapa | Result |
|-------|-----------|
| Pre-checks / flash | OKAY EXIT 0 |
| Smoke | OK (paridade L9.2) |
| Descoberta KM VINTF | **OK** — `Found version 4.0` → `keymaster_ver=4.x` |
| Trustonic auto | **FALHA** — `mt6765.rc` CRLF quebra `import` |
| Trustonic manual | processos OK; KM session `res 4` |
| Op. HAL / fscrypt | **FALHA** |
| RPMB | `res 4` / `result(6)` (RO) |
| Rollback | not necessary |

## Main criterion

| Parte | Estado |
|-------|--------|
| Discover KM 4.0 without forcing | **CUMPRIDO** |
| Utilizar HAL de forma efetiva | ** NO** (TEE session / RPMB) |

## Level 9.4

1. LF-only on `init.recovery. mt6765.rc` (already corrected in tree; missing rebuild/flash)
2. Auto-start Trustonic antes do decrypt  
3. Separate RPMB diagnosis

## Preserved

L9-prep `5531b619…` · L9.1 `18c21881…` · L9.2 `6975c5cf…` · L9.3 `be55f106…`
