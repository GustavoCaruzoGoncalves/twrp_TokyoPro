# Level 9.6 — STATUS

* ==References====External links==
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img`  
**SHA-256:** `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec`  
**Tamanho:** 32 MiB  
**Flash:**Realized**(only `recovery`, 2026-12-11) — see `LEVEL9.6-FLASH-RESULTS. md`
**Recovery on the device:** **Level 9.6-exp** (readback MATCH)

## Objective

Corrigir as duas causas L9.5:

1. `/mnt/vendor/persist` as tmpfs without stock data → **RO assembly**by-name/persist` (`mmcblk0p22`).
2. Oneshot aggregate to kill stack → Trustonic services** supervised by init** (`start` without `&`).

## Technical status

| Area | Estado |
|------|--------|
| Implementation tree | Feita |
| Testes host | PASS |
| Mount RO validation in device (script pushed to `/tmp` without flash) | PASS |
| Compilation + Ramdisk audit | PASS |
| Runtime persist RO + gate | **PASS** (hardware) |
| Runtime Trustonic/TEE/KM | Persist OK; TEE HALTED; KM not operational — see HARDWARE-VALIDATION |
| FBE | Pending (HAL unavailable) |

## Preservation

- L9.4 img hash intacto: `e5cce19e…05b3`
- Persist: test RO mount only + umunt; without writing
- Sem RPMB write / wipe / userdata / metadata
- Sem commit/push git
