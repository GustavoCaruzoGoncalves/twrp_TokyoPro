# Level 9.3 — resultados de teste (host; sem flash)

**Data:** 2026-12-11  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img`  
**SHA-256:** `be55f1069c14b5521d47ae391df7ad40d44627fdb76b67b53bb32c660b40aeb2`  
**Log testes:** `tests/level9.3/out/test-results.txt`

## Host — discovery / sanitize

| # | Caso | Resultado |
|---|------|-----------|
| 1 | Path válido + LF | PASS |
| 2 | Path válido + CRLF | PASS |
| 3 | Path vazio | PASS |
| 4 | Arquivo inexistente | PASS |
| 5 | Diretório (não regular) | PASS |
| 6 | `find` RC ≠ 0 (dir ausente) | PASS |
| 7 | Manifesto KM 4.0 válido | PASS → `4.0` |
| 8 | Manifesto sem Keymaster | PASS → None |
| 9 | Multi-interface (KM+GK+TEE) | PASS (sem regressão HIDL) |

C++ espelho (`test_sanitize_cmd_path.cpp`): PASS.  
Init static (`on fs`/`on post-fs`, sem chmod falível, script idempotente): PASS.

## Imagem gerada (inspeção)

| Check | Resultado |
|-------|-----------|
| Tamanho | 32 MiB |
| Versão strings | `3.7.1_12-TokyoPro-level9.3-exp` |
| `ro.twrp.tokyopro.level` | `9.3-exp` |
| VINTF KM `@4.0` no ramdisk | presente (inalterado vs L9.2) |
| Novos logs no binário | `Found separate manifest…`, `Ignoring invalid find…` |
| `on post-fs` + start | presente |
| `keymaster_ver` forçado em props | **não** |

## Device (flash 2026-12-11)

| Critério | Estado |
|----------|--------|
| `keymaster_ver` natural | **OK** `4.x` (log `Found version 4.0`) |
| Smoke vs L9.2 | **OK** |
| Trustonic auto-start | **FALHA** (CRLF em `mt6765.rc` import) |
| Trustonic manual | OK processos; session `res 4` |
| Registro / op. HAL | **não comprovado** |
| RPMB | `res 4` / `result(6)` RO |
| FBE | fscrypt fail ×3 |

## Preservação

| Artefato | SHA-256 |
|----------|---------|
| L9-prep | `5531b619…d65f` |
| L9.1 | `18c21881…f17d` |
| L9.2 | `6975c5cf…76d1` |
| L9.3 | `be55f106…aeb2` |
