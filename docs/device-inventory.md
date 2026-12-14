# Device inventory — TECOY ON (TokyoPro)

Data da coleta: 2026-12-11  
Serial: `EYDYTOAQAYLROBWO`  
Mode at the time of collection: **fastbootd**(`is-userspace: yes`)

## Identity confirmed on the device

| Campo | Valor | Source |
|---|---|---|
| product | TokyoPro | `fastboot getvar product` |
| serialno | EYDYTOAQAYLROBWO | `fastboot getvar all` |
| unlocked | yes | `fastboot getvar unlocked` |
| secure | yes | `fastboot getvar all` |
| version (fastboot protocol) | 0.4 | `fastboot getvar version` |
| version-bootloader | unknown | fastboot |
| slot-count | 0 (sem A/B) | fastboot |
| current-slot | (vazio) | fastboot |
| max-download-size | 0x20000000 (512 MiB) | fastboot |

## Cross identity (dump props included in `system.prop`)

> Note: `system. prop` from the old repository is a 'getprop' dump (not a clean propfile). This is historical evidence of the software installed, not necessarily the current state of the session.

| Campo | Valor |
|---|---|
| Modelo comercial | TECTOY_5029Y |
| Code | 5029Y |
| CU / SKU | 5029Y-GB7TBRF2 / `5029Yeu5029ytectoy_dsds` |
| Fabricante | TCL |
| Boot tag | TECTOY |
| Codinome | TokyoPro |
| Board | MT6765 |
| Hardware (boot) | mt6762 |
| Plataforma MediaTek | MT6765 (`ro.vendor.mediatek.platform`) |
| ChipID Connsys | 0x6765 |
| Kernel | 4.9 |
| first_api_level | 29 (Android 10) |
| Vendor stock | Android 10 / QP1A.190711.020 / `v4FBP-0` |
| System no dump | GSI TrebleDroid Android 14 (`treble_arm64_bgN`) |
| Density | 320 |
| Dynamic partitions | true |
| AVB | 1.1; verity enforcing no dump |
| Criptografia | FBE (`ro.crypto.type=file`) |
| Touch (PHH) | Focaltech (`fts_gesture_mode`) |

## Fastbootd visible partitions

Expostas com tamanho:

| Partition | Tamanho | Logical | A/B |
|---|---:|---|---|
| boot | 0x2000000 (32 MiB) | no | no |
| boot2 | 0x2000000 (32 MiB) | no | no |
| super | 0x11D800000 (~4.47 GiB) | no | no |
| system | 0xD28BC000 | sim | no |
| vendor | 0x21400000 | sim | no |
| odm | 0x18A000 | sim | no |
| userdata | 0x1B880FBE00 | no | no |
| cache | 0x1B000000 | no | no |
| metadata | 0x2000000 | no | no |
| md_udc | 0x1800000 | no | no |
| logo | 0x2000000 | no | no |
| para | 0x100000 | no | no |
| mmcblk0 | 0x1D1EC00000 (~118 GiB eMMC) | — | — |

## Partitions NOT exposed / not open in fastbootd

Tentativas de `getvar partition-size:*` falharam com `Could not open partition` ou `Invalid partition` para, entre outras:

`recovery`, `recovery2`, `vendor_boot`, `init_boot`, `dtbo`, `vbmeta`, `vbmeta_system`, `misc`, `lk`, `lk2`, `tee*`, `preloader`, `nvram`, `persist`, `seccfg`, etc.

This does not prove the absence of these partitions in the flash. The 5029Y/MT6765 device scatter (`k62v1 64 bsp`) documents 32 MiB physical recovery. In fastbootd (userspace) many bootloader-only partitions are simply not published.

## Capacidade de dump via fastboot

- 'fastboot fetch' **Not supported** (`Unable to get max-fetch-size`).
- Backup of `boot`/`recovery` will require **system with root**, **mtkclient (BROM/preloader)**or official firmware.

## Connection status after incident

In 2026-12-11, a diagnostic command accidentally executed 'fastboot rebound'. Then TokyoPro stopped appearing in `adb`/`fastboot'. The only residual 'VID 0E8D' on PC is the Bluetooth RZ616 adapter (`PID 0616`), **not** the phone.

Required action: Reconnect the device in **fastboot** (Vol− + Power) or **system with ADB**.

## Relevant external reference

- Device tree / TWRP 3.7.1 para Alcatel 3L 2020 / 5029Y: https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-
- Downloaded reference image: `artifacts/ref IvanIsOK twrp371 recovery.img`
- SHA-256: `eced7064c26f76c999ecb68b005e9611e4c891ff301bae5e13738827bb3dce31`
