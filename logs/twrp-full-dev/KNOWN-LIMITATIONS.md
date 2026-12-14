# KNOWN-LIMITATIONS — TWRP TokyoPro (congelado 9.18.x)

## NOT SUPPORTED

| Item | Motivo |
|------|--------|
| FBE unlock / CE decrypt | Baseline unencrypted; `tokyopro_fbe_unlock` REFUSED; PIN Android ≠ CE |
| GSI Google Android 17 ARM64+GMS boot | Vendor API 29; system.img 3.72 GiB > system logical ~2.33 GiB; HALs/RIL/SELinux |
| `fastboot boot` recovery | Não suportado / não usado no fluxo validado (flash `mmcblk0p4` via ADB+dd) |
| Restore de persist / RPMB / Store_1.tf / tee / lk / nvram | Política de segurança absoluta |
| Tratar ZIP GSI como instalador TWRP | Distribuição com `system.img` apenas — sem `update-binary` |

## PARTIAL

| Item | Estado |
|------|--------|
| Crypto detection | `DETECTION_ERROR` quando props dizem `ro.crypto.state=encrypted` sem markers FBE; dados montáveis |
| ZIP Installer (Install ficheiro) | Sideload TEST-ONLY PASS; `twrp install` oscilou USB/gadget nesta sessão |
| Backup / Restore | Backup boot imagem PASS; restore físico **NOT TESTED**; UI `twrp backup` instável USB |
| ADB Sideload | PASS só com `TOKYOPRO-RECOVERY-TEST-ONLY.zip` — **não** com ROM real |
| Trustonic na recovery | Preservado no Android; na recovery há limitações documentadas (sem unlock FBE; blobs opt-in) |

## NOT TESTED (por política / escopo)

- Restore físico de qualquer partição  
- Instalação de ROM / kernel / ZIP de terceiros  
- Wipe / Format Data / conversão FBE  
- Sideload de pacote de produção  

## PASS estáveis (não reabrir sem regressão)

- GUI, Touch, ADB, MTP (9.17.13 + 9.18.1)  
- Persist RO na recovery  
- Rollback stock + PIN  
- Exclusive-open MTP (`reusing fd`)  

Não tentar resolver estas pendências automaticamente.
