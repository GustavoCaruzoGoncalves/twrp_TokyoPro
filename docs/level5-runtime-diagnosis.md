# Diagnóstico runtime — TWRP Level 5 (TECTOY ON)

**Data:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**Imagem:** `builds/twrp-TokyoPro-20261211-122451-unofficial.img` (= milestone LEVEL5-CONFIRMED)  
**Entrada:** flash permanente `recovery` + **Vol+ + Power**

## Identidade

| Prop | Valor |
|---|---|
| ro.twrp.version | 3.7.1_12-TokyoPro-bringup |
| ro.product.device | TokyoPro |
| ro.product.model | TECTOY_5029Y |
| ro.product.name | omni_TokyoPro |
| ro.product.board / ro.hardware | MT6762 / mt6762 (prop MTK; SoC real MT6765) |
| sys.usb.config | adb |
| ADB state | recovery |

## O que funciona (Nível 5+)

- Boot da recovery física e UI TWRP
- Framebuffer 720×1520
- Touch FocalTech (`fts_ts`) + `mtk-tpd`
- ADB estável
- Enumeração GPT / `by-name`
- Device mapper super (system/vendor/odm)

## Bloqueios para Nível 6/7

1. **`/data` não monta** (f2fs + criptografia; sem footer FDE; FBE esperado).
2. **`/cache` não monta**.
3. **Metadata no fstab** ligado a `md_udc` — validar se as chaves FBE estão em `metadata` (p17).
4. **Keymaster** reportado vazio no log de decrypt.
5. Paths **MicroSD/OTG** inválidos no fstab.
6. MTP gadget existe, mas sem data montada não há storage interno útil.

## Artefatos

- `logs/twrp-runtime-20261211/`
- `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img`

## Regras

Não wipe/format; não substituir a recovery Level 5 sem arquivar o marco.  
`fastboot boot` **não** é o método de teste neste aparelho.
