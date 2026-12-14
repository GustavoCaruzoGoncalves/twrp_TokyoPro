# SECURITY-AND-SAFETY — 9.18.x HOST

## Cumprido

- No flash / fastboot boot / wipe / Format Data
- No installation GSI / ZIP / sideload on the device
- No writer userdata / persist / NVRAM / boot / vbmeta / LK
- GSI kept unchangeable (read-only)
- TEST-ONLY zip claramente marcado
- Restore gates refuse protected areas

## Crypto

- Baseline UNENCRYPTED
- FBE unlock NOT SUPPORTED
- Crypto state machine regression: 8/8 PASS
