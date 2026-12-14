# Execution of stock restoration — TECTOY ON (TokyoPro)

* * Status:**completed with Android stock boot `v4FBP-0`
**Date:** 2026-12-11  
**Time (local):** ~16:47–17:15 (America/Sao Paulo)  
**Operator:** Selective restoration authorised via explicit prompt  

## Identification of the appliance

| Campo | Valor |
|-------|-------|
| Serial USB/ADB | `EYDYTOAQAYLROBWO` |
| Modelo | `TECTOY_5029Y` / TECTOY ON |
| Device | `TokyoPro` |
| Fabricante / marca | TCL / TECTOY |
| CUREF | `5029Y-GB7TBRF2` |
| Plataforma | MT6765 / `k62v1_64_bsp` |
| Bootloader | desbloqueado (`orange`, `flash.locked=0`) |

## Firmware utilizado

| Campo | Valor |
|-------|-------|
| Pacote | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0` |
| Build | `v4FBP-0` |
| Post-boot Fingerprint | `TECTOY/TECTOY_5029Y/TokyoPro:10/QP1A.190711.020/v4FBP-0:user/release-keys` |
| Android | 10 (API 29) |

## Pre-checks

- Planos lidos: `STOCK-RESTORE-PLAN.md`, `FIRMWARE-INTEGRITY.md`
- Manifesto SHA-256 Mint: critical images **OK** (`manifest.json` expected mismatch)
- Recovery FOTA = dump original (`b3d2457f…61e6`)
- Backups `TokyoPro 20261211-124527` intact
- Estado inicial: TWRP **Level 6** em recovery (`7f5be058…ee7f`), bateria ~45–48% carregando
- Serial confirmed via USB sysfs + ADB (`TECTOY 5029Y`)

## Strategy chosen

1. Save `superheader. Img` stock at the beginning of 'super' (LP restoration methadata: odm/product/system/vendor).
2. In TWRP, record logics via `/dev/block/mapper/*` (plan method B — fastbootd not available in this TWRP; LK does not fit `product`).
3. Record physics: `oem`, `boot`, `dtbo`, `tee1`/`tee2`, `vbmeta*`.
4. **No** record `recovery` (keep TWRP L6), `recovery2`, preloader, LK, nvram, persist.
5. After boot failure with corrupt userdata: authorized userdata wipe + `md udc` + cache.
6. Clear BCB in `para` (`boot-fastboot' residual) to allow Android boot.

## Hashes das imagens FOTA (origem)

| File | SHA-256 |
|---------|---------|
| boot.img | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` |
| dtbo.img | `ce6740d3b08f9598710c82345808dd57229cc5f5f9d4bcc91cd22cdee39a5810` |
| tee.img | `fcf878f688d2ace92c6191adc425c4026d9418f30e84529e727fb5547bdd5868` |
| vbmeta.img | `e65706448e61bf6b37f1b6dd7eabd5ad1c8d838d5dcce9b5214ae7112f27fc41` |
| vbmeta_system.img | `f1d7027053f0e82e7e2c8ff4bf51675ea5461c8a7352705ebcd62d44fb4389c0` |
| vbmeta_vendor.img | `183bd75a3f3029d0fdb6b386310a5bf8d14c7a73ba032bac2c8a13f7d8dc748f` |
| vendor.img | `15427b603eb687e26b087caca275d602d6ba12ab63651b943899d1ce604a086c` |
| odm.img | `51eb52ad449f5373eb8fb84ae463d9e1c9e7b04aa59ec879998842cd1b8d933c` |
| system.img | `169aa6aeafc1483e1b2c7062a397f6b1b30890241105e2e62b0782c8b0bd73e5` |
| product.img | `d09e5ccd4e354aaa4d26c3f93fcdecda4c566c7be4a73baefb30fc092d7f2941` |
| oem.img | `9cfe9957718144228b778f1557cda6dc7566d86cba60f4dc18182ce9adacedc7` |
| superheader.img | `57800eea0c11a035d9d8e4129a6259e0922f0df4c55e47214de512f9797dcbe4` |

## Restored partitions

| Destination | Origin | Method | Result |
|---------|--------|--------|-----------|
| super (header 1 MiB) | superheader.img | `dd` TWRP | OK (SHA header) |
| vendor (logical) | vendor.img → raw | `dd` → mapper | OK (SHA raw) |
| odm (logical) | odm.img → raw | `dd` → mapper | OK |
| system (logical) | system.img → raw | `dd` → mapper | OK |
| product (logical) | product.img → raw | `dd` → mapper | OK |
| oem | oem.img → raw | `dd` by-name | OK |
| boot | boot.img | `dd` by-name | OK |
| dtbo | dtbo.img | `dd` by-name | OK |
| tee1 / tee2 | tee.img | `dd` by-name | OK |
| vbmeta / vbmeta_system / vbmeta_vendor | vbmeta*.img | `dd` by-name | OK |

Tamanhos LP stock aplicados: odm `1613824`, product `1655918592`, system `2497888256`, vendor `427597824`.

## Preserved partitions (not played in flash)

- ‘recovery’ — TWRP L6 (`7f5be058...ee7f`) confirmed after recording
- `recovery2` — stock (`b3d2457f…61e6`)
- `preloader`, `lk`, `lk2`
- `nvram`, `nvdata`, `nvcfg`
- `persist`, `protect1`/`protect2`, `tctpersist`
- `userdata` / `metadata` / `md udc` / `cache` — **not** in flash; then **wipe** authorized (see below)

**Not flashed (outside the currently authorised / unnecessary list):** `md1img`, `scp`, `sspm`, `spmfw`, `boot2`.

## Post-boot wipe (authorized by user)

Ancient userdata was corrupted. After rest, Android didn't complete boot until cleaning data.

Executed in TWRP:

1. `twrp wipe cache`
2. `twrp format data` → userdata F2FS mountable (~110 GiB)
3. `mke2fs -t ext4` em `md_udc` (metadata stock)
4. cache already formatted by TWRP wipe

## BCB / `para`

to'contained boot-fastboot command.
First 64 bytes zeroed → normal boot for Android.

## AVB

- vbmeta stock flags=`0` (verity ativo)
- Post-boot: `verifiedbootstate=orange` (bootloader unlocked)
- dm-verity ativo: `system-verity`, `vendor-verity`, `product-verity`, `odm-verity` presentes

## Estado do recovery

| Partition | Content | SHA-256 |
|----------|----------|---------|
| recovery | TWRP 3.7.1 Level 6 | `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f` |
| recovery2 | stock FOTA | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |

TWRP input: **Vol++Power** (procedure already validated).

## Result of the first boot (after wipe + clear BCB)

- `sys.boot_completed=1`
- ADB device authorized by user
- Build: `QP1A.190711.020` / `v4FBP-0` / Android 10
- Nome Bluetooth reportado: `TECTOY ON 128GB`

## Post-restoration tests

| Item | Result |
|------|-----------|
| Identification | OK — TokyoPro / TECTOY_5029Y / CUREF 5029Y-GB7TBRF2 |
| Version / build | OK — Android 10, fingerprint v4FBP-0 |
| Boot complete | OK — `boot_completed=1` |
| Tela | OK — 720×1520 @ 320 dpi, display ON |
| Touch | OK — `fts_ts` + `mtk-tpd` enumerados |
| Armazenamento | OK — `/data` 110 G F2FS; system/vendor/product/odm montados com verity |
| Wi‑Fi | OK — enabled (not network-associated at the time of test) |
| Bluetooth | OK — stack presente, OFF (nunca habilitado nesta userdata nova); MAC presente |
| Mobile network | Partial — RIL/`ccci mdinit` running; YES OUT OF SERVICE (without YES / not registered at the time of the test) |
| Audio | OK — AudioFlinger/route service |
| Cameras | OK — 5 devices adicionados pelo CameraService |
| Sensores | OK — accel, mag, orientation, proximity, significant_motion |
| USB / ADB | OK — `sys.usb.config=adb` |
| Logic | OK — mapper stock + verity |
| MediaTek | OK — `ccci_mdinit`, `nvram-hidl`, `thermal*` running |
| Trustonic TEE | OK — `tee-1-0`, `teeregistry-1-0` running; libs Trustonic no vendor |
| Gatekeeper | OK — `gatekeeperd` running; HALs gatekeeper presentes |
| Keymaster | OK — `kmsetkey.trustonic.so` / `keymaster_attestation` presentes no vendor |

Logs: `logs/stock-restore-20261211/`.

## Problemas encontrados

1. TWRP L6 sem `reboot fastboot` (fastbootd) — usado `dd` em mapper.
2. 'fastboot reboot fastboot' from LK left BCB 'boot-fastboot' and delayed Android boot.
3. Corrupted userdata prevented first boot — solved with authorized wipe.
4. Script `validate-firmware-mint.sh` referenced in doc did not yet exist in tree; inline validation.

## Pendencies

- Confirm mobile network registration with SIM inserted.
- Test Wi-Fi association and call/data in user practice.
- Revalidate entry in TWRP (Vol++Power) after some boot cycles.
- Optional: flash `md1img`/coprocessors only if RIL fails with SIM.
- Update cold storage / do not commit automatically (as requested).

## Conclusion

Android official stock **`v4FBP-0`** restored and bootable in TECTOY ON, with **TWRP L6 preserved** in `recovery` and identity/calibration partitions untouched in flash. Base ready for Custom ROM work.
