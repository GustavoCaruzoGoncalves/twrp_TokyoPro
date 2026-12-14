# SECURITY-AND-SAFETY — fase Full Dev

## Invioláveis (sem nova autorização)

| Alvo | Regra |
|---|---|
| Recovery stock final | Sempre restaurável; hash `b3d2457f…` |
| 9.17.11 / 9.17.12 / 9.17.13 imgs | Imutáveis |
| Persist / Store_1.tf / RPMB | Sem escrita |
| NVRAM / NVDATA | Sem alteração |
| boot / vbmeta / LK / preloader | Sem alteração nesta fase |
| Magisk / `tokyopro_tee_fix` | Sem alteração |
| Wipe / Format Data / conversão FBE | **Proibido** |
| Flash / fastboot boot experimental | **Proibido** até auth |

## Trustonic / PIN

- PIN lockscreen ≠ unlock FBE.  
- Não “consertar” FBE com HALs stub.  
- `tee.swd=0` aceite.  
- Qualquer operação que toque Store/RPMB exige auth dedicada (histórico H1/H2).

## Crypto honesty

- Não declarar FBE PASS.  
- Não inventar UI de senha sem volume encrypted.  
- Corrigir detecção TWRP que marca encrypted/decrypted de forma falsa (risco de backup “seguro” ilusório).

## Persist RO

Manter `fsflags=ro` em builds de inspeção até política diferente autorizada.

## Critérios de aborto (futuros testes HW)

Mesmos da 9.17.13: boot/GUI/touch/ADB falhos, persist RW, hash divergente, USB sem rollback → stock imediato.
