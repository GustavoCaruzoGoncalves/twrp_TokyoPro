# firmware & Image Analysis

Atualizado: 2026-12-11

## Used fonts (read only)

| Source | Uso | Trust |
|---|---|---|
| `artifacts/ref_IvanIsOK_twrp371_recovery.img` | Recovery TWRP 3.7.1 / twrp-12.1 reference | High (public binary + SHA) |
| 'artifacts/stock dump k62v1/boot.img' | Boot eng `k62v1 64 bsp` of the dump GitHub Android-FW-Dumps | Average (even MTK project; **not** physical TECTOY device dump) |
| LK `getvar` no TokyoPro | Real size/partitions | Alta |
| Dump romdevelopers 5029Y RU (3.55 GB) | Full Stock Candidate | Still ** not downloaded** (source to be validated) |

**Important:** GitHub's 'boot.img' is `full k62v1 64 bsp-eng` (userdebug), not necessarily bit-a-bit identical to the boot of TECTY ON `v4FBP-0'. Serves to compare **Format/offsets/platform**, not as proof of equality with the flash of the device.

## Structural comparison

| Campo | Stock dump `boot.img' | IvanIsOK `recovery.img` |
|---|---|---|
| SHA-256 | `0e7ad2e3…f92f909` | `eced7064…bb3dce31` |
| File size | 33554432 (32 MiB) | 33554432 (32 MiB) |
| header_version | 2 | 2 |
| page_size | 2048 | 2048 |
| kernel_addr | 0x40080000 | 0x40080000 |
| implicit basis | 0x40078000 | 0x40078000 |
| ramdisk_addr | 0x51b00000 | 0x51b00000 |
| tags_addr | 0x47880000 | 0x47880000 |
| kernel_size | 9623551 | **9793194** (≠) |
| kernel SHA | `bf747980…` | `e0d40b7c…` (≠) |
| ramdisk_size | 809272 | **19206286** |
| os_version | 10.0.0 / 2020-08 | 12.0.0 / 2099-12 |
| cmdline | `bootopt=… buildvariant=userdebug` | `bootopt=… buildvariant=user JRD_VERSION_MARK_R4FAY0Y0CX00 buildvariant=eng` |
| recovery_dtbo | **0** | **51614** |
| dtb_size | 97249 | 104406 |
| dtb_addr | **0x47880000** | **0x41f78000** |
| dtb SHA | `d9684b0b…` | `a7fc23fd…` (≠) |
| AVB footer | sim | sim |
| AVB role | boot (typical) | descriptor **`recovery`** |

Ambos: blob de kernel estilo `Image.gz` + DTB anexado (`d00dfeed` no fim do blob) **e** `dtb` separado no header v2 (formato Android DT table `d7b7ab1e`).

## Content of Ramdisk IvanIsOK (proven)

- `ro.product.system.device=k62v1_64_bsp`
- `ro.board.platform=mt6765` / `ro.product.board=MT6765`
- `ro.build.version.release=12`, flavor `omni_k62v1_64_bsp-eng`
- `ro.build.display.id=… 16.1.0 SP2A.220405.004 eng.ivan.20260127…` → TWRP **12.1 / 3.7.x** tree
- Init: `init.recovery.mt6765.rc` **e** `init.recovery.mt6762.rc`
- Binary: ‘system/bin/recovery’ (~2.1 MiB)

## AVB na imagem IvanIsOK

```
AVBf @ EOF-64
original_image_size = 29161472
vbmeta_offset = 29163520
vbmeta_size = 2368
vbmeta magic = AVB0
descriptors incluem: "recovery", fingerprint props, os_version 16.1.0, patch 2099-12-31
avbtool 1.2.0 / test-keys (eng build)
```

## Partition recovery on device (LK)

Confirmed bootloader fastboot:

- `partition-size:recovery: 0x2000000` (32 MiB)
- `partition-size:recovery2: 0x2000000`
- Same size of reference image → fits exactly.

## LK of the physical apparatus

```
version-bootloader: k62v1_64_bsp-679521d-20211220110450-20221212103120
secure: no
warranty: no
oem lks = 0
unlocked: yes
is-userspace: no
product: k62v1_64_bsp
```
