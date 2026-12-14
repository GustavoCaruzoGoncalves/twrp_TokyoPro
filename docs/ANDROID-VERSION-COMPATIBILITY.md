# Compatibilidade Android 11–16 × TokyoPro (kernel 4.9.190+ / vendor VNDK 29)

**Date:** 2026-12-11  
**Device Premise: ** Kernel **4.9.190+ ** Stock, vendor **A10 / VNDK 29** HIDL, Treble + VNDK isolated, first api level 29, PowerVR + Trustonic, not A/B, dynamic partitions.

This document ** does not** only use the kernel number. Cross: AOSP requirements (launch/feature kernels, VINTF, HALs), real status of the vendor/kernel, and community practice (GSI/Lineage/PHH) — always separating ** Compile / boot / hardware / daily use**.

---

## Matriz oficial AOSP (kernels *suportados* para plataforma)

Source: [Android common kernels](https://source.android.com/docs/core/architecture/kernel/android-common) (GKI/ACK matrix).

| Android | Kernels listados como suportados/testados (ACK/GKI) | 4.9 na matriz? |
|---|---|---|
| 12 | android12-5.10 | ** No** |
| 13 | 5.10 / 5.15 | ** No** |
| 14 | 5.10 / 5.15 / 6.1 | ** No** |
| 15 | 5.10 / 5.15 / 6.1 / 6.6 | ** No** |
| 16 | 5.10 … 6.12 | ** No** |

Notas AOSP relevantes:

- Android 14+: **5.4 deixou de ser suportado** para a plataforma (release notes).
- Launch historical kernels A11: Typically **4.14 / 4.19/ 5.4** (not 4.9 as new launch).
- Devices ** already released** with old kernel can *receive framework upgrade* via Treble ** without** entering the GKI matrix – this is OEM/community path, not “launch certification”.

**Interpretation for us:** 4.9.190+ **No** is a kernel of launch/feature for A12+. This** does not** automatically prohibit Community GSI/ROM; ** prohibit** want full AOSP compliance and increases backport debt.

---

## Observed kernel interfaces vs modern requirements

| Interface / feature | TokyoPro agora | Pressure per version |
|---|---|---|
| Classic Binder (`/dev/binder{,hw,vnd}`) | Sim | Base OK A10–A13 GSI |
| binderfs | ** No** | Preferido/exigido em GKI modernos; GSIs antigas toleram |
| ashmem | Sim | OK; memfd cresce em A11+ (userspace) |
| SELinux | Sim | Framework traz policy nova |
| cgroup pids / namespaces | **Off** | Isolamento/containers; alguns componentes A13+ reclamam |
| FUSE / EXT4 / F2FS / fscrypt | Sim | Adequado FBE A10-style |
| dm-verity | Sim (sem DM_VERITY_AVB cfg) | AVB userspace/vbmeta separado |
| PSI / schedtune | Sim | Useful power/hint |

---

## Version analysis

### Android 11

| Criteria | Evaluation |
|---|---|
| Minimum/Recommended Kernel (launch) | 4.14+ typically; 4.9 is **upgrade path** legacy |
| Binder / SELinux / cgroups | Suficiente com stock |
| VINTF / HAL | HIDL A10 casa bem com A11 |
| VNDK | System traz VNDK 30; vendor permanece 29 (Treble) |
| Vendor A10 | **Compatible** (GSI standard A11) |
| Kernel novo? | Not necessary |
| Backports? | Opcionais (CVE) |
| Blobs | Preservar |

**Viability usable:** **High** (with light adaptations of DT/sepolicy).  
Layers: compiles 

### Android 12

| Criteria | Evaluation |
|---|---|
| Kernel na matriz AOSP | 5.10 GKI — nosso 4.9 fora |
| Features A12 | Non-backable part to 4.19 according to AOSP; 4.9 even more limited |
| HAL | Still HIDL-friendly; start of the AIDL era in the framework |
| Vendor A10 | **Usable** via Treble/GSI |
| Kernel novo? | Not mandate for Community boot |
| Effort | Medium (DT Lineage 19.1 / GSI) |

**Usable viability:** Medium–high** with adaptations.  
Daily: realistic if RIL/camera/TEE OK.

### Android 13

| Criteria | Evaluation |
|---|---|
| Kernel matriz | ≥5.10 | 4.9 fora |
| Vendor A10 | Possible; more denials / quirks PHH |
| KeyMint / AIDL | Framework can require shims; KM 4.0 Trustonic is sensitive point |
| Local evidence | Project already had **GSI A13** in the system (with a broken vendor at the time) →frame **can**start |

**Viability:****Media** — boot/comprobable partial hardware; **day** depends on blocking RIL/TEE/camera.
Classification: feasible with point adaptations / backports; ** No** “with current kernel+winder without work”.

### Android 14

| Criteria | Evaluation |
|---|---|
| Kernel AOSP | 5.4+ not** supported; minimum effective matrix **5.10** |
| Nosso 4.9 | Fora de suporte oficial |
| Vendor A10 HIDL | GSI TrebleDroid/PHH pode bootar; HALs antigas |
| Practical need | Many userspace patches; daily stability** uncertain** |
| Vendor reconstruction | Not required for experiment; ** Yes** for something “sustainable” close to AOSP |

**Viabilidade:**  
- Compile/boot GSI: **possible (experimental)**
- Complete hardware: **no sufficient evidence** on this device with intact vendor  
- Sustainable diary: **not recommended**no serious kernel upgrade ** or** accept unsupported forks  

Table classification: ** Viable with strong / experimental adaptations** — **not** “demand kernel” in absolute form for *boot*, but **require** for *meta AOSP-like sustainable*.

### Android 15

| Criteria | Evaluation |
|---|---|
| Kernel matriz | ≥5.10 (tipicamente 6.x para launch) |
| VNDK | VNDK Deprecation in *new* A15 vendor; old vendors still use APEX ≤14 in the system |
| AIDL / KeyMint / graphics | Long distance from the Seller A10 |
| Kernel 4.9 | Sem caminho oficial |

**Usable viability:** ** Low/not recommended** with current kernel+winder.  
Require kernel update ** and** significant reconstruction of the vendor (or PHH miracles without sustainability).

### Android 16 (exploratory)

| Criteria | Evaluation |
|---|---|
| Matriz kernels | 5.10–6.12 ACK |
| Relationship with TokyoPro | No public BSP base aligned |
| Effort | Equivale a portar plataforma nova |

**Viability:** **No real possibility** on the project horizon (exploratory only in theory).

---

## Requested summary table

| Android | Viabilidade | Kernel required | Compatible Vendor | Effort |
|---|---|---|---|---|
| 11 | ** Viable with adaptation** (realistic daily) | Stock 4.9.190+ suficiente | A10/VNDK29 preservar | Low–medium |
| 12 | ** Viable with adaptations** | Stock OK for Community; outside AOSP matrix | A10 preservar | Medium |
| 13 | ** Viable with point adaptations / backports** | Stock for boot; interface gaps | A10 + quirks | Medium–high |
| 14 | **Experimental**; daily **not recommended** without further evidence | Stock can *bootar* GSI; sustainable asks ≥5.10 + port | A10 experimental; ideal vendor mais novo | Alto |
| 15 | **Not recommended** / requires new kernel+winder | Requires kernel update | It requires significant reconstruction | Muito alto |
| 16 | **Exploratory — no evidence of real path** | New generation | BSP novo | Proibitivo |

### Quality differentiation

| Version | Compila | Inicializa | Hardware funcional | Usable daily |
|---|---|---|---|---|
| 11 | Sim | Esperado | Esperado c/ DT cuidadoso | ** Primary target** |
| 12 | Sim | Esperado | Likely c/ quirks | **Alvo forte** |
| 13 | Sim | Plausible (there was already GSI) | Partial→complete c/ work | Possible, more fragile |
| 14 | Sim (GSI) | Experimental Plausible | **Insufficient evidence** | Do not assume |
| 15 | Theoric | Unlikely stable. | Unlikely | No, no, no. |
| 16 | Theoric | Unrealistic | No, no, no. | No, no, no. |

---

## Facts vs. hypotheses

| Fato | Hypothesis |
|---|---|
| VNDK isolated=true → Google admite GSI mais nova que o OS de launch | A14 GSI at TokyoPro with stock vendor will be “daily” |
| AOSP A12+ matrix does not list 4.9 | Every A12 feature can be emulated only with backports |
| HALs HIDL 5.0/2.4/KM4 Trustonic are on the seller | KeyMint A15 will work on Trustonic 410 without rewrite |
| Kernel live = stock 4.9.190+ | — |
