# Maximum version of viable Android — TokyoPro (5029Y)

**Date:** 2026-12-11  
**Scope:** ROM ** usable daily**, not only image that starts.  
**Proven baseline:** Android 10 stock `v4FBP-0`, kernel **4.9.190+ ** Similar to 'boot.img' FOTA, VNDK vendor **29** Treble/HIDL, Trustonic + PowerVR.

Brother documents:

- `KERNEL-FORENSICS.md`
- `KERNEL-SOURCE-RESEARCH.md`
- `ANDROID-VERSION-COMPATIBILITY.md`
- `VENDOR-TREBLE-ANALYSIS.md`
- `KERNEL-UPGRADE-FEASIBILITY.md`

---

## Tabela consolidada

| Android | Viabilidade | Kernel required | Compatible Vendor | Effort |
|---|---|---|---|---|
| **11** | ** Viable with adaptation** (daily) | Stock 4.9.190+ | A10 / VNDK29 preservar | Low–medium |
| **12** | ** Viable with adaptation** (daily) | Stock 4.9.190+ | A10 preservar | Medium |
| **13** | ** Viable with adaptations**; Daily ** Conditional** | Stock + quirks/backports pontuais | A10 + shims | Medium–high |
| **14** | **Experimental**; diary **not recommended** now | Stock can boot GSI; sustainable Asks kernel ≥5.10 | A10 experimental | Alto |
| **15** | **Not recommended** | Requires kernel update | It requires significant reconstruction | Muito alto |
| **16** | **Exploratory — no real path** | New generation | BSP novo | Proibitivo |

### Qualidade alvo

| | Compila | Boot | Hardware | Journal |
|---|---|---|---|---|
| 11 | ✓ | ✓ | ✓ esperado | **Sim — alvo #1** |
| 12 | ✓ | ✓ |  | **Sim — alvo #2 / longevidade** |
| 13 | ✓ |  | Partial→ok c/ work | Talvez |
| 14 | ✓ GSI | experimental | insufficient evidence | Do not assume |
| 15+ | theoretical | not stable | no | No, no, no. |

---

## Objective responses (briefing section 11)

### 1. What is the exact kernel version?

**Linux 4.9.190+**, `#1 SMP PREEMPT Mon Dec 12 10:30:53 CST 2022`, clang **9.0.3** (5484270 / LLVM 9.0.3svn), `nobody@android-build`, aarch64, plataforma MT6765 / path `mediatek/k62v1_64_bsp`, branch `alps-mp-q0.mp1` / release `…tct.q0mp1.k61v1.64.bsp_P121`.  
**Proven:**identical string on device and 'Image' of 'boot.img' stock.

### 2. Source exists OEM available?

**Not found** for 5029Y/TokyoPro/`v4FBP-0`. SourceForge Alcatel does not list the model. There are ALPS 4.9 Q0 / MT6765 **close**, not equivalent.

### 3. Maximum viable version **Keeping the original kernel**?

For Sustainable Daily Use:** **Android 12** (with A11 as safer ram-up).  
**Android 13** is the realistic ceiling of effort** still in the stock kernel, with more fragility.  
**Android 14** in the same kernel: only as **experiment/GSI**, not as product goal.

### 4. Is Android 14 possible?

- **GSI Boot / proof of concept: **possible in theses (Treble + VNDK isolated); **still without proof** on this device with intact seller in this round.
- **Sustainable daily ROM:** **not** with current evidence; AOSP matrix does not cover 4.9; old HALs/TEE.

### 5. Is Android 15 possible?

**Not realistically** without new kernel ** and** reconstructed vendor. Classification: not recommended.

### 6. Android 16 tem possibilidade real?

**No** in the current technical horizon (empty exploratory).

### 7. Precisamos atualizar o kernel?

- For the first usable Custom ROM (A11–A12):****no**.  
- For ** Continuous security at 4.9:** desirable (backports) when there is source.  
- For **A14+ “of truth”:** **Yes** (new generation) — today unviable.

### 8. Precisamos reconstruir o vendor?

- For Community A11–A13: **no******preserve**seller/ODM stock.  
- Para A15+ ou compliance AOSP moderna: **sim**, significativamente.

### 9. Best compatibility ratio × effort × longevity?

**Android 12 (Lineage 19.1 ou equivalente) sobre vendor A10 + kernel stock**, com fase 0 em **GSI A11/A12** para validar HALs.  
Alternativa mais conservadora: **Android 11** primeiro se quiser minimizar surpresas.

### 10. Arquitetura da primeira Custom ROM?

```
boot : kernel+ramdisk stock (prebuild 4.9.190+) [do not replace at first]
vendor    : stock v4FBP-0 (extract → vendor/tectoy/TokyoPro)
odm       : stock
system : Lineage/AOSP 11 or 12 OR GSI arm64 for smoking
product : according to chosen tree
vbmeta : flags consistent with unlocked (already orange)
recovery : TWRP L6 (emergency); do not mix BoardConfig ROM↔TWRP
```

Workspace: `~/android/rom` according to `CUSTOM-ROM-ROADMAP. md`.
Suggested tree: **LineageOS 19.1 (A12)** or **18.1 (A11)** — not A15.

---

## Non-destructive experiments (validation)

Executed in this investigation:

- [x] `uname` / `/proc/version` / `/proc/config.gz` / `/proc/modules`
- [x] Unpack `boot.img` + comparison banner Image ↔ live
- [x] DTB/DTBO parse (ADT big-endian)
- [x] VINTF vendor + lshal + build.prop
- [x] VNDK isolation (`ld.config.29.txt`)
- [x] GPL Search / source candidates

Pendentes (ainda **sem** flash):

- [ ] Extrair lista completa de strings LCM/touch/imgsensor do `Image` vs trees Q0
- [ ] Mount proprietary extract on `~/android/rom/vendor/tectoy/TokyoPro` (files only on PC)
- [ ] Diff IKCONFIG stock × ALPS candidate defconfig (when cloned)
- [ ] Smoke **future** (with authorisation): GSI A11/A12 **system only**, vendor intact — outside the scope of this session

* *Forbidden at this stage: ** boot/windor/super flash, wipe, factory reset, kernel switch on the device.

---

## Final recommendation (no artificial optimism)

The technical limit **honest** of TokyoPro, with what exists today (kernel 4.9.190+ OEM closed + vendor A10 HIDL/Trustonic/PowerVR), is:

1. **Solid floor:** Android 10 stock (already validated).  
2. **Recommended daily ceiling:** **Android 12**.  
3. **Effort ceiling still in the stock kernel:** **Android 13** (acceptance more bugs and maintenance).  
4. **In addition (14+):** only with project class change ( kernel + port BSP source), not as linear evolution of the current ROM.

We do not limit the project “out of fear”: we limit it by the real coupling** kernel↔modules ConnysYSTEE↔GPU and by the OEM source absence**. The Treble architecture opens** A11–A12 in a sustainable way; **not**turns the device into GKI A15 platform.
