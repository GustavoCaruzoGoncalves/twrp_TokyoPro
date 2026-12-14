# Análise do kernel 4.19 — Motorola moto g pure (`ellis`)

**Data:** 2026-12-11  
**Pesquisa isolada:** `~/android/research/kernel-419-ellis/`  
**Política:** somente leitura; sem flash; sem instalar kernel no TokyoPro.

---

## Identidade do repositório

| Campo | Valor |
|---|---|
| Kernel | [LineageOS/android_kernel_motorola_mt6765](https://github.com/LineageOS/android_kernel_motorola_mt6765) |
| Branch analisada | **`lineage-24.0`** (única head pública no remoto) |
| Commit clone | `e557b344c3c1fac2dafd01eee85a29a8aafe2904` (2026-11-27) |
| Linux | **4.19.325** (`Makefile`: VERSION/PATCHLEVEL/SUBLEVEL) |
| Device tree | [LineageOS/android_device_motorola_ellis](https://github.com/LineageOS/android_device_motorola_ellis/tree/lineage-24.0) |
| Common DT | [LineageOS/android_device_motorola_mt6765-common](https://github.com/LineageOS/android_device_motorola_mt6765-common/tree/lineage-24.0) |
| Wiki | [ellis — LOS 24.0, kernel 4.19](https://wiki.lineageos.org/devices/ellis/) |
| Build flags DT | `TARGET_KERNEL_SOURCE := kernel/motorola/mt6765`  
| | `TARGET_KERNEL_CONFIG := motorola/base_defconfig motorola/$(PRODUCT_DEVICE).config` |
| | `TARGET_KERNEL_NO_GCC := true` (LLVM/Clang) |

Cópias locais de defconfig: `~/android/research/kernel-419-ellis/analysis/`.

---

## Origem da árvore (fato vs hipótese)

### Fatos comprovados

1. É uma **árvore MediaTek ALPS multi-board 4.19**, não um kernel “só Motorola”:
   - Defconfigs: `k61v1_64_bsp`, **`k62v1_64_bsp`**, `k65v1_64_bsp`, vários `*_k419_defconfig`, etc.
   - DTS: `k62v1_64_bsp.dts`, `mt6765.dts`, overlays `mt6765-ellis-*`.
2. Build system MTK: `build.config.mtk.aarch64`, `build.config.mtk.aarch64.tiramisu`, `KERNEL_DIR=kernel-4.19`.
3. Plataforma SoC nos configs Motorola/k62: `CONFIG_MTK_PLATFORM="mt6765"`.
4. Connectivity: `CONFIG_MTK_COMBO_CHIP_CONSYS_6765=y` → `wlan/core/gen4m` (**fonte in-tree** do `wlan_drv_gen4m`).
5. Trustonic: `CONFIG_TRUSTONIC_TEE_SUPPORT=y` no `motorola/base_defconfig`; driver em `drivers/misc/mediatek/gud` + `drivers/tee/gud`.
6. PowerVR: fonte KM em `drivers/gpu/mediatek/gpu_rgx/`; userspace extract usa `gralloc.rogue`, `libIMGegl`, `libPVR*`.

### Hipótese técnica (não comprovada por tag ALPS no tree)

- A árvore deriva de BSP MediaTek **kernel-4.19** da geração Helio G25 / P22-class (shipping API 30/31 no DT), **posterior** ao ALPS Q0 (`alps-mp-q0.mp1`) do TokyoPro (4.9 / Android 10).
- Não há string `alps-mp-q0` no tree; a compatibilidade com `k62v1_64_bsp` é **estrutural** (mesmo nome de produto BSP), não prova drop-in do defconfig genérico no hardware TCL.

---

## Defconfig ellis

### Composição

1. **`arch/arm64/configs/motorola/base_defconfig`** (~333 linhas fragment) — SoC/MTK comum.  
2. **`arch/arm64/configs/motorola/ellis.config`** (41 linhas) — LCM, câmera, touch, projetos Moto.

### Trechos relevantes (`base_defconfig`)

| Opção | Valor ellis/Moto |
|---|---|
| `CONFIG_MTK_PLATFORM` | `mt6765` |
| `CONFIG_MTK_GPU_VERSION` | `rgx doma m1.11ED5425693` |
| `CONFIG_MTK_GPU_PVR_LEGACY` | y |
| `CONFIG_TRUSTONIC_TEE_SUPPORT` | y |
| `CONFIG_TEE` | y |
| `CONFIG_MTK_COMBO_CHIP_CONSYS_6765` | y (+ BT/GPS/WIFI) |
| `CONFIG_MTK_FM_CHIP` | `MT6631_FM` |
| PMIC | MT6357 |
| Fingerprint | FPC/Goodix MTK TEE (módulos) |

### `ellis.config` (board)

- LCM Mot: HX83112A / NT36672A / ILI7806S / NT36525B — **720×1600**
- Imgsensor: `mot_ellis_hi1336`, `ov02b1b`, `sc500cs`, `hi556d`, `gc02m1b`
- Touch: Himax MMI, Ilitek V3 MMI, NT36xxx MMI — **não Focaltech fts**
- DTBO names: `mt6765-ellis-evb-overlay`, `mt6765-ellis-evt-overlay`
- Charging extras: PD ET7303, USB PD, etc.

### Resolução real do DDK GPU (fato crítico)

Em `drivers/gpu/mediatek/gpu_rgx/Makefile`, o **2º token** `doma` seleciona o diretório **`m1.13ED5776728/`**, independentemente do 3º token `m1.11ED…`.

Pastas presentes no tree: **m1.13** e vários **m1.15** — **não** há `m1.11*` nem `m1.9*` (versão do TokyoPro stock).

**Consequência:** o KM PowerVR que o ellis *compila* é da família **m1.13**; o userspace deve casar com essa geração (blobs Moto/Lineage), não com o DDK **m1.9ED4940716** do TCL.

---

## Device tree / DTS

| Arquivo | Papel |
|---|---|
| `mt6765-ellis-common-overlay.dtsi` | Inclui common Moto + FPS + camera + touch 720×1600 |
| `mt6765-ellis-evb/evt-overlay.dts` | Variantes EVB/EVT |
| `cust_mt6765_touch_ellis_720x1600.dtsi` | GPIO touch (ex.: EINT GPIO10, RST GPIO164) |
| `mt6762-ellis-camera-sensor-overlay.dtsi` | Sensores Mot |
| `k62v1_64_bsp.dts` | Overlay BSP genérico (LCM exemplo `nt35695B_…`, **não** Tokyo) |

Charging no overlay ellis: `bq2560x` @ 0x6B/0x3B + `mt6370_chg` — família semelhante a nós observados no TokyoPro (`bq2560x`, `mt6370_pmu` no sysfs stock).

---

## Drivers / módulos (in-tree vs proprietário)

### In-tree (fonte disponível no repo)

- Connsys: `wmt` + **`wlan_drv_gen4m`**, bt, gps, fm (`MT6631`)
- Display/LCM Mot panels, imgsensor Mot
- GPU KM PowerVR (m1.13/m1.15), GED, gpufreq
- Trustonic GUD/MobiCore (versão Kconfig default **"500"** se não sobrescrita)
- CCCI/modem support flags (`CONFIG_MTK_MD1_SUPPORT=9` no ellis.config)

### Proprietário userspace (extract — `mt6765-common` proprietary-files)

- `android.hardware.keymaster@4.1-service.trustonic`
- `mcDriverDaemon`, `libMcClient`, `libMcRegistry`, `libMcGatekeeper`
- `gralloc.rogue`, `libIMGegl`, `libPVR*`, `hwcomposer.mt6765`
- `wmt_launcher` / `wmt_loader`
- init: `tee.rc`, `trustonic.rc`

---

## Relação com `k62v1_64_bsp_defconfig`

**Fato:** o mesmo repo contém `arch/arm64/configs/k62v1_64_bsp_defconfig` e `k62v1_64_bsp.dts`.

Esse defconfig **não** é o do TokyoPro stock (4.9/Q0); é o fragmento **4.19** da árvore ALPS/Motorola:

- GPU string também `m1.11ED5425693` / build path `doma` → m1.13
- LCM/imgsensor de referência BSP (nt35695 / imx230…), irrelevantes para TCL
- **Não** define Trustonic no fragmento k62 (ao contrário do `motorola/base_defconfig`)

Útil como prova de que MediaTek manteve o **nome de produto** `k62v1_64_bsp` na linha 4.19 — ponto de partida para um `tokyopro.config`, **não** como Image pronta.

---

## Conclusão parcial (só ellis)

O kernel 4.19 do ellis é uma **base ALPS MT6765 real**, mantida até LOS 24.0, com Trustonic + PowerVR + gen4m em código.  
É **tecnicamente a melhor referência pública** encontrada para elevar o TokyoPro além do 4.9 — desde que se trate como **BSP a portar**, não como binary drop-in.
