# Roadmap — kernel 4.19 on TokyoPro (ellis reference)

**Date:** 2026-12-11  
**Scope:** research/engineering planning. ** No** compile/install experimental Image on the device at this stage.  
**Workspace research:** `~/android/research/kernel-419-ellis/`
**Docs:** `ELLIS-KERNEL-ANALYSIS.md`, `MT6765-KERNEL-419-PORTABILITY.md`

---

## Objective conclusions

### 1. Is ellis kernel 4.19 technically usable?

**Yes, as BSP base** — not as Image/DT drop-in.

**Facts: ** Even SoC MT6765, PowerVR, Trustonic no tree, gen4m in-tree, defconfig/DTS `k62v1 64 bsp` present, official product up to LOS 24.0.

### 2. What part of the tree can be reused?

| Reusable | Do not reuse direct |
|---|---|
| `android_kernel_motorola_mt6765` core MT6765 | `ellis.config` / overlays Mot |
| Connsys**source**gen4m/WMT/BT/GPS/FM | Vendor blobs Mot no lugar do TCL |
| GPU KM path `gpu_rgx` (doma→m1.13) | Assumir UM TCL m1.9 |
| GUD Trustonic + KM 4.1 standards (as reference) | tee.img / version 410 without validation |
| Infra build LLVM (`TARGET_KERNEL_NO_GCC`) | BoardConfig A/B recovery-as-boot |
| Ideias de `motorola/base_defconfig` (COMBO_6765, MT6357, TEE) | LCM/touch/camera Mot |

Recommended method: **(strategy 2)**from tree + `k62v1`/`base` configs, create **`tokyopro. config` + DTS Tokyo**, using ellis only as proof and checklist.

### 3. Which drivers are incompatible?

- **LCM** Tokyo (`tokyo_ft8006*`, `ili9881h/82n`) — ausentes no tree.  
- **Touch Focaltech `fts_ts`** — ellis usa Himax/Ilitek/NT36.  
- **Imgsensor** TCL vs Mot — listas disjuntas.  
- **GPU userspace m1.9** vs KM **m1.13** do tree.  
- **Trustonic 410** stock vs driver/default **500** / KM 4.1 Mot.  
- **`.ko` Connsys 4.9** — incompatible with 4.19 (rebuild mandatory).  
- **Fingerprints / sensores / audio board** — DT e blobs board-specific.

### 4. Is there enough source to rebuild the drivers?

| Ask. | Enough source? |
|---|---|
| Kernel SoC + Connsys gen4m + GPU KM m1.13 + Trustonic GUD | **Sim** (repo Lineage) |
| LCM / touch / camera Tokyo | **No** on tree ellis — precise GPL TCL, 4.9 OEM port, or engineering from DTB/IKCONFIG |
| UM PowerVR casado com m1.13 | Extract Mot/ellis **ou** outro DDK; TCL m1.9 insuficiente |
| tee firmware 410 | Stock torque; alignment with new GUD**incorrect** |

### 5. How much work would it take?

**Bring-up full device: ** High/multi-phase (see estimate at 'MT6765-KERNEL-419-PORTABILITY.md').  
It is not a shortcut to “just switch system to A15”; it is the ** heavy prerequisite** for roof type ellis.

### 6. Is it more feasible to carry the ellis or build on another MediaTek base?

**Build on the same tree MediaTek 4.19 (repo Lineage), without inheriting board Mot** — is the cleanest way.  

Alternativas:

- Samsung `gta7lite` 4.19.325: also PowerVR/MT6765, but Samsung Keymaster (worse for Trustonic).  
- Stay at 4.9 + backports: blocked by the OEM** Lack of source TokyoPro.

**ellis** remains the best proof of concept** and source of configs Trustonic+PVR+gen4m.

### 7. Would the port allow Android 15/16 in a sustainable way?

| Version | Com 4.19 port maduro + vendor adequado | Only 4.19 + Seller A10 |
|---|---|---|
| **15 (LOS 22)** | **Yes, sustainable in thesis** (precedent family MT6765; LOS policy accepts 4.19) | Fragile |
| **16 (LOS 23)** | ** Possible** if eBPF/tree features meet LOS requirement; officiality depends on Charter | No, no, no. |
| **17 (LOS 24)** | **There is precedent** (ellis); requires modern vendor/HALs, not only kernel | No, no, no. |

Kernel 4.19 **removes the structural block** that 4.9.190 imposes on official A15+ line; It eliminates Trustonic, GPU UM, camera, RIL or the work of vendor.

---

## Roadmap proposto (sem flash)

### Step R1 — Inventory (now / continuous)

- [x] Clonar kernel + DT ellis  
- [x] Mapear defconfig / GPU / TEE / gen4m / k62v1  
- [ ] Extract from DTB/DTBO/IKCONFIG TokyoPro: pinmux touch, LCM name, regulators → draft `tokyopro. dtsi` **Research/ only**  
- [ ] Diff `motorola/base_defconfig` × `/proc/config.gz` TokyoPro (script)

### Step R2 — Work Tree (research only)

- Fork local de `kernel_motorola_mt6765` → branch `tokyopro-wip`  
- Adicionar `arch/arm64/configs/motorola/tokyopro.config` (LCM/touch/cam placeholders)  
- * *No**genrate boot.img for the device until explicit authorisation

### Step R3 — Go/no-go decision

Criteria for investing in real ring-up:

1. Concrete plan for LCM+fts (source or port).  
2. PVR ONE strategy (Mot vs. other).  
3. Trustonic Strategy 410 (keep tee stock vs upgrade).  
4. Accepting that seller A10 is not enough for A16/A17.

### Etapa R4 — Produto Android (paralelo)

Enquanto R1–R3: **ROM A11–A13 no kernel 4.9 stock** (`REVISED-ANDROID-CEILING.md`).  
4.19 is **ceiling rail**, not blockage of the first ROM.

---

## Separation fact / hypothesis / no proof

| Tipo | Content |
|---|---|
| **Fato** | ellis = MT6765 + PowerVR + Trustonic tree + gen4m + LOS 24.0 + kernel 4.19.325 |
| **Fato** | Tree contains `k62v1 64 bsp defconfig` / `.dts` |
| **Fato** | GPU build `doma` → m1.13; TokyoPro stock = m1.9 |
| **Fato** | LCM/touch/camera ellis ≠ TokyoPro |
| **Hypothesis** | Port 4.19 + new vendor → Sustainable A15 at TokyoPro |
| **Hypothesis** | tee.img 410 opera com GUD do tree 4.19 |
| * * No proof * | Image 4.19 already boota display TokyoPro |
| * * No proof * | Blobs PVR Mot funcionam bit-a-bit no GE8320 TCL |

---

## Resposta operacional

- **Approvable: ** Yes, as base**.  
- **Next useful step: ** inventory DT TokyoPro → `tokyopro. config` no search tree.  
- **Do not do it now: ** kernel flash 4.19, mix vendor Mot, abandon track A12 on 4.9.  
- **Ceiling if the port matures:** Android **15** sustainable as a realistic goal; **16/17** aligned with the previous ellis **only with vendor/HALs to the height.
