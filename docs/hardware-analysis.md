# Análise de hardware

## SoC

- Confirmado via props/connsys: **MT6765** (Helio P35), chipid `0x6765`.
- `ro.boot.hardware=mt6762` / `TARGET_BOOTLOADER_BOARD_NAME=MT6762` — variante/nome de board da família MT676x; **não contradiz** MT6765.
- CPU ABI: arm64-v8a + armeabi-v7a; variant cortex-a53.
- GPU/EGL: mtk.

## Memória / armazenamento

- eMMC (`mmcblk0`) tamanho reportado ~118 GiB (`0x1D1EC00000`).
- userdata ~110 GiB.
- super ~4.47 GiB.

## Display / input

- `ro.sf.lcd_density=320` → tema TWRP `portrait_hdpi`.
- Touch Focaltech (nó PHH `fts_gesture_mode`).
- Offsets de status bar no DT antigo (`TW_Y_OFFSET=54`) — revalidar após 1º boot.

## Áudio / conectividade (contexto)

- Wi‑Fi/BT Connsys; FM mt6631.
- USB: `musb-hdrc`, configfs, ADB.

## TEE / crypto

- Microtrust / teei presente no ramdisk legado (`recovery/root/vendor/thh`, `teei_daemon`).
- FBE aes-256-xts no fstab; decrypt TWRP ainda não validado neste projeto.

## Equivalência comercial

TECTOY ON 5029Y ≡ família Alcatel 3L 2020 (5029*) / projeto `k62v1_64_bsp`. Use como referência, não como identidade absoluta sem GPT dump.
