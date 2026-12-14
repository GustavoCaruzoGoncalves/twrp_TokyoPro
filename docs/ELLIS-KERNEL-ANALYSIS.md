# kernel analysis 4.19 — Motorola moto g pure (`ellis`)

**Date:** 2026-12-11  
* *Insulated search:** `~/android/research/kernel-419-ellis/`
**Policy: ** Read only; no flash; no kernel install in TokyoPro.

---

## Repository identity

| Campo | Valor |
|---|---|
| Kernel | [LineageOS/android_kernel_motorola_mt6765](https://github.com/LineageOS/android_kernel_motorola_mt6765) |
| Branch analisada | **`lineage-24.0`** (only public head on remote) |
| Commit clone | `e557b344c3c1fac2dafd01eee85a29a8aafe2904` (2026-11-27) |
| Linux | **4.19.325** (`Makefile`: VERSION/PATCHLEVEL/SUBLEVEL) |
| Device tree | [LineageOS/android_device_motorola_ellis](https://github.com/LineageOS/android_device_motorola_ellis/tree/lineage-24.0) |
| Common DT | [LineageOS/android_device_motorola_mt6765-common](https://github.com/LineageOS/android_device_motorola_mt6765-common/tree/lineage-24.0) |
| Wiki | [ellis — LOS 24.0, kernel 4.19](https://wiki.lineageos.org/devices/ellis/) |
| Build flags DT | `TARGET_KERNEL_SOURCE := kernel/motorola/mt6765`  
| | `TARGET_KERNEL_CONFIG := motorola/base_defconfig motorola/$(PRODUCT_DEVICE).config` |
| | `TARGET_KERNEL_NO_GCC := true` (LLVM/Clang) |

Local copies of defconfig: `~/android/research/kernel-419-ellis/analysis/`.

---

## Tree origin (fact vs hypothesis)

### Fatos comprovados

1. It is a MediaTek tree ALPS multi-board 4.19**, not a kernel “Only Motorola”:
   - Defconfigs: `k61v1 64 bsp`, **`k62v1 64 bsp`**, `k65v1 64 bsp`, several `* k419 defconfig`, etc.
   - DTS: `k62v1_64_bsp.dts`, `mt6765.dts`, overlays `mt6765-ellis-*`.
2. Build system MTK: `build.config.mtk.aarch64`, `build.config.mtk.aarch64.tiramisu`, `KERNEL_DIR=kernel-4.19`.
3. Plataforma SoC nos configs Motorola/k62: `CONFIG_MTK_PLATFORM="mt6765"`.
4. Connectivity: `CONFIG MTK COMBO CHIP CONSYS 6765=y` → `wlan/core/gen4m` (**in-tree source** of `wlan drv gen4m`).
5. Trustonic: `CONFIG_TRUSTONIC_TEE_SUPPORT=y` no `motorola/base_defconfig`; driver em `drivers/misc/mediatek/gud` + `drivers/tee/gud`.
6. PowerVR: KM source in `drivers/gpu/mediatek/gpu rgx/`; userspace extract uses `gralloc.rogue`, `libIMGegl`, `libPVR*`.

### Technical hypothesis (not proven by ALPS tag in tree)

- The tree derives from BSP MediaTek **kernel-4.19** from the Helio G25 / P22-class generation (shipping API 30/31 in DT), **posterior** to the ALPS Q0 (`alps-mp-q0.mp1`) of TokyoPro (4.9 / Android 10).
- There is no string `alps-mp-q0` in the tree; compatibility with `k62v1 64 bsp` is **structural** (even product name BSP), does not prove generic defconfig drop-in in the TCL hardware.

---

## Defconfig ellis

### Composition

1. **`arch/arm64/configs/motorola/base_defconfig`** (~333 linhas fragment) — SoC/MTK comum.  
2. **'arch/arm64/configs/motorola/ellis.config'** (41 lines) — LCM, camera, touch, Moto projects.

### Trechos relevantes (`base_defconfig`)

| Option | Valor ellis/Moto |
|---|---|
| `CONFIG_MTK_PLATFORM` | `mt6765` |
| `CONFIG_MTK_GPU_VERSION` | `rgx doma m1.11ED5425693` |
| `CONFIG_MTK_GPU_PVR_LEGACY` | y |
| `CONFIG_TRUSTONIC_TEE_SUPPORT` | y |
| `CONFIG_TEE` | y |
| `CONFIG_MTK_COMBO_CHIP_CONSYS_6765` | y (+ BT/GPS/WIFI) |
| `CONFIG_MTK_FM_CHIP` | `MT6631_FM` |
| PMIC | MT6357 |
| Fingerprint | FPC/Goodix MTK TEE (modules) |

### `ellis.config` (board)

- LCM Mot: HX83112A / NT36672A / ILI7806S / NT36525B — **720×1600**
- Imgsensor: `mot_ellis_hi1336`, `ov02b1b`, `sc500cs`, `hi556d`, `gc02m1b`
- == sync, corrected by elderman == @elder man**
- DTBO names: `mt6765-ellis-evb-overlay`, `mt6765-ellis-evt-overlay`
- Charging extras: PD ET7303, USB PD, etc.

### Real resolution of the DDK GPU (critical fact)

In `drivers/gpu/mediatek/gpu rgx/Makefile`, the **2nd token** `doma` selects the directory **`m1.13ED5776728/`**, regardless of the 3rd token `m1.11ED...`.

Folders present in the tree: **m1.13** and several **m1.15** – **no** there is `m1.11*` or `m1.9*` (TokyoPro version stock).

**Consequence:** the KM PowerVR that the ellis *compile* is family **m1.13**; the userspace must marry this generation ( Moto/Lineage blobs), not the DDK **m1.9ED4940716** of the TCL.

---

## Device tree / DTS

| File | Papel |
|---|---|
| `mt6765-ellis-common-overlay.dtsi` | Inclui common Moto + FPS + camera + touch 720×1600 |
| `mt6765-ellis-evb/evt-overlay.dts` | Variantes EVB/EVT |
| `cust_mt6765_touch_ellis_720x1600.dtsi` | GPIO touch (ex.: EINT GPIO10, RST GPIO164) |
| `mt6762-ellis-camera-sensor-overlay.dtsi` | Sensores Mot |
| `k62v1_64_bsp.dts` | Overlay BSP generic (LCM example `nt35695B ...`, **not** Tokyo) |

Charging no overlay ellis: `bq2560x` @ 0x6B/0x3B + `mt6370 chg` — family similar to us observed in TokyoPro (`bq2560x`, `mt6370 pmu` in stock sysfs).

---

## Drivers/modules (in-tree vs owner)

### In-tree (source available on repo)

- Connsys: `wmt` + **`wlan_drv_gen4m`**, bt, gps, fm (`MT6631`)
- Display/LCM Mot panels, imgsensor Mot
- GPU KM PowerVR (m1.13/m1.15), GED, gpufreq
- Trustonic GUD/MobiCore (Kconfig default version**"500"** if not overwritten)
- CCCI/modem support flags (`CONFIG_MTK_MD1_SUPPORT=9` no ellis.config)

### Owner userspace (extract — `mt6765-common` property-files)

- `android.hardware.keymaster@4.1-service.trustonic`
- `mcDriverDaemon`, `libMcClient`, `libMcRegistry`, `libMcGatekeeper`
- `gralloc.rogue`, `libIMGegl`, `libPVR*`, `hwcomposer.mt6765`
- `wmt_launcher` / `wmt_loader`
- init: `tee.rc`, `trustonic.rc`

---

## Relationship with `k62v1 64 bsp defconfig`

**Fact:** the same repo contains `arch/arm64/configs/k62v1 64 bsp defconfig` and `k62v1 64 bsp.dts`.

This defconfig **not** is that of TokyoPro stock (4.9/Q0); it is the fragment **4.19** of the ALPS/Motorola tree:

- GPU string also `m1.11ED5425693` / built path `doma` → m1.13
- LCM/BSP reference magnet (nt35695 / imx230...), irrelevant to TCL
- **No** defines Trustonic in fragment k62 (as opposed to engine/base defconfig)

Useful as proof that MediaTek kept the product name** `k62v1 64 bsp' on line 4.19 — starting point for a `tokyopro. config`, ** not** as Image ready.

---

## Partial conclusion (only ellis)

The ellis kernel 4.19 is a real MT6765 ALPS base**, maintained up to LOS 24.0, with Trustonic + PowerVR + Gen4m in code.  
It is technically the best public reference** found to elevate TokyoPro beyond 4.9 — provided it is treated as **BSP to port**, not as binary drop-in.
