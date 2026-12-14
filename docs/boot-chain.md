# Boot chain — TokyoPro (TECTOY ON / 5029Y)

## Cadeia típica MediaTek (confirmada por plataforma)

```
Power-on → Preloader → LK (lk/lk2) → boot.img OU recovery.img → kernel 4.9 → ramdisk
```

No aparelho:

- SoC efetivo: **MT6765** (alias hardware `mt6762` / board `MT6765`).
- Kernel stock: **4.9**.
- Boot image **header version 2** (kernel + ramdisk + recovery_dtbo + dtb separados) — comprovado na imagem de referência IvanIsOK.
- AVB 1.1 presente no dump de props; bootloader reporta `unlocked: yes` em fastbootd.

## Modos de boot relevantes

| Modo | Como entrar (típico) | Observação |
|---|---|---|
| Sistema | boot normal | Pode ser GSI + vendor stock |
| fastboot (LK) | Vol− + Power | Expõe mais partições que fastbootd |
| fastbootd | `adb reboot fastboot` / userspace | `is-userspace:yes`; poucas partições |
| recovery | Vol+ após reboot / botão recovery | Guia XDA: **evitar** `fastboot reboot recovery` se recovery estiver quebrada |
| BROM / preloader | cabo + teclas / power-off USB | Usado por mtkclient para dump |

## Análise da recovery de referência (IvanIsOK 3.7.1)

Arquivo: `artifacts/ref_IvanIsOK_twrp371_recovery.img`  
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

## Problemas do device tree antigo deste repositório

1. Base Omni **twrp-9.0** — incompatível com o estado real (vendor Q / kernel 4.9 header v2).
2. `PLATFORM_VERSION` redefinido várias vezes (9.0.0 → 127 → 29).
3. Usa `Image.gz-dtb` (DTB anexado) **e** `BOARD_BOOTIMG_HEADER_VERSION := 2` + DTBO — modelo híbrido inconsistente com a árvore moderna IvanIsOK (`kernel` + `dtb.img` + `dtbo.img`).
4. `BOARD_BUILD_SYSTEM_ROOT_IMAGE := true` provavelmente incorreto para dynamic partitions Android 10.
5. Declara recovery no fstab, mas o build antigo assume fluxo Omni 9.
6. `system.prop` é dump bruto de getprop (inclui GSI Android 14), inadequado como props de recovery.

## Estratégia de boot para testes

1. Preferir `fastboot boot recovery.img` **no bootloader LK** (não assume suporte; testar).
2. Se `boot` temporário falhar, só então considerar flash em `recovery` **após backup**.
3. Não gravar `preloader`, `lk`, `tee`, `nvram`, `seccfg`, `persist`.
4. Evitar `fastboot reboot recovery` até haver recovery conhecida boa (lição do incidente 2026-12-11).

## Decisão de base TWRP (provisória)

Alinhar com a porta comprovada no mesmo codinome/hardware:

- Manifest: `minimal-manifest-twrp` branch **`twrp-12.1`** (AOSP), não Omni 9.
- Device tree: evoluir a partir deste repo + referência IvanIsOK (`device/tcl/k62v1_64_bsp`).
- Kernel: prebuilt do 5029Y (header v2 + dtb/dtbo separados).

## Diferença LK fastboot vs fastbootd (confirmada 2026-12-11)

| | Bootloader (LK) | fastbootd (userspace) |
|---|---|---|
| `is-userspace` | **no** | yes |
| `product` | **k62v1_64_bsp** | TokyoPro |
| `recovery` | **visível** (0x2000000) | não abre |
| `dtbo`/`vbmeta`/`lk` | visíveis | não |
| `max-download-size` | 0x8000000 (128 MiB) | 0x20000000 (512 MiB) |

Logs: `logs/fastboot-lk-getvar-all.txt` vs `logs/fastboot-getvar-all-*.txt`.
