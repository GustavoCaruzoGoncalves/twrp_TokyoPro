# Level 6 — FBE research, metadata and storage (2026-12-11)

TWRP Apparatus Level 5: `EYDYTOAQAYLROBWO` · build `3.7.1 12-TokyoPro-bringup`
**No wipe/no recovery change installed.**

## 1. Metadata partitions

| Nome GPT | Bloco | Tamanho | Superblock (leitura via TWRP) | Conclusion |
|---|---|---:|---|---|
| **md_udc** | mmcblk0p16 | 24 MiB | **ext4 valid**(`0xef53`); mount RO; only `lost+found` | * * It's the operational '/metadata'** (equal IvanIsOK) |
| **metadata** | mmcblk0p17 | 32 MiB | primeiros 4 KiB **zeros**; ext4/f2fs Invalid argument | Partition present but **no FS usable** in this unit |

Therefore the divergence p16/p17** does not require switching fstab to `metadata` (p17). Keep `/metadata` → `md udc`.

## 2. Cache

- `cache` = mmcblk0p49 (~432 MiB)
- Primeiros 4 KiB **zeros**; mount ext4/f2fs falha
- In modern Android with FBE, cache is usually little critical for TWRP
- **No** is lock to Level 6 external storage; mounting may continue to fail until there are real FS

## 3. Userdata / FBE

Evidence:

- Runtime: `ro.crypto.volume.filenames_mode=aes-256-cts`
- Previous inventory: `ro.crypto.type=file` (FBE)
- TWRP log: *unable to find crypto footer* → FDE search; FBE precise flags
- `Keymaster_Ver::Using keymaster version ''`
- Raw reading of 'userdata' (average start and offset) via TWRP: **zero**
- Reading `boot` OK (`ANDROID!`) → `dd' works; userdata/seller mapper return zeros without key/context

TEE presente no recovery:

- `/dev/mobicore`, `/dev/mobicore-user` (Trustonic)
- `/dev/rpmb0`
- Libs soft keymaster in ramdisk; ** without** HAL keymaster vendor/`libMcClient` mounted (`/windor` inaccessible)

Stock `boot.img` dump: DTB strings `mobicore` / `trustonic, mobicore'.
IvanIsOK: same mapping `md udc`; reference ramdisk includes `libfscrypttwrp.so` and FBE scripts (`init.recovery. smartlog.rc`). Device tree IvanIsOK **not**declares `TW INCLUDE CRYPTO*` on the generated BoardConfig — decrypt depends on ramdisk/prebuilds.

**Conclusion: ** Legitimate decryption requires stack Trustonic + keymaster hardware + fscrypt FBE (Level 7). Level 6 prepares fstab/flags; ** does not** bypass encryption.

## 4. MicroSD / OTG (sysfs real)

| Function | Caminho sysfs observado |
|---|---|
| eMMC | `/devices/platform/bootdevice/mmc_host/mmc0` |
| SD host | `/devices/platform/externdevice/mmc host/mmc1` (active host; **No card** → without 'mmcblk1`) |
| USB OTG | `/devices/platform/mt_usb/musb-hdrc/usb1` |

fstab Level 6 experimental uses these paths (not generic truncated).

## 5. MTP

- Gadget: `mtp.gs0`, `mass_storage.0`, `ffs.adb` presentes
- Current Config: ‘adb’ only
- Internal storage exposure **depends** on ‘/date’ mounted → locked up to FBE (N7)

## 6. Build experimental

- Device tree atualizada (fstab FBE flags, SD/OTG, `TW_INCLUDE_CRYPTO_FBE`, `TW_INCLUDE_FBE_METADATA_DECRYPT`, `TW_USE_FSCRYPT_POLICY=2`)
- Marco Level 5 **intact**: `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img` (SHA `358e80f1…d2f18`)
- Nova imagem: `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img`
  - SHA-256: `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f`
  - 33554432 bytes · ** not flashed**
  - Notas: `builds/experimental/LEVEL6-EXP-NOTES.txt`
