# Integridade do firmware e backups — TokyoPro (Mint)

**Updated:** 2026-12-11 (post-Mint migration)  
**Pacote:** `5029Y-GB7TBRF2_4FBPTYP0` / build `v4FBP-0` / CUREF `5029Y-GB7TBRF2`

## Locations

| Papel | Path |
|-------|------|
| Canon Mint | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0` |
| Cold storage D: | `/media/gustavo/SSD NVME/TWRP-TokyoPro/firmware_stock/5029Y-GB7TBRF2_4FBPTYP0` |
| Manifesto Mint | `~/android/logs/firmware-SHA256SUMS-mint-20261211.txt` |
| Equipment dumps | `~/android/device_dumps/TokyoPro_20261211-124527` |

## FOTA Inventory

- **31 files**, ~5,01 GiB (`du -sb` ≈ 5382502864).
- Present components: `system`, `product`, `oem`, `vendor`, `odm`, `boot`, `recovery`, `dtbo`, `tee`, `lk`, `preloader k62v1 64 bsp.bin`, `vbmeta`/`vbmeta system`/`vbmeta vendor`, `superheader`, `md1img`, `scp`/`sspm`/`spmfw`, `cache`, `userdata` (stub), `efuse`, `simlock`, scatter `MT6765 Android scatter. txt` / `K4FBP0P0CX00.sca`, `swversion.mbn`, `manifest.json`.

## Mint vs package manifest validation

`SHA256SUMS. txt` of the package is in **UTF-16 LE**. After decode:

| Result | Detalhe |
|-----------|---------|
| **18 OK** | Includes system/product/oem/seller/boot/recovery/dtbo/tee/lk/preloader/vbmeta*/md1img/... |
| **1 mismatch** | ‘manifest.json’ only (JSON regenerable; ** does not** affect images) |
| **0 missing** | Todas as entradas listadas existem |

Cross-check with previously documented hashes: boot, recovery, vendor, system, product, oem → **OK**.

### Critical Hashes (Mint)

| File | SHA-256 |
|---------|---------|
| boot.img | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` |
| recovery.img | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| vendor.img | `15427b603eb687e26b087caca275d602d6ba12ab63651b943899d1ce604a086c` |
| system.img | `169aa6aeafc1483e1b2c7062a397f6b1b30890241105e2e62b0782c8b0bd73e5` |
| product.img | `d09e5ccd4e354aaa4d26c3f93fcdecda4c566c7be4a73baefb30fc092d7f2941` |
| oem.img | `9cfe9957718144228b778f1557cda6dc7566d86cba60f4dc18182ce9adacedc7` |

`swversion.mbn` = `v4FBP-0`. Recovery FOTA = original device dump (confirmed).

## Device backups

Directory: `TokyoPro 20261211-124527`  
Archives: boot, boot2, recovery, recovery2, dtbo, vbmeta*, manifestations.
SHA revalidation in Mint: main images **OK** (UTF-8 GOOD Manifesto).

## TWRP preserved (not overwritten)

| Level | SHA-256 | Tamanho |
|-------|---------|--------:|
| L5 CONFIRMED | `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18` | 33554432 |
| L6 exp | `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f` | 33554432 |
| L7 exp | `578be3c5073c610d359ad7e0d1919226c65eec692154edfb2010809e95cc41f2` | 33554432 |
| L8 exp | `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` | 33554432 |

Level 8 revalidated in Mint after copy: **LEVEL8 HASH OK**.

## Revalidar

```bash
bash ~/android/twrp_TokyoPro/scripts/validate-firmware-mint.sh
```

## Regras

- Do not change original files from the FOTA package.
- Cold storage NTFS remains until formally accepted from Mint environment.
