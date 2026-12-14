# Compatibilidade TWRP — TokyoPro

## Hardware alvo

- TECTOY ON / TECTOY 5029Y / Alcatel 3L 2020 (family 5029)
- Codinome: TokyoPro / projeto MTK `k62v1_64_bsp`
- SoC: MT6765 (hardware string mt6762)
- Kernel: 4.9
- Boot image: header v2, page 2048, recovery 32 MiB

## Base recomendada

| Option | Pros | Contras | Decision |
|---|---|---|---|
| Omni twrp-9.0 (repo atual) | Already referenced in the old script | APIs antigas; offsets/DT inconsistentes | **Rejeitada** |
| TWRP AOSP twrp-12.1 | Port IvanIsOK confirms boot no 5029Y | Need WSL + sync | ** Chosen** |
| TWRP mais novo (14+) | Mais recente | Less validation in this SoC/kernel 4.9 | Evaluate after 1st boot |

## Existing door evidence

IvanIsOK reporta TWRP 3.7.1 funcional no Alcatel 5029Y (mesmo codinome TokyoPro):

- Touch, display, ADB, sideload, mounts, zip install
- Decrypt /data not yet validated

Local reference image: `artifacts/ref IvanIsOK twrp371 recovery.img`.

## Kernel prebuild of this repo vs reference

| | This repo `prebuild/Image.gz-dtb` | IvanIsOK `prebuilt/kernel` |
|---|---|---|
| Tamanho | 9800629 | 9793194 |
| SHA-256 | 32A8E905…E1E205 | E0D40B7C…711AD9F |
| Formato | gzip Image + DTB anexado (magic `1f8b`) | kernel raw usado com dtb.img separado |

**Conclusion: ** are not the same artifact. The modern tree uses separate kernel + `dtb.img` + `dtbo.img' (correct v2 header).

## Caminho de bring-up (atualizado)

1. ~~Reconnect to LK fastboot~~ — done (`k62v1 64 bsp`, recovery 32 MiB).
2. ~~`fastboot boot` IvanIsOK~~ — **transfer OK / Booting OKAY, but NOT started TWRP** (returned to LK ~45 s). See `boot-failure-diagnosis.md'.
3. Build own recovery twrp-12.1 aligned with IvanIsOK (`omni k62v1 64 bsp` / TokyoPro + prebuilds header v2).
4. Future diagnostic experiment: temporary image without AVB footer “recovery” / signed as boot — still via fastboot boot.
5. Only then consider flash in 'recovery' **Dump read-only SHA-256 of the device (`pre-flash-checklist.md`).
