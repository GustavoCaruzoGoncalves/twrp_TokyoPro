# Recuperação de firmware stock — TECTOY ON (5029Y / TokyoPro)

**Data:** 2026-12-11  
**Regra:** download e análise offline apenas. **Sem** flash/wipe/format no aparelho.  
**Não sobrescrever:** Level 5/6/7, dumps RO, backups em `D:\TWRP-TokyoPro\`.

## Resultado principal

Recuperado o **pacote service oficial TCL/FOTA** do CUREF exato do aparelho:

| Campo | Valor |
|---|---|
| CUREF (`ro.boot.cu`) | **`5029Y-GB7TBRF2`** |
| FOTA tv | **`4FBPTYP0`** |
| `swversion.mbn` | **`v4FBP-0`** (match ODM/device) |
| fw_id | `675015` |
| Ferramenta | `tcl-fw` 4.5.2 ([tcl-fota-tool](https://github.com/vehoelite/tcl-fota-tool)) |

## Identidade no aparelho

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

### SHA-256 (amostra crítica)

| Arquivo | SHA-256 | Notas |
|---|---|---|
| `vendor.img` (sparse) | `15427b603eb687e26b087caca275d602d6ba12ab63651b943899d1ce604a086c` | body sem checksum TCL |
| `vendor_raw.img` | `b0230a2b08e0e6120ea82719f8f02cfd9cadc8bd39a17da90260ee795bfc0412` | unsparse ~408 MiB |
| `recovery.img` | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` | **= dump stock do aparelho** |
| `boot.img` | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` | |
| `odm.img` / raw | ver pastas | `build.prop` idêntico ao ODM do aparelho |
| `tee.img` | `fcf878f688d2ace92c6191adc425c4026d9418f30e84529e727fb5547bdd5868` | header ✓ |
| `lk.img` | `c5c1ecba314d13bf08bba5f8a312b59fecce0f7aa6452bbea414aef319629c64` | header ✓ |
| `preloader_k62v1_64_bsp.bin` | `c30f89e13696f4cd510ce3aad82d08ab948425bde9b96bf368b308ed463233d3` | header ✓ |
| `K4FBP0P0CX00.sca` | (em D:) | scatter SPFT; small pull **verificado** |
| `vbmeta*.img` | ver `SHA256SUMS.txt` | header ✓ |

Lista completa prioritária: `tcl_fw_out/.../SHA256SUMS.txt`  
Small parts em D: **19/19 verificados** contra checksums TCL.

### Catálogo FOTA completo (27 arquivos)

product, system, oem, vendor, md1img, boot, recovery, dtbo, odm, vbmeta*, tee, lk, preloader, scatter `.sca`, cache, userdata (factory stub), logo, scp, sspm, spmfw, efuse, simlock, superheader, swversion, `74FBP0P0CX00.mbn`.

Pull de **system/product/oem/md1img** concluído em D: + `MT6765_Android_scatter.txt` (`tcl-fw --pack`). Sem flash.

| Arquivo large | SHA-256 | Tamanho |
|---|---|---:|
| `system.img` | `169aa6aeafc1483e1b2c7062a397f6b1b30890241105e2e62b0782c8b0bd73e5` | ~2,32 GiB |
| `product.img` | `d09e5ccd4e354aaa4d26c3f93fcdecda4c566c7be4a73baefb30fc092d7f2941` | ~1,54 GiB |
| `oem.img` | `9cfe9957718144228b778f1557cda6dc7566d86cba60f4dc18182ce9adacedc7` | ~647 MiB |
| `md1img.img` | `4bbdb1ee40e51619977553424a9f87fca16e5cb25945ac6b5bef39dfd16cb50d` | ~54 MiB |

## Validação vs aparelho

| Evidência | Resultado |
|---|---|
| `swversion` / incremental | `v4FBP-0` exact |
| ODM `build.prop` FOTA vs device | **idêntico** (TECTOY_5029Y, Dec 12 2022) |
| Vendor `build.prop` | `v4FBP-0`, patch `2022-12-05`, MT6765 |
| `recovery.img` FOTA vs dump RO | **SHA idêntico** |
| Vendor device @≥64 MiB vs stock raw | **MD5 match** em 64/96/128/224/400 MiB |
| Vendor device @0–64 MiB | zeros (superbloco destruído) |

## Equivalência Alcatel / outras fontes

| Fonte | Status |
|---|---|
| **FOTA `5029Y-GB7TBRF2`** | **Primária — match técnico completo** |
| Alcatel 3L 2020 RU `QP1A…_01007` (romdevelopers) | Mesma família; incremental tipicamente outro (`v4F4M-0`); **não necessário** agora |
| AFH `Alcatel-3L-2020-5029Y.rar` MD5 `97cf3765…` | Secundário; download via script falhou (AFH JS/mirrors) |
| Mobile Upgrade S / Gotu2 (alcatelmobile.com) | Canal oficial de restauração assistida; **não executar** sem plano |
| upfirmware / agregadores | Sem metadados confiáveis |

## Trustonic

Inventário completo: `docs/trustonic-stock-inventory.md`  
Export blobs: `artifacts/firmware_stock_search_20261211/trustonic_export/` (~6 MiB, 51 files)

## O que ainda falta / próximos passos

1. Empacotar Trustonic no ramdisk TWRP (Level 8 exp) — **sem flash automático**.  
2. Planejar restauração seletiva de `vendor` (e opcionalmente `system`/`odm`) **somente com autorização** — nunca userdata/NVRAM sem pedido explícito.  
3. DA/auth assinados da TCL **não** vêm no FOTA; SPFT em dispositivos securizados pode exigir DA separado (mtkclient já funciona neste aparelho).

## Comandos de referência (offline)

```bash
python -m tcl_fw list 5029Y-GB7TBRF2
python -m tcl_fw pull 5029Y-GB7TBRF2 -o <dir> --only vendor,odm,boot,...
python -m tcl_fw pull 5029Y-GB7TBRF2 -o <dir> --small   # headers verificados
```
