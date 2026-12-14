# Vendor recovery research — TECTOY ON (5029Y / TokyoPro)

**Date:** 2026-12-11  
**Method: ** read only via TWRP Level 6 (`EYDYTOAQAYLROBWO`) + dump `adb exec-out dd`  
** Rule:** no format/wipe/flash of vendor, super, userdata, recovery2, preloader, lk, boot, vbmeta, NVRAM.

## Executive summary

| Logical partition | Tamanho | Estado | Content |
|---|---:|---|---|
| `system` (dm-1) | ~3,53 GiB | ** Ext4 mount** | **GSI Android 13** Phh/ponces (`tdgsi arm64 ab` / `treble arm64 bvN`), **not** stock TECTOY |
| `vendor` (dm-2) | ~532 MiB | ** Unmountable** (`Invalid argument`) | First **64 Zero MiB** (superblock destroyed); from ~64 MiB has remaining data** MediaTek/Trustonic |
| `odm` (dm-0) | ~1,6 MiB | ** Ext4 mount** | Stub stock TECTOY: `build.prop` + VINTF + SELinux; **sem** bins Trustonic |

Conclusion: “Corrupt Android” is not only boot failure — the ‘system’ was replaced by GSI and the ‘vendor’ had the filesystem structure destroyed. Still, there are recoverable remnants** from the original vendor on the mapper.

## Identidade ODM (stock remanescente)

File: `artifacts/vendor recovery 2026121/odm extract/etc/build.prop`

```
ro.product.odm.brand= TECTOY
ro.product.odm.device= TokyoPro
ro.product.odm.manufacturer=TCL
ro.product.odm.model= TECTOY_5029Y
ro.odm.build.id=QP1A.190711.020
ro.odm.build.version.release=10
ro.odm.build.version.sdk=29
ro.odm.build.version.incremental=v4FBP-0
ro.odm.build.date=Mon Dec 12 10:23:17 CST 2022
```

VINTF includes explicit manifestations `manifest 5029Yeu5029ytectoy {ss,ds}.xml` — confirms SKU TECTOY in the TCL/Alcatel 5029Y family.

Dump ODM:

- File: `artifacts/vendor recovery 2026121/dumps/odm mapper.img`
- SHA-256: `1dde6c578a9354f79f9e51caf95ecd5f1b80939ff7c9d7e930f959e6a96faa67`

## System = GSI (not stock)

`artifacts/vendor_recovery_20261211/gsi-system-build.prop`:

- Fingerprint: `google/tdgsi_arm64_ab/tdgsi_arm64_ab:13/TQ3A.230805.001/1658:userdebug/test-keys`
- SDK 33 / Android 13, `ro.build.user=ponces`, flavor `treble_arm64_bvN`
- directory `phh/` present in system-as-root

This explains the broken boot of the “Original Android” and the abstention of HALs from the vendor in the system runtime.

## Vendor — evidence of damage + remnants

### Dump RO preserved

| Item | Valor |
|---|---|
| File | `artifacts/vendor_recovery_20261211/dumps/vendor_mapper.img` |
| Tamanho | 557 842 519 bytes |
| SHA-256 | `ef08bd72b6ac6158913b6e56dabaf0caff5b8536db5d686234f711dacf2c4ae3` |

### MD5 de blocos 1 MiB

| Offset | MD5 | Interpretation |
|---|---|---|
| 0 MiB | `b6d81b360a5672d80c27430f39153e2c` | = 1 MiB de zeros |
| 32 MiB | idem | zeros |
| 64 MiB | `39c489625352c9cd980c54a91bee0cf7` | dados reais (ELF/unwind) |
| 96 MiB | `3adb4f7675105059c35aa2b72efba602` | dados reais |
| 224 MiB | `e428358cf3909713d39a29817abc9061` | strings `vendor/mediatek/...` |

No ext4 superblock at first → `mount' fails. Later content still loads Trustonic symbols.

### Componentes identificados por strings (dump)

Paths / names found (partial list; inventory in `carved/inventory. txt`):

- `/vendor/bin/mcDriverDaemon`
- `/seller/app/mcRegistry/*.drbin` (various UUIDs)
- `/vendor/bin/hw/android.hardware.keymaster` + `3.0-service.trustonic.rc` / `4.0-service.trustonic.rc`
- `/vendor/bin/hw/android.hardware.gatekeeper`
- `/vendor/bin/hw/vendor.trustonic.tee`
- `/vendor/bin/hw/vendor.trustonic.teeregistry`
- `/vendor/etc/init/trustonic.rc`
- `libMcClient.so`, `libTEECommon`, `kmsetkey.trustonic`
- `ro.vendor.mtk_trustonic_tee_support`
- MTK sources: `trustzone/trustonic/.../mobicore/common/410/`

### ELF carving (candidatos)

In `artifacts/vendor_recovery_20261211/carved/`:

- `elf_*_libMcClient_candidate_*.so` (4 candidatos; o maior ~1,5 MiB)

**Limitation:**carving of destroyed filesystem It reconstructs a 'winder. full img` mountable nor guarantees 'mcRegistry`/TA correct. It serves as a proof of presence and for comparison with public firmware.

## Public Firmware (not yet downloaded/validated in workspace)

Compatible family: **Alcatel 3L 2020 (5029Y)** /TCL MT6765 Android 10 `QP1A.190711.020'.

| Source | Notas |
|---|---|
| [romdevelopers — Alcatel_5029Y_RU_…_01007.7z](https://romdevelopers.com/index.php?a=downloads&b=file&id=164283) | ~3,55 GiB; board MT6765; patch 2021-07-05 |
| [AndroidFileHost — Alcatel-3L-2020-5029Y.rar](https://androidfilehost.com/?fid=15664248565197208698) | MD5 citado `97cf376577db29426049bd5546c9ef90` |
| [upfirmware — Tectoy TokyoPro 5029Y](https://upfirmware.com/post/tectoy-on-128gb-tokyopro-5029y) | Aggregating page; **validate** before use |
| GSMHosting logs 5029Y | Build stock `v4F4M-0` (Alcatel); local MDG is `v4FBP-0` (TECTOY) — same QP1A line, different incremental |

**Before using any blob:** validate model/SKU, `super`/`vendor` unpack, ABI arm64, Trustonic presence, and **not** flash userdata/NVRAM. Prefer to extract only 'windor'/`odm' to TWRP.

## Separation of hypotheses

| Hypothesis | Evidence |
|---|---|
| TWRP only failed (fstab) | * ==References====External links== |
| Vendor absent/incompatible | ** Confirmed** — 64 MiB initial zeroed; mount impossible |
| Componentes Trustonic nunca existiram | **Refutada** — strings/ELF no dump |
| Need Stock firmware for full stack | **Probable** — mcRegistry/TAs/services beyond what carving guarantees |

## Next steps (solder)

1. Baixar firmware Alcatel/TECTOY 5029Y `QP1A.190711.020` e validar hash.
2. Extrair `vendor.img` / logical vendor; comparar strings com dump local.
3. If match Trustonic 410 + keymaster 3.0/4.0: prepare experimental integration in the TWRP (Level 7+) ramdisk without automatic flash.
4. Preservar dumps atuais; nunca sobrescrever Level 5/6.
