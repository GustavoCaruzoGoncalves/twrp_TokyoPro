# Hardware analysis

## SoC

- Confirmed via props/connsys: **MT6765** (Helio P35), chipid `0x6765`.
- `ro.boot.hardware=mt6762` / `TARGET BOOTLOADER BOARD NAME=MT6762` — MT676x family board name/variant;==References====External links==
- CPU ABI: arm64-v8a + armeabi-v7a; variant cortex-a53.
- GPU/EGL: mtk.

## Memory / Storage

- eMMC (`mmcblk0`) tamanho reportado ~118 GiB (`0x1D1EC00000`).
- userdata ~110 GiB.
- super ~4.47 GiB.

## Display / input

- `ro.sf.lcd_density=320` → tema TWRP `portrait_hdpi`.
- Touch Focaltech.
- Status bar offsets in the old DT (`TW Y OFFSET=54`) — revalidate after 1st boot.

## Audio / connectivity (context)

- Wi‑Fi/BT Connsys; FM mt6631.
- USB: `musb-hdrc`, configfs, ADB.

## TEE / crypto

- Microtrust / teei presente no ramdisk legado (`recovery/root/vendor/thh`, `teei_daemon`).
- FBE aes-256-xts in fstab; decrypt TWRP not yet validated in this project.

## Commercial equivalence

TECOY ON 5029Y  Use it as a reference, not as an absolute identity without GPT dump.
