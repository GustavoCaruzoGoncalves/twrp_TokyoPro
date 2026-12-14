# Nível 6 — Investigação FBE, metadata e storage (2026-12-11)

Aparelho em TWRP Level 5: `EYDYTOAQAYLROBWO` · build `3.7.1_12-TokyoPro-bringup`  
**Sem wipe / sem alteração da recovery instalada.**

## 1. Partições metadata

| Nome GPT | Bloco | Tamanho | Superblock (leitura via TWRP) | Conclusão |
|---|---|---:|---|---|
| **md_udc** | mmcblk0p16 | 24 MiB | **ext4 válido** (`0xef53`); monta RO; só `lost+found` | **É o `/metadata` operacional** (igual IvanIsOK) |
| **metadata** | mmcblk0p17 | 32 MiB | primeiros 4 KiB **zeros**; ext4/f2fs Invalid argument | Partição presente mas **sem FS utilizável** nesta unidade |

Portanto a divergência p16/p17 **não** exige trocar o fstab para `metadata` (p17). Manter `/metadata` → `md_udc`.

## 2. Cache

- `cache` = mmcblk0p49 (~432 MiB)
- Primeiros 4 KiB **zeros**; mount ext4/f2fs falha
- Em Android moderno com FBE, cache costuma ser pouco crítico para TWRP
- **Não** é bloqueio para Nível 6 de storage externo; montagem pode continuar falhando até haver FS real

## 3. Userdata / FBE

Evidências:

- Runtime: `ro.crypto.volume.filenames_mode=aes-256-cts`
- Inventário prévio: `ro.crypto.type=file` (FBE)
- TWRP log: *unable to find crypto footer* → procura FDE; precisa flags FBE
- `Keymaster_Ver::Using keymaster version ''`
- Leitura raw de `userdata` (início e offset médio) via TWRP: **zeros**
- Leitura de `boot` OK (`ANDROID!`) → `dd` funciona; userdata/vendor mapper retornam zeros sem chave/contexto

TEE presente no recovery:

- `/dev/mobicore`, `/dev/mobicore-user` (Trustonic)
- `/dev/rpmb0`
- Libs soft keymaster no ramdisk; **sem** HAL keymaster vendor/`libMcClient` montados (`/vendor` inacessível)

Stock `boot.img` dump: strings DTB `mobicore` / `trustonic,mobicore`.  
IvanIsOK: mesmo mapeamento `md_udc`; ramdisk de referência inclui `libfscrypttwrp.so` e scripts FBE (`init.recovery.smartlog.rc`). Device tree IvanIsOK **não** declara `TW_INCLUDE_CRYPTO*` no BoardConfig gerado — o decrypt depende do ramdisk/prebuilts.

**Conclusão:** descriptografia legítima exige stack Trustonic + keymaster hardware + fscrypt FBE (Nível 7). Nível 6 prepara fstab/flags; **não** contorna criptografia.

## 4. MicroSD / OTG (sysfs real)

| Função | Caminho sysfs observado |
|---|---|
| eMMC | `/devices/platform/bootdevice/mmc_host/mmc0` |
| SD host | `/devices/platform/externdevice/mmc_host/mmc1` (host ativo; **sem cartão** → sem `mmcblk1`) |
| USB OTG | `/devices/platform/mt_usb/musb-hdrc/usb1` |

fstab Level 6 experimental usa esses caminhos (não genéricos truncados).

## 5. MTP

- Gadget: `mtp.gs0`, `mass_storage.0`, `ffs.adb` presentes
- Config atual: `adb` apenas
- Exposição de storage interno **depende** de `/data` montado → bloqueado até FBE (N7)

## 6. Build experimental

- Device tree atualizada (fstab FBE flags, SD/OTG, `TW_INCLUDE_CRYPTO_FBE`, `TW_INCLUDE_FBE_METADATA_DECRYPT`, `TW_USE_FSCRYPT_POLICY=2`)
- Marco Level 5 **intact**: `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img` (SHA `358e80f1…d2f18`)
- Nova imagem: `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img`
  - SHA-256: `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f`
  - 33554432 bytes · **não flashada**
  - Notas: `builds/experimental/LEVEL6-EXP-NOTES.txt`
