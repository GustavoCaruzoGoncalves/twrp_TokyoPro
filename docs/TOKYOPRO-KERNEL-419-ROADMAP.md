# Roadmap — kernel 4.19 no TokyoPro (referência ellis)

**Data:** 2026-12-11  
**Escopo:** planejamento de pesquisa/engenharia. **Não** compilar/instalar Image experimental no aparelho nesta fase.  
**Workspace pesquisa:** `~/android/research/kernel-419-ellis/`  
**Docs:** `ELLIS-KERNEL-ANALYSIS.md`, `MT6765-KERNEL-419-PORTABILITY.md`

---

## Conclusões objetivas

### 1. O kernel 4.19 do ellis é tecnicamente aproveitável?

**Sim, como base de BSP** — não como Image/DT drop-in.

**Fatos:** mesmo SoC MT6765, PowerVR, Trustonic no tree, gen4m in-tree, defconfig/DTS `k62v1_64_bsp` presentes, produto oficial até LOS 24.0.

### 2. Qual parte da árvore pode ser reutilizada?

| Reutilizável | Não reutilizar direto |
|---|---|
| `android_kernel_motorola_mt6765` core MT6765 | `ellis.config` / overlays Mot |
| Connsys **fonte** gen4m/WMT/BT/GPS/FM | Vendor blobs Mot no lugar do TCL |
| GPU KM path `gpu_rgx` (doma→m1.13) | Assumir UM TCL m1.9 |
| GUD Trustonic + padrões KM 4.1 (como referência) | tee.img / versão 410 sem validação |
| Infra build LLVM (`TARGET_KERNEL_NO_GCC`) | BoardConfig A/B recovery-as-boot |
| Ideias de `motorola/base_defconfig` (COMBO_6765, MT6357, TEE) | LCM/touch/camera Mot |

Método recomendado: **(estratégia 2)** partir do tree + `k62v1`/`base` configs, criar **`tokyopro.config` + DTS Tokyo**, usando ellis só como prova e checklist.

### 3. Quais drivers são incompatíveis?

- **LCM** Tokyo (`tokyo_ft8006*`, `ili9881h/82n`) — ausentes no tree.  
- **Touch Focaltech `fts_ts`** — ellis usa Himax/Ilitek/NT36.  
- **Imgsensor** TCL vs Mot — listas disjuntas.  
- **GPU userspace m1.9** vs KM **m1.13** do tree.  
- **Trustonic 410** stock vs driver/default **500** / KM 4.1 Mot.  
- **`.ko` Connsys 4.9** — incompatíveis com 4.19 (rebuild obrigatório).  
- **Fingerprints / sensores / audio board** — DT e blobs board-specific.

### 4. Existe fonte suficiente para reconstruir os drivers?

| Peça | Fonte suficiente? |
|---|---|
| Kernel SoC + Connsys gen4m + GPU KM m1.13 + Trustonic GUD | **Sim** (repo Lineage) |
| LCM / touch / camera Tokyo | **Não** no tree ellis — precisa GPL TCL, port do 4.9 OEM, ou engenharia a partir do DTB/IKCONFIG |
| UM PowerVR casado com m1.13 | Extract Mot/ellis **ou** outro DDK; TCL m1.9 insuficiente |
| tee firmware 410 | Binário stock; alinhamento com GUD novo **incerto** |

### 5. Quanto trabalho seria necessário?

**Bring-up completo de device:** alto / multi-fase (ver estimativa em `MT6765-KERNEL-419-PORTABILITY.md`).  
Não é atalho em relação a “só trocar system para A15”; é o **pré-requisito pesado** para teto tipo ellis.

### 6. É mais viável portar o ellis ou construir sobre outra base MediaTek?

**Construir sobre a mesma árvore MediaTek 4.19 (repo Lineage), sem herdar board Mot** — é o caminho mais limpo.  

Alternativas:

- Samsung `gta7lite` 4.19.325: também PowerVR/MT6765, mas Keymaster Samsung (pior para Trustonic).  
- Ficar no 4.9 + backports: bloqueado pela **falta de fonte OEM** TokyoPro.

**ellis** permanece a **melhor prova de conceito** e fonte de configs Trustonic+PVR+gen4m.

### 7. O port permitiria Android 15/16 de maneira sustentável?

| Versão | Com 4.19 port maduro + vendor adequado | Só 4.19 + vendor A10 |
|---|---|---|
| **15 (LOS 22)** | **Sim, sustentável em tese** (precedente família MT6765; política LOS aceita 4.19) | Frágil |
| **16 (LOS 23)** | **Possível** se eBPF/features do tree atenderem exigência LOS; oficialidade depende da Charter | Não |
| **17 (LOS 24)** | **Há precedente** (ellis); exige vendor/HALs modernos, não só kernel | Não |

Kernel 4.19 **remove o bloqueio estrutural** que o 4.9.190 impõe à linha A15+ oficial; **não** elimina Trustonic, GPU UM, câmera, RIL nem o trabalho de vendor.

---

## Roadmap proposto (sem flash)

### Etapa R1 — Inventário (agora / contínuo)

- [x] Clonar kernel + DT ellis  
- [x] Mapear defconfig / GPU / TEE / gen4m / k62v1  
- [ ] Extrair do DTB/DTBO/IKCONFIG TokyoPro: pinmux touch, LCM name, regulators → rascunho `tokyopro.dtsi` **só em research/**  
- [ ] Diff `motorola/base_defconfig` × `/proc/config.gz` TokyoPro (script)

### Etapa R2 — Árvore de trabalho (research only)

- Fork local de `kernel_motorola_mt6765` → branch `tokyopro-wip`  
- Adicionar `arch/arm64/configs/motorola/tokyopro.config` (LCM/touch/cam placeholders)  
- **Não** gerar boot.img para o aparelho até autorização explícita

### Etapa R3 — Decisão go/no-go

Critérios para investir em bring-up real:

1. Plano concreto para LCM+fts (fonte ou port).  
2. Estratégia PVR UM (Mot vs outro).  
3. Estratégia Trustonic 410 (manter tee stock vs upgrade).  
4. Aceitar que vendor A10 não basta para A16/A17.

### Etapa R4 — Produto Android (paralelo)

Enquanto R1–R3: **ROM A11–A13 no kernel 4.9 stock** (`REVISED-ANDROID-CEILING.md`).  
4.19 é **trilha de teto**, não bloqueio da primeira ROM.

---

## Separação fato / hipótese / sem comprovação

| Tipo | Conteúdo |
|---|---|
| **Fato** | ellis = MT6765 + PowerVR + Trustonic tree + gen4m + LOS 24.0 + kernel 4.19.325 |
| **Fato** | Tree contém `k62v1_64_bsp_defconfig` / `.dts` |
| **Fato** | GPU build `doma` → m1.13; TokyoPro stock = m1.9 |
| **Fato** | LCM/touch/camera ellis ≠ TokyoPro |
| **Hipótese** | Port 4.19 + vendor novo → A15 sustentável no TokyoPro |
| **Hipótese** | tee.img 410 opera com GUD do tree 4.19 |
| **Sem comprovação** | Image 4.19 já boota display TokyoPro |
| **Sem comprovação** | Blobs PVR Mot funcionam bit-a-bit no GE8320 TCL |

---

## Resposta operacional

- **Aproveitável:** sim, como **base**.  
- **Próximo passo útil:** inventário DT TokyoPro → `tokyopro.config` no research tree.  
- **Não fazer agora:** flash de kernel 4.19, misturar vendor Mot, abandonar trilha A12 no 4.9.  
- **Teto se o port madurar:** Android **15** sustentável como meta realista; **16/17** alinhados ao precedente ellis **somente** com vendor/HALs à altura.
