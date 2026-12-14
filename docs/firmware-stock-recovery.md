# Stock firmware Recovery — TECTY ON (5029Y / TokyoPro)

**Date:** 2026-12-11  
**Rule:** offline download and analysis only. **No** flash/wipe/format on the device.
* *Do not overwrite:** Level 5/6/7, dumps RO, backups in `D:\TWRP-TokyoPro\`.

## Main result

Retrieved CUREF’s official TCL/FOTA** package service:

| Campo | Valor |
|---|---|
| CUREF ('ro.boot.cu') | **`5029Y-GB7TBRF2`** |
| FOTA tv | **`4FBPTYP0`** |
| `swversion.mbn` | **`v4FBP-0`** (match ODM/device) |
| fw_id | `675015` |
| Ferramenta | `tcl-fw` 4.5.2 ([tcl-fota-tool](https://github.com/vehoelite/tcl-fota-tool)) |

## Identity on the device

| Campo | Valor |
|---|---|
| Brand / model | TECTOY / `TECTOY_5029Y` |
| Product | TokyoPro |
| SKU | `5029Yeu5029ytectoy_dsds` |
| Fingerprint | `TECTOY/TECTOY_5029Y/TokyoPro:10/QP1A.190711.020/v4FBP-0:user/release-keys` |
| Board | `k62v1_64_bsp` / MT6765 |

## Artefatos baixados (prioridade)

**Pasta C:** `artifacts/firmware_stock_search_20261211/tcl_fw_out/5029Y-GB7TBRF2_4FBPTYP0/`  
**Pasta D (espelho + small + large):** `D:\TWRP-TokyoPro\firmware_stock\5029Y-GB7TBRF2_4FBPTYP0\`

### SHA-256 (critical sample)

| File | SHA-256 | Notas |
|---|---|---|
| `vendor.img` (sparse) | `15427b603eb687e26b087caca275d602d6ba12ab63651b943899d1ce604a086c` | body sem checksum TCL |
| `vendor_raw.img` | `b0230a2b08e0e6120ea82719f8f02cfd9cadc8bd39a17da90260ee795bfc0412` | unsparse ~408 MiB |
| `recovery.img` | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` | **= device stock dump** |
| 'boot.img' | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` | |
| `odm.img` / raw | ver pastas | ‘build.prop’ identical to the MDG of the apparatus |
| `tee.img` | `fcf878f688d2ace92c6191adc425c4026d9418f30e84529e727fb5547bdd5868` | header ✓ |
| `lk.img` | `c5c1ecba314d13bf08bba5f8a312b59fecce0f7aa6452bbea414aef319629c64` | header ✓ |
| `preloader_k62v1_64_bsp.bin` | `c30f89e13696f4cd510ce3aad82d08ab948425bde9b96bf368b308ed463233d3` | header ✓ |
| `K4FBP0P0CX00.sca` | (em D:) | scatter SPFT; small pull **verificado** |
| `vbmeta*.img` | ver `SHA256SUMS.txt` | header ✓ |

Priority full list: `tcl fw out/.../SHA256SUMS. txt`
Small parts em D: **19/19 verificados** contra checksums TCL.

### Catalogue Full FOTA (27 files)

product, system, oem, vendor, md1img, boot, recovery, dtbo, odm, vbmeta*, tee, lk, preloader, scatter `.sca`, cache, userdata (factory stub), logo, scp, sspm, spmfw, efuse, simlock, superheader, swversion, `74FBP0P0CX00. mbn`.

Pull of **system/product/oem/md1img** completed in D: + `MT6765 Android scatter. txt` (`tcl-fw --pack`). No flash.

| Large File | SHA-256 | Tamanho |
|---|---|---:|
| `system.img` | `169aa6aeafc1483e1b2c7062a397f6b1b30890241105e2e62b0782c8b0bd73e5` | ~2,32 GiB |
| `product.img` | `d09e5ccd4e354aaa4d26c3f93fcdecda4c566c7be4a73baefb30fc092d7f2941` | ~1,54 GiB |
| `oem.img` | `9cfe9957718144228b778f1557cda6dc7566d86cba60f4dc18182ce9adacedc7` | ~647 MiB |
| `md1img.img` | `4bbdb1ee40e51619977553424a9f87fca16e5cb25945ac6b5bef39dfd16cb50d` | ~54 MiB |

## Validation vs apparatus

| Evidence | Result |
|---|---|
| `swversion` / incremental | `v4FBP-0` exact |
| ODM `build.prop` FOTA vs device | **(TECTOY 5029Y, Dec 12 2022) |
| Vendor `build.prop` | `v4FBP-0`, patch `2022-12-05`, MT6765 |
| `recovery.img` FOTA vs dump RO | **Identical SHA** |
| Vendor device @≥64 MiB vs stock raw | **MD5 match** em 64/96/128/224/400 MiB |
| Vendor device @0–64 MiB | zeros (superblock destroyed) |

## Alcatel Equivalence / other sources

| Source | Status |
|---|---|
| **FOTA `5029Y-GB7TBRF2`** | **First — complete technical match** |
| Alcatel 3L 2020 RU `QP1A…_01007` (romdevelopers) | Same family; incremental typically other (`v4F4M-0`); **not necessary** now |
| AFH `Alcatel-3L-2020-5029Y.rar` MD5 `97cf3765…` | Secondary; script download failed (AFH JS/mirrors) |
| Mobile Upgrade S / Gotu2 (alcatelmobile.com) | official channel of assisted restoration; ** do not execute** without plan |
| upfirmware / agregadores | No reliable metadata |

## Trustonic

Complete inventory: `docs/trustonic-stock-inventory. md`
Export blobs: `artifacts/firmware_stock_search_20261211/trustonic_export/` (~6 MiB, 51 files)

## What's still missing / next steps

1. Pack Trustonic in the TWRP ramdisk (Level 8 exp) — **no automatic flash**.
2. Planning selective 'winder' restoration (and optionally 'system`/`odm`) **only with authorisation** — never userdata/NVRAM without explicit request.
3. DA/auth signed by TCL They come in the PHOTA. SPFT on secure devices can require separate DA (mtkclient already works on this device).

## Offline commands

```bash
python -m tcl_fw list 5029Y-GB7TBRF2
python -m tcl_fw pull 5029Y-GB7TBRF2 -o <dir> --only vendor,odm,boot,...
python -m tcl_fw pull 5029Y-GB7TBRF2 -o <dir> --small   # headers verificados
```
