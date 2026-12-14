# Precedentes LineageOS — hardware comparável ao TokyoPro

**Data:** 2026-12-11  
**Pesquisa em:** `~/android/research/lineage-precedents/` (isolada; não altera TWRP/ROM)  
**Política:** sem flash; evidência = wiki oficial, repositórios GitHub/Gerrit, clones locais.

---

## Política oficial LineageOS (kernel legado)

Fontes:

- [Changelog 30](https://www.lineageos.org/Changelog-30/) (LOS 23 / Android 16)
- [Changelog 32](https://lineageos.org/Changelog-32/) (LOS 24 / Android 17)

**Confirmado:**

- Google/AOSP aumentou dependência de **eBPF** moderno.
- Android 16 QPR0 “requires Linux 5.4 and above”; backports 1:1 só bem feitos até ~**4.14**.
- Para kernels **4.4 / 4.9**, LineageOS **só aceita submissões oficiais até LineageOS 22.2 (Android 15)**.
- Existem ports **não oficiais** de 4.4/4.9 em 23.2/24.0; o projeto **recusa** promovê-los a oficiais.
- A partir de 23.2/24.0, builds oficiais exigem kernels com **eBPF 1:1**, build **sem GCC**, etc.

**Implicação:** 4.9 **não** é bloqueio absoluto até A15 no ecossistema Lineage; **é** barreira oficial para A16+.

---

## Precedente A — Motorola moto g pure (`ellis`) ★ mais próximo em SoC+GPU

| Campo | Valor | Evidência |
|---|---|---|
| Modelo | moto g pure | [wiki ellis](https://wiki.lineageos.org/devices/ellis/) |
| SoC | **MediaTek Helio G25 (MT6765)** | wiki |
| GPU | **PowerVR GE8320** | wiki |
| Kernel | **4.19** (não 4.9) | wiki + `android_kernel_motorola_mt6765` |
| Android stock / FW | exige FW Android **12** antes de instalar | `ellis.yml` `before_install` |
| Shipping API (DT) | 30 (device) / common 31 | `device.mk`, `mt6765.mk` |
| Lineage atual | **24.0 (Android 17)** | wiki |
| A/B | sim | `BoardConfigCommon.mk` |
| DT common | [LineageOS/android_device_motorola_mt6765-common](https://github.com/LineageOS/android_device_motorola_mt6765-common/tree/lineage-24.0) `lineage-24.0` | clone local |
| Device | [LineageOS/android_device_motorola_ellis](https://github.com/LineageOS/android_device_motorola_ellis/tree/lineage-24.0) | clone local |
| Kernel repo | [LineageOS/android_kernel_motorola_mt6765](https://github.com/LineageOS/android_kernel_motorola_mt6765) | Gerrit ativo em lineage-24.0 |

### Como avançaram (código)

- Kernel **reconstruído 4.19** a partir de fonte Motorola/MTK, não prebuilt 4.9.
- Vendor **próprio** (extract proprietário + `vendor/motorola/...`), shipping API 30/31 — **não** vendor Android 10 cru.
- HALs ainda majoritariamente **HIDL** no manifest comum: audio **7.0**, keymaster **4.1**, graphics composer/allocator 2.x, camera provider, stack `vendor.mediatek.hardware.*` (pq, mtkpower, mtkradioex, mms…).
- SEPolicy: `device/mediatek/sepolicy_vndr` + dirs Motorola.
- Wi‑Fi Connsys via `/dev/wmtWifi` (mesmo padrão MTK que TokyoPro gen4m).
- AVB habilitado; dynamic partitions; recovery-as-boot A/B.

**Classificação vs TokyoPro:** precedente **parcialmente comparável** (SoC+GPU+MTK HALs). **Não** prova A17 em kernel 4.9 nem em vendor A10.

---

## Precedente B — Samsung Galaxy Tab A7 Lite (`gta7lite` / `gta7litewifi`)

| Campo | Valor | Evidência |
|---|---|---|
| SoC | MT8768T / tratado como **mt6765** | DT + README comunitário |
| GPU | **PowerVR GE8320** (+ blobs `libPVR*`) | `proprietary-files.txt` |
| Kernel | **4.19.325** | `Makefile` clone `gta7lite/android_kernel_samsung_mt6765` |
| Lineage tree | **lineage-22.2 (Android 15)** | [gta7lite/android_device_samsung_mt6765-common](https://github.com/gta7lite/android_device_samsung_mt6765-common/tree/lineage-22.2) |
| Shipping API | 30 (wifi variant) | `device.mk` |
| A/B | false | `BoardConfigCommon.mk` |
| Keymaster | Samsung KM 4.0/4.1 (não Trustonic) | `mt6765.mk` |
| VNDK shims | `libbinder-v32`, `libhidlbase-v32`, etc. | `mt6765.mk` |

**Também:** relatos de **GSI Lineage 21** em hardware real ([srnoth/galaxy-tab-a7-lite-lineageos](https://github.com/srnoth/galaxy-tab-a7-lite-lineageos)) — útil para Treble, não para DT completo.

**Classificação:** PowerVR+MT6765 em **A15** com kernel **4.19** e vendor Samsung reconstruído. Parcialmente comparável; kernel ≠ TokyoPro.

---

## Precedente C — Xiaomi Redmi 6/6A (`certus` / cactus/cereus)

| Campo | Valor | Evidência |
|---|---|---|
| SoC | MT6762 / MT6762m (Helio P22/A22) | README device tree |
| GPU | **PowerVR GE8320** | README |
| Kernel | **4.9.x** (Lotus, releases até **4.9.205**) | [xiaomi-mt6765-devs/android_kernel_xiaomi_mt6765](https://github.com/xiaomi-mt6765-devs/android_kernel_xiaomi_mt6765) |
| Android stock | **8.1** | README |
| Lineage alvo | **lineage-20** (Android 13) | branches `lineage-20.0-*` |
| Patches | org `xiaomi-mt6765-devs` (“LOS 20 patches for Helio A22/P22”) | README histórico (repo patches 404 nesta sessão) |

**Classificação:** melhor precedente **4.9 + PowerVR + família P22** para **LOS 20**. Não há evidência verificável neste ciclo de LOS 21–23 para certus.

---

## Precedente D — Google Pixel 3a (`sargo`) — 4.9 até A15 oficial / A16 não oficial

| Campo | Valor | Evidência |
|---|---|---|
| SoC | Snapdragon 670 (Qualcomm) | wiki |
| Kernel | **4.9** | [sargo.yml](https://github.com/LineageOS/lineage_wiki/blob/main/_data/devices/sargo.yml) |
| Lineage oficial | até **22.2 (Android 15)** | wiki `versions: […, 22.2]` |
| Lineage 23.2 não oficial | **Android 16** em 4.9 com backports | [DEV article + kernel release](https://github.com/xbill9/android_kernel_google_msm-4.9/releases/tag/lineage-23.2-sargo-20261021) |

Backports citados para A16 boot: `MADV_WIPEONFORK`, formato SELinux, opção de mount cgroup; + fixes DT (camera/netd). Vendor blobs de **lineage-22.2**. SELinux enforcing reportado; RIL/BT/áudio **não** todos testados no write-up.

**Classificação:** prova que **4.9 ≠ bloqueio de Android 15 oficial** e que **A16 em 4.9 é possível** com engenharia pesada — em **Qualcomm**, não MTK.

---

## Outros / negativos úteis

| Item | Achado |
|---|---|
| MT6765 oficial com LOS 23+ e kernel 4.9 | **Não encontrado** |
| Gerrit `android_kernel_motorola_mt6765` | Ativo em **lineage-24.0** (4.19) |
| Common kernels LOS (Changelog) | Lista Qualcomm/Amlogic; **sem** linha MT6765 4.9 |
| A34X LOS 23.2 kernel | Dimensity 1080 / **6.6** — irrelevante |

---

## Tabela-resumo

| Device | SoC | GPU | Kernel | Vendor era | LOS máx. evidenciado | Oficial? |
|---|---|---|---|---|---|---|
| ellis | MT6765 | PowerVR | **4.19** | A11/A12 shipping | **24.0 (A17)** | Sim |
| gta7lite | MT6765 | PowerVR | **4.19.325** | ~A11 | **22.2 (A15)** | Não (community DT) |
| certus | MT6762 | PowerVR | **4.9.205** | A8.1 | **20 (A13)** | Não |
| sargo | SDM670 | Adreno | **4.9** | Pixel | **22.2 oficial / 23.2 unoff.** | 22.2 sim |
| TokyoPro | MT6765 | PowerVR | **4.9.190+** | **A10 VNDK29** | (esta pesquisa) | — |

---

## O que reaproveitar no TokyoPro (sem copiar às cegas)

| De | Reaproveitável | Não copiar direto |
|---|---|---|
| ellis / moto mt6765-common | Estrutura DT, sepolicy MTK, FCM Mediatek, padrões Wi‑Fi WMT, lista HALs MTK | Kernel 4.19 Image, vendor blobs, A/B, DTBO Motorola |
| gta7lite | Padrão PowerVR `libPVR*`, VNDK version shims, BoardConfig header v2 MT6765 | Keymaster Samsung, kernel 4.19 Samsung |
| certus / lotus 4.9 | Ideia de manter 4.9 + patches LOS 20 para P22/PowerVR | Defconfig/DTS Xiaomi, blobs MIUI |
| sargo A16 write-up | Lista de **backports userspace/kernel** necessários p/ A16 | Patches Qualcomm msm-4.9 bit-a-bit |
