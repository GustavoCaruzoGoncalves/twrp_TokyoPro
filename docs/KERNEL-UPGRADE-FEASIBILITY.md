# Viabilidade de atualização do kernel — TokyoPro

**Data:** 2026-12-11  
**Kernel atual:** 4.9.190+ (clang 9.0.3, 2022-12-12), `k62v1_64_bsp`, ALPS Q0  
**Política:** análise apenas; **não** flashear kernel experimental.

---

## Quatro alternativas

### A. Manter kernel original (recomendado para 1ª ROM)

| Dimensão | Avaliação |
|---|---|
| Esforço | **Baixo** |
| Risco técnico | **Baixo** (baseline já bootável) |
| Compatibilidade blobs | **Máxima** (`.ko` Connsys, PowerVR, Trustonic) |
| Viabilidade | **Alta** |
| Alcance Android | A11–A12 sólido; A13 com trabalho; A14 só experimental |

**Quando escolher:** objetivo é ROM utilizável cedo, vendor stock, GSI/Lineage sobre Treble.

**Limite:** fora da matriz ACK A12+; CVEs 4.9; sem binderfs/namespaces.

---

### B. Atualizar dentro da major 4.9 (LTS + backports Android)

| Dimensão | Avaliação |
|---|---|
| Esforço | **Médio** (precisa fonte casada) |
| Risco | **Médio** (quebra módulos/TEE se ABI mudar) |
| Compatibilidade | Alta **se** rebuild de `wlan_drv_gen4m`/WMT/fpsgo e validação Trustonic |
| Viabilidade | **Média** — bloqueada pela falta de fonte OEM exata |
| Alcance Android | Não “libera” A14 oficial; melhora segurança/estabilidade em A11–A13 |

**Inclui:** merges 4.9.y, cherry-picks binder/fscrypt/CVE, **não** confundir com upgrade de geração.

**Pré-requisito:** tree ALPS Q0 + DTS alinhado (`docs/KERNEL-SOURCE-RESEARCH.md`).

---

### C. Portar para kernel mais recente da mesma família (ex.: 4.14 / 4.19 ALPS, se existir BSP)

| Dimensão | Avaliação |
|---|---|
| Esforço | **Alto** |
| Risco | **Alto** (DT, clocks, CCCI, display, GPU) |
| Compatibilidade blobs | Baixa–média; muitos blobs `.ko`/HAL assumem 4.9 |
| Viabilidade | **Baixa–média** sem BSP MediaTek/TCL para MT6765 nessa linha |
| Alcance | Pode aproximar launch kernels A11; **ainda** longe de A14 GKI |

Helio P22 (MT6765) na prática da indústria ficou em **4.9** na geração Q. Trees 4.14/4.19 públicos para **este** board são escassos/ausentes.

---

### D. Portar para kernel de nova geração (5.10+ / GKI)

| Dimensão | Avaliação |
|---|---|
| Esforço | **Muito alto** (reimplementar vendor modules + KMI) |
| Risco | **Muito alto** (brick lógico, modem, TEE, display) |
| Compatibilidade | PowerVR RGX + Trustonic 410 + imgsensor + Connsys gen4m precisam de ports modernos — **sem fonte pública conhecida para este SKU** |
| Viabilidade | **Não realista** no estado atual do projeto |
| Alcance | Seria o caminho “certo” para A14+ *sustentável* — mas é outro projeto |

Não recomendar D só porque “permite Android mais novo”.

---

## Temas transversais

### Drivers proprietários / interfaces

Dependem do kernel atual:

- Trustonic TEE 410 (kernel + `libMc*` + keymaster service)
- PowerVR RGX userspace (`libIMGegl`, gralloc/hwc)
- Connsys modules (`wmt_drv`, `wlan_drv_gen4m`, bt/gps/fm)
- CCCI / modem (`md1img`, props `mtk_ril_mode`)
- Camera ISP / imgsensor (vários sensores OV/S5K no vendor)
- MTK FB/LCM / PQ / CMDQ / M4U

### Device tree

- Boot DTB + DTBO stock são a especificação de hardware.
- Qualquer Image nova deve reproduzir overlays (chargers `bq2560x`/`mt6370`, NFC `st21nfc`, touch, etc.).

### Reutilizar blobs

- **HALs userspace** vendor A10: reutilizáveis com kernel stock (A).
- Com kernel novo (C/D): reutilização **não garantida**; módulos `.ko` quase certamente precisam rebuild.

### Recompilar módulos

Só com headers/`Module.symvers` do **mesmo** Image. Sem fonte OEM, opção A evita esse problema.

---

## Matriz comparativa

| Alternativa | Esforço | Risco | Compat. stock | Viabilidade | Android diário alvo |
|---|---|---|---|---|---|
| A Manter | Baixo | Baixo | Máxima | **Alta** | 11–12 (13 stretch) |
| B Backports 4.9 | Médio | Médio | Alta c/ rebuild mods | Média | 11–13 mais seguro |
| C Família 4.14/4.19 | Alto | Alto | Baixa–média | Baixa–média | 11–12 no máximo prático |
| D 5.10+/GKI | Muito alto | Muito alto | Muito baixa | **Baixa agora** | 14+ teórico |

---

## Recomendação

1. **Agora:** A — kernel stock prebuilt na Custom ROM.  
2. **Paralelo:** caçar/adaptar fonte para B (segurança).  
3. **Não** iniciar D como pré-requisito de “ter Android 14”.  
4. Só reconsiderar C/D se aparecer BSP MediaTek completo para MT6765 em kernel mais novo **e** houver capacidade de validar modem/TEE.
