# LineageOS precedents — hardware comparable to TokyoPro

**Date:** 2026-12-11  
**Search in:** `~/android/research/lineage-precedents/` (isolated; does not change TWRP/ROM)  
**Policy:** no flash; evidence = official wiki, GitHub/Gerrit repositories, local clones.

---

## Official Policy LineageOS (Legacy Kernel)

Sources:

- [Changelog 30](https://www.lineageos.org/Changelog-30/) (LOS 23 / Android 16)
- [Changelog 32](https://lineageos.org/Changelog-32/) (LOS 24 / Android 17)

**Confirmed:**

- Google/AOSP increased dependence on modern **eBPF**.
- Android 16 QPR0 “Linux requirements 5.4 and vault”; 1:1 backports only well done up to ~**4.14**.
- For kernels **4.4 / 4.9**, LineageOS **only accepts official submissions until LineageOS 22.2 (Android 15)**.
- There are unofficial ports** from 4.4/4.9 on 23.2/24.0; the project**refuses** to promote them to officers.
- A partir de 23.2/24.0, builds oficiais exigem kernels com **eBPF 1:1**, build **sem GCC**, etc.

**Implication:** 4.9 ** not** is absolute blockage up to A15 in the Lineage ecosystem; ** is** official barrier to A16+.

---

## Previous A — Motorola moto g pure (`ellis`) ★ nearest in SoC+GPU

| Campo | Valor | Evidence |
|---|---|---|
| Modelo | moto g pure | [wiki ellis](https://wiki.lineageos.org/devices/ellis/) |
| SoC | **MediaTek Helio G25 (MT6765)** | wiki |
| GPU | **PowerVR GE8320** | wiki |
| Kernel | **4.19** (not 4.9) | wiki + `android_kernel_motorola_mt6765` |
| Android stock / FW | requires FW Android **12** before installing | `ellis.yml` `before_install` |
| Shipping API (DT) | 30 (device) / common 31 | `device.mk`, `mt6765.mk` |
| Lineage atual | **24.0 (Android 17)** | wiki |
| A/B | sim | `BoardConfigCommon.mk` |
| DT common | [LineageOS/android_device_motorola_mt6765-common](https://github.com/LineageOS/android_device_motorola_mt6765-common/tree/lineage-24.0) `lineage-24.0` | clone local |
| Device | [LineageOS/android_device_motorola_ellis](https://github.com/LineageOS/android_device_motorola_ellis/tree/lineage-24.0) | clone local |
| Kernel repo | [LineageOS/android_kernel_motorola_mt6765](https://github.com/LineageOS/android_kernel_motorola_mt6765) | Gerrit ativo em lineage-24.0 |

### How did they advance (code)

- Kernel **Reconstructed 4.19** from Motorola/MTK source, not prebuild 4.9.
- Vendor**own** (extract owner + `vendor/motorola/...`), shipping API 30/31 — **not** Android vendor 10 raw.
- HALs ainda majoritariamente **HIDL** no manifest comum: audio **7.0**, keymaster **4.1**, graphics composer/allocator 2.x, camera provider, stack `vendor.mediatek.hardware.*` (pq, mtkpower, mtkradioex, mms…).
- SEPolicy: `device/mediatek/sepolicy_vndr` + dirs Motorola.
- Wi-Fi Connys via `/dev/wmtWifi` (even MTK standard that TokyoPro gen4m).
- AVB enabled; dynamic partitions; recovery-as-boot A/B.

**Classification vs TokyoPro:** precedent **partially comparable** (SoC+GPU+MTK HALs). ** No** proof A17 in kernel 4.9 or in A10 vendor.

---

## Precedente B — Samsung Galaxy Tab A7 Lite (`gta7lite` / `gta7litewifi`)

| Campo | Valor | Evidence |
|---|---|---|
| SoC | MT8768T / tratado como **mt6765** | DT + Community README |
| GPU | **PowerVR GE8320** (+ blobs `libPVR*`) | `proprietary-files.txt` |
| Kernel | **4.19.325** | `Makefile` clone `gta7lite/android_kernel_samsung_mt6765` |
| Lineage tree | **lineage-22.2 (Android 15)** | [gta7lite/android_device_samsung_mt6765-common](https://github.com/gta7lite/android_device_samsung_mt6765-common/tree/lineage-22.2) |
| Shipping API | 30 (wifi variant) | `device.mk` |
| A/B | false | `BoardConfigCommon.mk` |
| Keymaster | Samsung KM 4.0/4.1 (not Trustonic) | `mt6765.mk` |
| VNDK shims | `libbinder-v32`, `libhidlbase-v32`, etc. | `mt6765.mk` |

**Also: ** Reports of GSI Lineage 21** in real hardware ([srnoth/galaxy-tab-a7-lite-lineageos](https://github.com/srnoth/galaxy-tab-a7-lite-lineageos) — useful for Treble, not for complete DT.

**Classification:** PowerVR+MT6765 in **A15** with kernel **4.19** and rebuilt Samsung vendor. Partially comparable; kernel 

---

## Precedente C — Xiaomi Redmi 6/6A (`certus` / cactus/cereus)

| Campo | Valor | Evidence |
|---|---|---|
| SoC | MT6762 / MT6762m (Helio P22/A22) | README device tree |
| GPU | **PowerVR GE8320** | README |
| Kernel | **4.9.x** (Lotus, releases up to **4.9.205**) | [xiaomi-mt6765-devs/android_kernel_xiaomi_mt6765](https://github.com/xiaomi-mt6765-devs/android_kernel_xiaomi_mt6765) |
| Android stock | **8.1** | README |
| Lineage alvo | **lineage-20** (Android 13) | branches `lineage-20.0-*` |
| Patches | org `xiaomi-mt6765-devs` (“LOS 20 patches for Helio A22/P22”) | Historical README (repo patches 404 in this session) |

**Classification:** Best precedent **4.9 + PowerVR + family P22** for **LOS 20**. There is no verifiable evidence in this cycle of LOS 21–23 for certus.

---

## Previous D — Google Pixel 3a ('sargo`) — 4.9 until official A15 / unofficial A16

| Campo | Valor | Evidence |
|---|---|---|
| SoC | Snapdragon 670 (Qualcomm) | wiki |
| Kernel | **4.9** | [sargo.yml](https://github.com/LineageOS/lineage_wiki/blob/main/_data/devices/sargo.yml) |
| Lineage oficial | up to **22.2 (Android 15)** | wiki `versions: […, 22.2]` |
| Unofficial Lineage 23.2 | **Android 16** em 4.9 com backports | [DEV article + kernel release](https://github.com/xbill9/android_kernel_google_msm-4.9/releases/tag/lineage-23.2-sargo-20261021) |

Backports quoted for A16 boot: `MADV WIPEONFORK`, SELinux format, mount cgroup option; + DT fixes (camera/netd). Vendor blobs of **lineage-22.2**. SELinux hanging reported; RIL/BT/audio **not all tested in write-up.

**Classification:** proves that **4.9 

---

## Other useful / negatives

| Item | Achado |
|---|---|
| MT6765 oficial com LOS 23+ e kernel 4.9 | **Not found** |
| Gerrit `android_kernel_motorola_mt6765` | Ativo em **lineage-24.0** (4.19) |
| Common kernels LOS (Changelog) | Lista Qualcomm/Amlogic; **sem** linha MT6765 4.9 |
| A34X LOS 23.2 kernel | Dimensity 1080 / **6.6** — irrelevante |

---

## Summary table

| Device | SoC | GPU | Kernel | Vendor era | LOS max. evidenced | Oficial? |
|---|---|---|---|---|---|---|
| ellis | MT6765 | PowerVR | **4.19** | A11/A12 shipping | **24.0 (A17)** | Sim |
| gta7lite | MT6765 | PowerVR | **4.19.325** | ~A11 | **22.2 (A15)** | No (community DT) |
| certus | MT6762 | PowerVR | **4.9.205** | A8.1 | **20 (A13)** | No, no, no. |
| sargo | SDM670 | Adreno | **4.9** | Pixel | **22.2 oficial / 23.2 unoff.** | 22.2 sim |
| TokyoPro | MT6765 | PowerVR | **4.9.190+** | **A10 VNDK29** | (this search) | — |

---

## What to reuse on TokyoPro (without blind copying)

| De | Reusable | Do not copy directly |
|---|---|---|
| ellis / moto mt6765-common | Structure DT, MTK sepolicy, FCM Mediatek, WMT Wi-Fi standards, MTK HALs list | Kernel 4.19 Image, vendor blobs, A/B, DTBO Motorola |
| gta7lite | PowerVR standard `libPV*`, VNDK version shims, BoardConfig header v2 MT6765 | Keymaster Samsung, kernel 4.19 Samsung |
| certus / lotus 4.9 | Ideia de manter 4.9 + patches LOS 20 para P22/PowerVR | Defconfig/DTS Xiaomi, blobs MIUI |
| sargo A16 write-up | List of backports userspace/kernel** required p/ A16 | Patches Qualcomm msm-4.9 bit-a-bit |
