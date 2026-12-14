# Compatibilidade Custom ROM — MT6765 × TokyoPro

**Date:** 2026-12-11  
**Objective:** Crossing precedents MT6765/P22 with the TokyoPro stock and evaluating three strategies.

Baseline TokyoPro (fatos — `docs/KERNEL-FORENSICS.md`, `VENDOR-TREBLE-ANALYSIS.md`):

- Kernel **4.9.190+** stock, clang 9.0.3, ALPS `q0.mp1`, `k62v1_64_bsp`
- Vendor **A10 / VNDK 29**, HIDL, Treble, VNDK isolated
- GPU **PowerVR RGX** (`m1.9ED4940716` / libs `libIMGegl`/`libPVR*`)
- TEE **Trustonic 410** + keymaster@4.0-service.trustonic
- Dynamic partitions, **not A/B**
- No OEM source published

---

## Side-by-side comparison

| Aspecto | TokyoPro | ellis (Moto) | gta7lite (Samsung) | certus (Xiaomi) |
|---|---|---|---|---|
| SoC | MT6765 | MT6765 G25 | MT8768T/mt6765 | MT6762 P22 |
| GPU | PowerVR | PowerVR GE8320 | PowerVR GE8320 | PowerVR GE8320 |
| Kernel ROM | 4.9.190+ | **4.19** | **4.19.325** | **4.9.205** |
| kernel font | No, no, no. | Sim (LOS) | Sim (community) | Sim (lotus) |
| Vendor base | A10 VNDK29 | ~A11/12 shipping 30/31 | ~A11 + shims | MIUI A8.1 → rebuild |
| TEE/KM | Trustonic 410 | KM 4.1 HIDL (Moto/MTK) | Samsung KM | (MIUI stack) |
| A/B | No, no, no. | Sim | No, no, no. | No, no, no. |
| LOS teto evid. | — | **24.0** | **22.2** | **20** |

---

## O que os precedentes ensinam tecnicamente

### Framework ↔ Vendor

- Treble + VNDK isolation (TokyoPro: **sim**) permite system mais novo.
- Devices that have reached A15+ **They stayed on the untouched A10 vendor: extract + shims (`libbinder-v32` on Samsung) + shipping API updated.
- HIDL remains viable until A17 in ellis (audio 7.0, KM 4.1) — **Total IDL is not a prerequisite**, but versions of HAL rise.

### Kernel

- MT6765 “moderno” na Lineage = **4.19** com Connsys gen4m ainda presente (patches Gerrit wlan).
- 4.9 only supported **LoS 20** clearly in the PowerVR/P22 family (certus) and **LoS 22.2** in Qualcomm (sargo).
- binderfs/namespaces: TokyoPro stock does not have; long-patched sargo trees have what it takes for A15.

### Graphics / PowerVR

- Blobs `libPVR*` + composer 2.1 are the common standard (Samsung property-files).
- Reutilize TokyoPro** blobs with new framework is the short path; mixing PVR from another OEM = high risk.

### Trustonic

- No precedent MT6765 Loud LOS uses exactly Trustonic 410 documented as in the TCL.
- Samsung/Moto use their own KM stacks.
- **TokyoPro's biggest specific obstacle** to climb version without breaking FBE.

---

## Three strategies

### A. LineageOS sobre kernel 4.9 original + vendor stock

| | |
|---|---|
| Ideia | boot/kernel/seller stock; system Lineage |
| Viabilidade | **High** to LOS 18.1–19.1; **average** to 20; ** Low–average** to 21+ |
| Effort | Low-mode (DT + overlays + sepolicy) |
| Riscos | Denials SELinux; RIL/camera/TEE; FBE |
| Dependencies | Integrity vendor; TWRP; extract props |
| Precedentes | Certus Treble in the apparatus itself |
| Limitations | Out matrix “comfortable” A14+; no eBPF backports |

**Expected diary:** A11–A12 solid; A13 possible with fighting bugs.

### B. Kernel 4.9 with backports

| | |
|---|---|
| Ideia | Manter major 4.9; portar BPF/MADV/cgroup/SELinux/features A15–A16 |
| Viabilidade | ** Average** *if* there is ALPS tree Q0; **low**without source |
| Effort | Alto |
| Riscos | Quebra `.ko` Connsys / Trustonic / PowerVR ABI |
| Dependencies | LPG or ALPS next + build modules |
| Precedentes | sargo msm-4.9 → 22.2 oficial / 23.2 unoff.; lotus 4.9.205 |
| Limitations | LOS oficial para 4.9 para em **22.2**; A16 fica unoff. |

**Expected diary:** A13–A15 *se* backports and hardware validation close; A16 only experimental.

### C. Port / kernel update (target 4.19 family MT6765)

| | |
|---|---|
| Ideia | Base `android_kernel_motorola_mt6765` ou Samsung 4.19 + DT TokyoPro |
| Viabilidade | ** Low–average** (precedent SoC+GPU exists; port TCL is another product) |
| Effort | **Muito alto** |
| Riscos | Modem, display, Trustonic, touch, imgsensor, DTBO |
| Dependencies | Engenharia DT a partir de DTB stock; possivelmente blobs re-linkados |
| Precedentes | ellis → A17; gta7lite → A15 |
| Limitations | It is not “connect a defconfig”; it is rewrite board support |

**Expected diary: ** Only way with precedent MT6765 to **A15–A17**.

---

## Reusable patches/shims (with check)

| Origem | Candidato a estudo | Compulsory verification |
|---|---|---|
| moto mt6765-common | `device/mediatek/sepolicy_vndr`, FCM Mediatek, init `fstab.mt6765`, Wi‑Fi WMT props | Partitions A/B vs non-A/B TokyoPro |
| gta7lite | Lista `libPVR*`, VNDK versioned libs, BoardConfig header v2 offsets | Offsets ramdisk/tags ≠ TokyoPro stock |
| sargo write-up | Checklist backports A16 | Only after source 4.9 bootable |
| certus | Abordagem LOS 20 em 4.9 PowerVR | Board/DT completamente diferente |

**No** copy: `Image`, DTBO, vendor blobs, Trustonic firmware, modem `md1img` from another device.

---

## Major TokyoPro obstacles (ordered)

1. **No kernel source OEM** (block B and C).  
2. **Trustonic 410 + FBE** (precedentes altos usam outros KM).  
3. **Vendor A10** vs shipping 30/31 dos ports A15+.  
4. **Connsys gen4m `.ko`** acoplados ao Image 4.9.190.  
5. **PowerVR userspace** version-locked ao kernel/ION/M4U MTK.  
6. LOS Policy: **A16 official** requires eBPF that 4.9 stock does not have.
