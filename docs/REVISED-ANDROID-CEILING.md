# Android ceiling revised — TokyoPro (after previous LineageOS)

**Date:** 2026-12-11  
**It partially replaces** the conservative conclusion of `MAXIMUM-ANDROID-VERSION.md` (A12 as ceiling), **without** invalidating the facts of forensics/vendor.

**Change of posture:** the Lineage ecosystem** proves that (1) **4.9 reaches Android 15 official** (Pixel 3a), (2) **MT6765+PowerVR reaches Android 17** (moto g pure) with kernel **4.19**, (3) **P22+PowerVR+4.9 reaches Android 13** (certus). The roof of TokyoPro depends on the strategy**, not only on the number 4.9.190.

---

## Tabela revisada (LineageOS)

| Android | Lineage | Compilable | Bootable | c/ vendor stock A10 | c/ kernel stock 4.9 | Requires backports | Requires rebuild vendor | Journal |
|---|---|---|---|---|---|---|---|---|
| 11 | 18.1 | Sim | Esperado | Sim | Sim | No, no, no. | No, no, no. | **Sim** |
| 12 | 19.1 | Sim | Esperado | Sim | Sim | Minimum | No, no, no. | **Sim** |
| 13 | 20 | Sim | Plausible | Sim c/ trabalho | Sim (prec. certus) | Pontuais | Preferable shims | ** Viable** |
| 14 | 21 | Sim | Experimental Plausible | Partial | Mature c/ DT only | Sim | Shims / extract | Condicional |
| 15 | 22.1/22.2 | Sim | Possible *in thesis* (serg 4.9 official) | Fragile | Requires source+backports BPF | **Sim** | ** Probable** | Only after B |
| 16 | 23.x | Theoric | Sargus standard only (QC) | Unrealistic | Need A16 backports | **Sim (pesado)** | Sim | * Not now * |
| 17 | 24.0 | — | ellis MT6765 | No, no, no. | Not (use **4.19**) | N/A | Sim | Only via strategy **C** |

Subtitle: Untested cells in TokyoPro = precedent inference + local inventory.

---

## Revision vs previous conclusion

| Tema | Antes | Agora |
|---|---|---|
| Daily “safe” ceiling | A12 | **A12 remains the best ROI**, but **not** is the absolute technical ceiling |
| A13 | Stretch | ** Viable** with previous PowerVR/4.9 (certain LOS 20) |
| A14–A15 | Quase descartados por kernel | ** Open** if strategy **B** (backports 4.9) or **C** (4.19) |
| A16 | Sem caminho | Path ** exists** in the ecosystem (sargo), **not** in MT6765 4.9 |
| Kernel 4.9 como bloqueio | Quase absoluto p/ A14+ | **Not absolute** until A15 (LOS policy); **Official lock** for A16+ |

---

## Recommended strategy (ambicious but code-based)

### Phase 0 — Treble validation (no product illusion)
GSI / system A11–A13 with **integre stock seller** (only with future flash authorization).

### Phase 1 — Sustainable product
**LineageOS 19.1 (A12)** ou **18.1 (A11)** + kernel stock + vendor stock.  
Not by “fear”: because it is the only level with **low risk** and aligned to seller A10.

### Fase 2 — Empurrar o teto no 4.9
**LineageOS 20 (A13)** inspirado em certus/patches P22.  
If stable: try **21 → 22.2**, **conditioned** to get ALPS source and backports (leave requirements of official sargo 22.2).

### Fase 3 — Teto alto (projeto separado)
Evaluate port **4.19** from [android kernel motorola mt6765](https://github.com/LineageOS/android kernel motorola mt6765) / Samsung mt6765 — only way with precedent MT6765+PowerVR to **A15–A17**.

### Fase 4 — A16
Only after stable Phase 2 or 3; follow sargus checklist (`MADV WIPEONFORK`, SELinux, cgroup, eBPF). ** No** start the project by Android 16.

---

## Respostas diretas

### 1. Existe algum MT6765 com LineageOS 23?

**Not found with kernel 4.9.**  
The MT6765** is in **LineageOS 24.0** (above 23), with kernel **4.19**.

### 2. Existe MediaTek com kernel 4.9 no Android 16?

**There is no verifiable precedent** in this research.  
The only solid A16-on-4.9 is **Pixel 3a (Qualcomm)**, unofficial.

### 3. How did they do it?

- **ellis / gta7lite: ** kernel **4.19** source + rebuild + vendor HIDL MTK updated.  
- **sargo 22.2:** kernel 4.9 **strongly backed** + official maintenance years.  
- **sargo 23.2:** more backports A16 + vendor 22.2; daily use not recommended by the author.  
- **certus:** 4.9.205 + DT/patches → **LOS 20**.

### 4. Is TokyoPro 4.9.190 necessarily a block?

**No** for Android 11–13 (and with source+backports, potentially 14–15).  
**Yes** as immediate practical block** for official A16 and for anything requiring eBPF 5.4-eq without kernel work.  
**Yes** as lock** as long as there is no source** to safely apply backports.

### 5. Podemos manter o vendor Android 10?

**Yes** for Community A11–A13 (Treble + VNDK29 isolated).  
**More and more difficult** in A14–A15 (shims/extract almost mandatory in previous).  
**Insuficiente** sozinho para A16/A17 estilo ellis.

### 6. Bigger obstacles?

1. Sem GPL/OEM kernel.  
2. Trustonic 410 / FBE.  
3. Connsys modules attached to the Image.  
4. PowerVR + ION/M4U MTK.  
5. eBPF/cgroup/binderfs gaps vs A15+.  
6. Vendor distance A10 ↔ shipping 30/31.

### 7. Caminho mais realista para 14 / 15 / 16?

| Alvo | Caminho realista |
|---|---|
| **14** | A → DT LOS 21 + vendor A10 + quirks; or B if there is source |
| **15** | **B** (4.9 backported, modelo sargo) **ou C** (4.19, modelo ellis) |
| **16** | After B/C; unoff. sargo style; ** No** as first mark |

### 8. Is Android 16 worth trying now or start at 12 and evolve?

**Start at 12 (or 11) and evolve.**  
Not for emotional security: because no previous MT6765 4.9+Trustonic+A10 Vendor jumped to A16, and the only A16-on-4.9 demanded tree Qualcomm mature + documented backports.  
**At the same time**, hunt source and study ellis 4.19 — this ** can raise the actual ceiling to A15+.

---

## Evidence classification

| Statement | Tipo |
|---|---|
| ellis = MT6765+PowerVR+LOS 24.0+kernel 4.19 | ** Confirmed evidence** (wiki + DT + Gerrit) |
| gta7lite = 4.19.325 + LOS 22.2 + PowerVR blobs | ** Confirmed evidence** (clone Makefile/DT) |
| official sargo until 22.2 in 4.9 | ** Confirmed evidence** (wiki) |
| sargo 23.2 A16 em 4.9 | ** Confirmed evidence** (release + article); incomplete diary |
| certus LOS 20 em 4.9 PowerVR | * ==References== |
| TokyoPro boot LOS 20 daily | **Technical hypothesis**(still no build) |
| TokyoPro A16 daily without new kernel | **Possibility without proof** — rejected as plan |

---

## Documentos relacionados

- `LINEAGEOS-PRECEDENTS.md`
- `ANDROID16-PORT-RESEARCH.md`
- `MTK6765-CUSTOM-ROM-COMPATIBILITY.md`
- `MAXIMUM-ANDROID-VERSION.md` (baseline anterior)
- clone search: `~/android/research/lineage-precedents/`
