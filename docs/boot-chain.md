# Boot chain — TokyoPro (TECTOY ON / 5029Y)

## MediaTek typical chain (confirmed by platform)

```
Power-on → Preloader → LK (lk/lk2) → boot.img OU recovery.img → kernel 4.9 → ramdisk
```

On the apparatus:

- SoC efetivo: **MT6765** (alias hardware `mt6762` / board `MT6765`).
- Kernel stock: **4.9**.
- Boot image **header version 2** (kernel + ramdisk + recovery dtbo + separate dtb) — provided in the reference image IvanIsOK.
- AVB 1.1 presente no dump de props; bootloader reporta `unlocked: yes` em fastbootd.

## Relevant boot modes

| Mode | How to enter (typical) | Remarks |
|---|---|---|
| Sistema | normal boot | Pode ser GSI + vendor stock |
| fastboot (LK) | Vol− + Power | Displays more partitions than fastbootd |
| fastbootd | `adb reboot fastboot` / userspace | `is-userspace:yes`; few partitions |
| recovery | Vol+ after reboot / recovery button | Guia XDA: **evitar** `fastboot reboot recovery` se recovery estiver quebrada |
| BROM / preloader | cabo + teclas / power-off USB | Usado por mtkclient para dump |

## Analysis of reference recovery (IvanIsOK 3.7.1)

File: `artifacts/ref IvanIsOK twrp371 recovery.img`
SHA-256: `eced7064c26f76c999ecb68b005e9611e4c891ff301bae5e13738827bb3dce31`

| Campo | Valor |
|---|---|
| magic | ANDROID! |
| header_version | 2 |
| kernel_size | 9793194 |
| kernel_addr | 0x40080000 |
| ramdisk_size | 19206286 |
| ramdisk_addr | 0x51b00000 (= base 0x40078000 + offset 0x11a88000) |
| tags_addr | 0x47880000 (= base + 0x07808000) |
| page_size | 2048 |
| recovery_dtbo_size | 51614 |
| dtb_size | 104406 |
| cmdline | `bootopt=64S3,32N2,64N2 buildvariant=user JRD_VERSION_MARK_R4FAY0Y0CX00 buildvariant=eng` |

## Old device tree problems from this repository

1. Omni base **twrp-9.0** — incompatible with real state (winder Q/ kernel 4.9 header v2).
2. ‘PLATFORM VERSION’ redefined several times (9.0.0 → 127 → 29).
3. Use `Image.gz-dtb` (DTB attached) ** and** `BOARD BOOTIMG HEADER VERSION := 2` + DTBO — hybrid model inconsistent with the modern tree IvanIsOK (`kernel` + `dtb.img` + `dtbo.img``).
4. `BOARD_BUILD_SYSTEM_ROOT_IMAGE := true` provavelmente incorreto para dynamic partitions Android 10.
5. Declara recovery no fstab, mas o build antigo assume fluxo Omni 9.
6. `system. prop` is raw getprop dump (includes GSI Android 14), inadequate as recovery props.

## Boot strategy for testing

1. Prefer `fastboot boot recovery. img` ** in bootloader LK** (does not take support; test).
2. If temporary boot fails, only then consider flash in 'recovery' ** After backup**.
3. Do not record `preloader`, `lk`, `tee`, `nvram`, `seccfg`, `persist`.
4. Avoid 'fastboot reboot recovery' until there is known recovery good (eliction of incident 2026-12-11).

## Basic Decision TWRP (provisional)

Alinhar com a porta comprovada no mesmo codinome/hardware:

- Manifest: 'minimal-manifest-twrp' branch **`twrp-12.1`** (AOSP), not Omni 9.
- Device tree: evolve from this repo + reference IvanIsOK (`device/tcl/k62v1 64 bsp`).
- Kernel: prebuilt do 5029Y (header v2 + dtb/dtbo separados).

## Difference LK fastboot vs fastbootd (confirmed 2026-12-11)

| | Bootloader (LK) | fastbootd (userspace) |
|---|---|---|
| `is-userspace` | **no** | yes |
| `product` | **k62v1_64_bsp** | TokyoPro |
| `recovery` | **visible** (0x2000000) | does not open |
| `dtbo`/`vbmeta`/`lk` | visible | no |
| `max-download-size` | 0x8000000 (128 MiB) | 0x20000000 (512 MiB) |

Logs: `logs/fastboot-lk-getvar-all.txt` vs `logs/fastboot-getvar-all-*.txt`.
