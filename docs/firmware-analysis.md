# Análise de firmware e imagens

Atualizado: 2026-12-11

## Fontes usadas (somente leitura)

| Fonte | Uso | Confiança |
|---|---|---|
| `artifacts/ref_IvanIsOK_twrp371_recovery.img` | Recovery TWRP 3.7.1 / twrp-12.1 de referência | Alta (binário público + SHA) |
| `artifacts/stock_dump_k62v1/boot.img` | Boot eng `k62v1_64_bsp` do dump GitHub Android-FW-Dumps | Média (mesmo projeto MTK; **não** dump do aparelho TECTOY físico) |
| LK `getvar` no TokyoPro | Tamanhos/partições reais | Alta |
| Dump romdevelopers 5029Y RU (3.55 GB) | Candidato a stock completo | Ainda **não baixado** (procedência a validar) |

**Importante:** o `boot.img` do GitHub é `full_k62v1_64_bsp-eng` (userdebug), não necessariamente bit-a-bit idêntico ao boot do TECTOY ON `v4FBP-0`. Serve para comparar **formato/offsets/plataforma**, não como prova de igualdade com o flash do aparelho.

## Comparação estrutural

| Campo | Stock dump `boot.img` | IvanIsOK `recovery.img` |
|---|---|---|
| SHA-256 | `0e7ad2e3…f92f909` | `eced7064…bb3dce31` |
| Tamanho arquivo | 33554432 (32 MiB) | 33554432 (32 MiB) |
| header_version | 2 | 2 |
| page_size | 2048 | 2048 |
| kernel_addr | 0x40080000 | 0x40080000 |
| base implícita | 0x40078000 | 0x40078000 |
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
| AVB role | boot (típico) | descriptor **`recovery`** |

Ambos: blob de kernel estilo `Image.gz` + DTB anexado (`d00dfeed` no fim do blob) **e** `dtb` separado no header v2 (formato Android DT table `d7b7ab1e`).

## Conteúdo do ramdisk IvanIsOK (comprovado)

- `ro.product.system.device=k62v1_64_bsp`
- `ro.board.platform=mt6765` / `ro.product.board=MT6765`
- `ro.build.version.release=12`, flavor `omni_k62v1_64_bsp-eng`
- `ro.build.display.id=… 16.1.0 SP2A.220405.004 eng.ivan.20260127…` → TWRP **12.1 / 3.7.x** tree
- Init: `init.recovery.mt6765.rc` **e** `init.recovery.mt6762.rc`
- Binário: `system/bin/recovery` (~2.1 MiB)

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

## Partição recovery no aparelho (LK)

Confirmado em fastboot do bootloader:

- `partition-size:recovery: 0x2000000` (32 MiB)
- `partition-size:recovery2: 0x2000000`
- Mesmo tamanho da imagem de referência → cabe exatamente.

## LK do aparelho físico

```
version-bootloader: k62v1_64_bsp-679521d-20211220110450-20221212103120
secure: no
warranty: no
oem lks = 0
unlocked: yes
is-userspace: no
product: k62v1_64_bsp
```
