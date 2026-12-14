# kernel source search — TokyoPro / 5029Y

**Date:** 2026-12-11  
* *Objective:** locate OEM source corresponding to kernel **4.9.190+** / `alps-mp-q0.mp1` / `k62v1 64 bsp` of stock `v4FBP-0`.
**Politics:** research and comparison; **No indiscriminate download or kernel replacement on the device.

---

## Main result

| Pergunta | Resposta |
|---|---|
| Source OEM **Exact** of TokyoPro / 5029Y-GB7TBRF2 published? | **Not found** (until this date) |
| GPL Alcatel/TCL com pacote `5029Y` / `TokyoPro`? | **Not listed** on SourceForge Alcatel Mobile |
| Next ALPS base exists? | **Yes** (various Community trees MT6761/65) |
| Pode-se assumir que “qualquer MT6765 4.9” serve? | ** No** |

---

## Identity the source needs to marry

Comprovado em `docs/KERNEL-FORENSICS.md`:

- Linux **4.9.190+**
- Build **2022-12-12 CST**, clang **9.0.3**
- `CONFIG_MTK_PLATFORM=mt6765`
- Path `mediatek/k62v1_64_bsp`
- Branch prop: `alps-mp-q0.mp1`
- Release: `alps-mp-q0.mp1-V1_tct.q0mp1.k61v1.64.bsp_P121`
- GPU PowerVR RGX `m1.9ED4940716`
- Trustonic TEE 410
- DTBO feature; not A/B
- Modules: `wlan drv gen4m`, WMT, fpsgo

Any candidate must be validated against: **defconfig/IKCONFIG**, **DTS/DTBO**, **GPU/TEE** version, **Touch/Camera drives**, **ABI of `.ko` Connys**.

---

## Repository / sources investigated

### 1. Alcatel Mobile (SourceForge) — OEM oficial esperado

- URL: https://sourceforge.net/projects/alcatel/files/
- Mantenedores: `jrdcom`, `tctdeveloper`
- * *Fact:** public listing **does not contain**`5029Y`, `TokyoPro`, `k62v1` or package dated to `v4FBP-0` (2022-12).
- There are releases from other models (e.g.: 5048Y, 5003, 5033...), which proves that TCL/Alcatel** has published** GPL kernels for some SKUs — but ** not ours.

### 2. TCL Mobile (SourceForge)

- Projeto associado ao mesmo ecossistema TCT.
- **No evidence** package 5029Y/TokyoPro in the name scan in this session.

### 3. firmware dumps `k62v1 64 bsp` (not source)

| Repo | What is it? | Utilidade |
|---|---|---|
| [Android-FW-Dumps/alps_k62v1_64_bsp_dump](https://github.com/Android-FW-Dumps/alps_k62v1_64_bsp_dump) | Dump eng ALPS A10 | Format/partitions; **not** kernel source |
| [Redmi-MT6765/alps_k62v1_64_bsp_dump](https://github.com/Redmi-MT6765/alps_k62v1_64_bsp_dump) | Idem | Platform reference |

Fingerprint typical of these dumps: `alps/full k62v1 64 bsp/.../mp1V91221` — **

### 4. Trees kernel 4.9 MT676x (candidatos de base)

| Candidato | Scope | Compatibilidade com TokyoPro |
|---|---|---|
| [mediatek-android-development/android_kernel_mediatek_mt6761-62-4.9](https://github.com/mediatek-android-development/android_kernel_mediatek_mt6761-62-4.9) | ALPS 4.9 MT6761/63/65 | * *Possible base**; not built TCT 2022-12; review DTS/GPU/TEE |
| [deletescape/mtk-t-alps-release-q0-kernel-4.9](https://github.com/deletescape/mtk-t-alps-release-q0-kernel-4.9) | ALPS Q0 4.9 | Branch **q0** aligned to the name `alps-mp-q0.mp1`; yet **not** is the TCT drop `P121` |
| [deadman96385/android_kernel_zte_mt6761](https://github.com/deadman96385/android_kernel_zte_mt6761) | ZTE MT6761 + DTS k61v1 | Next family name TCT `k61v1`; SoC/board**different** — reference only |
| GPL Alcatel 5059D (MT6739 4.4) | Outro SoC | Irrelevante como base |

### 5. Device tree / Community TWRP

- [IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-](https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-) — **recovery prebuild** does not publish kernel source OEM.
- Useful for recovery; ** does not solve GPL of the system kernel.

### 6. AOSP / Android Common Kernel

- `android-4.9` / merges up to 4.9.190 exist in ACK history.
- **No** include BSP MediaTek (display, CCCI, Connsys, Trustonic, PowerVR, imgsensor).
- Serves for **diff of CVE/LTS**, not as drop-in.

---

## Criteria for acceptance of a candidate

Before compiling or flashing (future with permission only):

1. ‘uname’/reconstructed banner  + Next date ** or** justified.
2. Diff de `/proc/config.gz` stock vs `.config` candidato (especialmente GPU, TEE, FBE, binder, Connsys).
3. DTS/DTBO: overlay stock (`dtbo entry0.dtb`) applicable or equivalent.
4. Modules `wlan drv gen4m` / `wmt drv` link against symbols of the new `Image'.
5. Trustonic 410 + keymaster Trustonic continuam operacionais.
6. Do not reuse blobs from another SKU (5028/5129) without validating sensors/LCM/NFC.

---

## Recommended strategy (source)

**Ordem:**

1. **Solicitar / monitorar** release GPL TCL/Alcatel para 5029Y (SourceForge + suporte).
2. Meanwhile, treat as a work base a tree **ALPS Q0 4.9** + port **selective** of DTS from the DTB/DTBO stock (reverse device tree engineering), **without** replace the device boot until validation in build host.
3. Usar o kernel **prebuilt stock** para a primeira Custom ROM (framework + vendor stock).
4. Only invest in kernel build when there is concrete goal (backport, fix, module) and regression suite.

---

## Facts vs. hypotheses

| Tipo | Content |
|---|---|
| Fato | There is no 5029Y package on the SourceForge Alcatel list consulted |
| Fato | Kernel stock casa com branch naming `alps-mp-q0.mp1` + produto `k62v1_64_bsp` |
| Hypothesis | A generic Q0 + DT tree from stock can generate Boostable image after medium–high effort |
| Hypothesis | TCL can also publish drop under another regional file name/SKU |
| Risco | Portar de Redmi/ZTE MT6765 “parecido” breaks PowerVR/Trustonic/camera silently |

---

## Next non-destructive steps

- [ ] Catalog drivers strings (touch, LCM, imgsensor) in ‘Image’ stock vs three candidates (diff of symbols).
- [ ] Request GPL source formally from TCL/TECTOY citing model + CUREF.
- [ ] Maintain `artifacts/kernel-forensics/` as comparison oracle.
