# Level 7 experimental — preparation (without flash)

**Imagem:** `builds/experimental/twrp-TokyoPro-20261211-134124-level7-exp.img`  
**SHA-256:** `578be3c5073c610d359ad7e0d1919226c65eec692154edfb2010809e95cc41f2`  
**Tamanho:** 33 554 432 bytes (32 MiB)  
**Version:**`3.7.1 12-TokyoPro-level7-exp`

## Changes vs Level 6

- `TW_DEVICE_VERSION` → `TokyoPro-level7-exp`
- Script RO `recovery/root/system/bin/tokyopro_diag.sh`
- `init.recovery.tokyopro diag.rc` (oneshot service disabled; manual start)
- Comments fstab/BoardConfig aligned to Vendor/GSI/Trustonic research
- Flags FBE Level 6**preserved**(`TW INCLUDE CRYPTO FBE`, policy v2, methadata)

## What NOT entered

- Blobs Trustonic packaged (stock seller still needed)
- Any automatic flash
- Change in Level 5/ Level 6/dumps

## Riscos se flashar

- Baixos para UI/ADB/touch (base Level 6)
- **No** solves `/date` alone (userdate zero + no keymaster)
- Restore: Level 6 ou Level 5 milestone

## Authorisation

Wait user review before 'fastboot flash recovery'.
