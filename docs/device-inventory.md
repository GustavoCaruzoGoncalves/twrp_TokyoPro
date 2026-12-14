# Inventário do dispositivo — TECTOY ON (TokyoPro)

Data da coleta: 2026-12-11  
Serial: `EYDYTOAQAYLROBWO`  
Modo no momento da coleta: **fastbootd** (`is-userspace: yes`)

## Identidade confirmada no aparelho

| Campo | Valor | Fonte |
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

## Identidade cruzada (props do dump incluído em `system.prop`)

> Nota: `system.prop` do repositório antigo é um dump de `getprop` (não um propfile limpo). Trata-se de evidência histórica do software instalado, não necessariamente do estado atual da sessão.

| Campo | Valor |
|---|---|
| Modelo comercial | TECTOY_5029Y |
| Código | 5029Y |
| CU / SKU | 5029Y-GB7TBRF2 / `5029Yeu5029ytectoy_dsds` |
| Fabricante | TCL |
| Marca boot | TECTOY |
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

## Partições visíveis em fastbootd

Expostas com tamanho:

| Partição | Tamanho | Logical | A/B |
|---|---:|---|---|
| boot | 0x2000000 (32 MiB) | não | não |
| boot2 | 0x2000000 (32 MiB) | não | não |
| super | 0x11D800000 (~4.47 GiB) | não | não |
| system | 0xD28BC000 | sim | não |
| vendor | 0x21400000 | sim | não |
| odm | 0x18A000 | sim | não |
| userdata | 0x1B880FBE00 | não | não |
| cache | 0x1B000000 | não | não |
| metadata | 0x2000000 | não | não |
| md_udc | 0x1800000 | não | não |
| logo | 0x2000000 | não | não |
| para | 0x100000 | não | não |
| mmcblk0 | 0x1D1EC00000 (~118 GiB eMMC) | — | — |

## Partições NÃO expostas / não abríveis em fastbootd

Tentativas de `getvar partition-size:*` falharam com `Could not open partition` ou `Invalid partition` para, entre outras:

`recovery`, `recovery2`, `vendor_boot`, `init_boot`, `dtbo`, `vbmeta`, `vbmeta_system`, `misc`, `lk`, `lk2`, `tee*`, `preloader`, `nvram`, `persist`, `seccfg`, etc.

Isso **não prova ausência** dessas partições no flash. O scatter de dispositivos 5029Y/MT6765 (`k62v1_64_bsp`) documenta `recovery` física de 32 MiB. Em fastbootd (userspace) muitas partições bootloader-only simplesmente não são publicadas.

## Capacidade de dump via fastboot

- `fastboot fetch` **não suportado** (`Unable to get max-fetch-size`).
- Backup de `boot`/`recovery` exigirá **sistema com root**, **mtkclient (BROM/preloader)** ou firmware oficial.

## Estado da conexão após incidente

Em 2026-12-11, um comando de diagnóstico executou acidentalmente `fastboot reboot recovery`. Em seguida o TokyoPro deixou de aparecer em `adb`/`fastboot`. O único `VID_0E8D` residual no PC é o adaptador Bluetooth RZ616 (`PID_0616`), **não** o telefone.

Ação necessária: religar o aparelho em **fastboot** (Vol− + Power) ou **sistema com ADB**.

## Referência externa relevante

- Device tree / TWRP 3.7.1 para Alcatel 3L 2020 / 5029Y: https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-
- Imagem de referência baixada: `artifacts/ref_IvanIsOK_twrp371_recovery.img`
- SHA-256: `eced7064c26f76c999ecb68b005e9611e4c891ff301bae5e13738827bb3dce31`
