# Level 9.3 — test results (host; no flash)

**Date:** 2026-12-11  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.3-exp.img`  
**SHA-256:** `be55f1069c14b5521d47ae391df7ad40d44627fdb76b67b53bb32c660b40aeb2`  
**Log testes:** `tests/level9.3/out/test-results.txt`

## Host — discovery / sanitize

| # | Caso | Result |
|---|------|-----------|
| 1 | Valid Path + LF | PASS |
| 2 | Valid Path + CRLF | PASS |
| 3 | Path vazio | PASS |
| 4 | Missing file | PASS |
| 5 | Directory (not regular) | PASS |
| 6 | `find` RC ≠ 0 (dir ausente) | PASS |
| 7 | Valid KM 4.0 Manifesto | PASS → `4.0` |
| 8 | Manifesto sem Keymaster | PASS → None |
| 9 | Multi-interface (KM+GK+TEE) | PASS (without HIDL regression) |

C++ espelho (`test_sanitize_cmd_path.cpp`): PASS.  
Init static (`on fs`/`on post-fs`, no fallible chmod, idempotent script): PASS.

## Image generated (inspection)

| Check | Result |
|-------|-----------|
| Tamanho | 32 MiB |
| Version strings | `3.7.1_12-TokyoPro-level9.3-exp` |
| `ro.twrp.tokyopro.level` | `9.3-exp` |
| VINTF KM `@4.0` no ramdisk | presente (inalterado vs L9.2) |
| New logs in binary | `Found separate manifest…`, `Ignoring invalid find…` |
| `on post-fs` + start | presente |
| `keymaster ver' forced on props | ** No |

## Device (flash 2026-12-11)

| Criteria | Estado |
|----------|--------|
| `keymaster_ver` natural | **OK** `4.x` (log `Found version 4.0`) |
| Smoke vs L9.2 | **OK** |
| Trustonic auto-start | **FALHA** (CRLF em `mt6765.rc` import) |
| Trustonic manual | OK processos; session `res 4` |
| Registro / op. HAL | ** Unproven** |
| RPMB | `res 4` / `result(6)` RO |
| FBE | fscrypt fail ×3 |

## Preservation

| Artefato | SHA-256 |
|----------|---------|
| L9-prep | `5531b619…d65f` |
| L9.1 | `18c21881…f17d` |
| L9.2 | `6975c5cf…76d1` |
| L9.3 | `be55f106…aeb2` |
