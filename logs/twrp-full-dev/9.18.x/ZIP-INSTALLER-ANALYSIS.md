# ZIP-INSTALLER-ANALYSIS — 9.18.x

## Motor TWRP (tree)

- `bootable/recovery/twrpinstall/twinstall.cpp` → `TWinstall_zip`
- Tipos: `UPDATE_BINARY_ZIP_TYPE`, `AB_OTA_ZIP_TYPE`, `TWRP_THEME_ZIP_TYPE`
- Extrai `META-INF/com/google/android/update-binary` (ou variante por ABI)
- Digest opcional via `twrpDigestDriver`
- Sideload path especial `/sideload` / FUSE

## TokyoPro

| Item | Estado |
|---|---|
| Generic Installer | Presente na base 3.7.1_12 |
| Gate anti-GSI-as-installer | Harness HOST (exit 5 se `system.img`) |
| Gate anti-flash TEST-ONLY | `TOKYOPRO_ALLOW_FLASH` recusado no pacote de teste |
| Edify | Stub vazio no TEST-ONLY; binary shell |
| HW Validation | **NOT TESTED** |

## Pacote de teste

‘Packages/TOKYOPRO-RECOVERY-TEST-ONLY.zip’ — **is not ROM**.
