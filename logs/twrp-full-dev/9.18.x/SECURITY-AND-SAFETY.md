# SECURITY-AND-SAFETY — 9.18.x HOST

## Cumprido

- Sem flash / fastboot boot / wipe / Format Data
- Sem install GSI / ZIP / sideload no aparelho
- Sem write userdata / persist / NVRAM / boot / vbmeta / LK
- GSI mantida imutável (read-only)
- TEST-ONLY zip claramente marcado
- Restore gates recusam áreas protegidas

## Crypto

- Baseline UNENCRYPTED
- FBE unlock NOT SUPPORTED
- Regressão crypto state machine: 8/8 PASS
