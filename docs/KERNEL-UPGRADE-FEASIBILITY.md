# Kernel Update Viability — TokyoPro

**Date:** 2026-12-11  
**Kernel atual:** 4.9.190+ (clang 9.0.3, 2022-12-12), `k62v1_64_bsp`, ALPS Q0  
**Policy:** analysis only; ** Do not flash experimental kernel.

---

## Quatro alternativas

### A. Manter kernel original (recomendado para 1ª ROM)

| Size | Evaluation |
|---|---|
| Effort | **Baixo** |
| Technical risk | ** Low** (baseline already bootable) |
| Compatibilidade blobs | **Maxima** (`.ko` Connsys, PowerVR, Trustonic) |
| Viabilidade | **Alta** |
| Alcance Android | A11–A12 solid; A13 working; A14 only experimental |

**When you choose:** goal is ROM usable early, stock vendor, GSI/Lineage on Treble.

**Limite:** fora da matriz ACK A12+; CVEs 4.9; sem binderfs/namespaces.

---

### B. Atualizar dentro da major 4.9 (LTS + backports Android)

| Size | Evaluation |
|---|---|
| Effort | ** Medium** (needs married source) |
| Risco | ** Medium** (break modules/TEE if ABI changes) |
| Compatibilidade | High **rebuild of `wlan drv gen4m`/WMT/fpsgo and Trustonic validation |
| Viabilidade | ** Average** — blocked by lack of exact OEM source |
| Alcance Android | Not “free” Official A14; improved safety/stability in A11–A13 |

**Includes: ** Merges 4.9.y, cherry-picks binder/fscrypt/CVE, **not to confuse with generation upgrade.

**Prerequisite:** tree ALPS Q0 + DTS aligned (`docs/KERNEL-SOURCE-RESEARCH.md`).

---

### C. Port to the latest kernel of the same family (e.g. 4.14/ 4.19 ALPS if there is BSP)

| Size | Evaluation |
|---|---|
| Effort | **Alto** |
| Risco | **Alto** (DT, clocks, CCCI, display, GPU) |
| Compatibilidade blobs | Low-average; many blobs `.ko`/HAL take 4.9 |
| Viabilidade | ** Low–average** without BSP MediaTek/TCL for MT6765 on this line |
| Alcance | Pode aproximar launch kernels A11; **ainda** longe de A14 GKI |

Helio P22 (MT6765) in industry practice remained at **4.9** in Q. Trees generation 4.14/4.19 audiences for **this**board are scarce/absent.

---

### D. Port for new generation kernel (5.10+ / GKI)

| Size | Evaluation |
|---|---|
| Effort | **Muito alto** (reimplementar vendor modules + KMI) |
| Risco | ** Very loud** (softbrick, modem, TEE, display) |
| Compatibilidade | PowerVR RGX + Trustonic 410 + imgsensor + Gen4m Connys need modern ports — **no known public source for this SKU** |
| Viabilidade | ** Not realistic** at the current project status |
| Alcance | It would be the “right” path to A14+ *sustainable* — but it is another project |

Do not recommend D just because “allows newer Android”.

---

## Temas transversais

### Owner Drivers / Interfaces

Dependem do kernel atual:

- Trustonic TEE 410 (kernel + `libMc*` + keymaster service)
- PowerVR RGX userspace (`libIMGegl`, gralloc/hwc)
- Connsys modules (`wmt_drv`, `wlan_drv_gen4m`, bt/gps/fm)
- CCCI / modem (`md1img`, props `mtk_ril_mode`)
- Camera ISP / imgsensor (several OV/S5K sensors on the vendor)
- MTK FB/LCM / PQ / CMDQ / M4U

### Device tree

- Boot DTB + DTBO stock are the hardware specification.
- Any new image should play overlays (chargers `bq2560x`/`mt6370`, NFC `st21nfc`, touch, etc.).

### Reutilizar blobs

- **HALs userspace** A10 vendor: reusable with stock kernel (A).
- With new kernel (C/D): reuse **not guaranteed**; modules `.ko` almost certainly need rebuild.

### Rebuild Modules

Only with heads/'Module.symvers' of the **same** Image. No OEM font, option It avoids that problem.

---

## Matriz comparativa

| Alternativa | Effort | Risco | Compat. stock | Viabilidade | Android target daily |
|---|---|---|---|---|---|
| A Manter | Baixo | Baixo | Maximum | **Alta** | 11–12 (13 stretch) |
| B Backports 4.9 | Medium | Medium | Alta c/ rebuild mods | Medium | 11–13 mais seguro |
| C Family 4.14/4.19 | Alto | Alto | Low–average | Low–average | 11–12 maximum practical |
| D 5.10+/GKI | Muito alto | Muito alto | Muito baixa | **Baixa agora** | 14+ theoretical |

---

## Recommendation

1. **Agora:** A — kernel stock prebuilt na Custom ROM.  
2. **Parallel:** Hunt/adapt source for B (security).  
3. **Not** start D as a prerequisite for “having Android 14”.  
4. Only reconsider C/D if BSP MediaTek appears complete for MT6765 in newer kernel ** and** there is the ability to validate modem/TEE.
