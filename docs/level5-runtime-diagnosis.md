# Diagnosis runtime — TWRP Level 5 (TECTOY ON)

**Date:** 2026-12-11  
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

## What works (Level 5+)

- Physical recovery boot and TWRP IU
- Framebuffer 720×1520
- Touch FocalTech (`fts_ts`) + `mtk-tpd`
- ADB stable
- Enumeration GPT / `by-name`
- Device mapper super (system/vendor/odm)

## Blocks to Level 6/7

1. **‘/date’ does not mount** (f2fs + encryption; no FDE footer; expected FBE).
2. **‘/cache’ does not ride**.
3. **Metadata in fstab** linked to `md udc` — validate if FBE keys are in `metadata` (p17).
4. **Keymaster** reportado vazio no log de decrypt.
5. Paths **MicroSD/OTG** invalid in fstab.
6. MTP gadget exists, but without mounted date there is no useful internal storage.

## Artefatos

- `logs/twrp-runtime-20261211/`
- `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img`

## Regras

Do not wipe/format; do not replace recovery Level 5 without archive the mark.  
fastboot boot ** is the test method in this device.
