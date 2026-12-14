# Versão máxima de Android viável — TokyoPro (5029Y)

**Data:** 2026-12-11  
**Escopo:** ROM **utilizável diariamente**, não só imagem que inicia.  
**Baseline comprovada:** Android 10 stock `v4FBP-0`, kernel **4.9.190+** idêntico ao `boot.img` FOTA, vendor VNDK **29** Treble/HIDL, Trustonic + PowerVR.

Documentos irmãos:

- `KERNEL-FORENSICS.md`
- `KERNEL-SOURCE-RESEARCH.md`
- `ANDROID-VERSION-COMPATIBILITY.md`
- `VENDOR-TREBLE-ANALYSIS.md`
- `KERNEL-UPGRADE-FEASIBILITY.md`

---

## Tabela consolidada

| Android | Viabilidade | Kernel necessário | Vendor compatível | Esforço |
|---|---|---|---|---|
| **11** | **Viável com adaptações** (diário) | Stock 4.9.190+ | A10 / VNDK29 preservar | Baixo–médio |
| **12** | **Viável com adaptações** (diário) | Stock 4.9.190+ | A10 preservar | Médio |
| **13** | **Viável com adaptações**; diário **condicional** | Stock + quirks/backports pontuais | A10 + shims | Médio–alto |
| **14** | **Experimental**; diário **não recomendado** agora | Stock pode bootar GSI; sustentável pede kernel ≥5.10 | A10 experimental | Alto |
| **15** | **Não recomendada** | Exige atualização de kernel | Exige reconstrução significativa | Muito alto |
| **16** | **Exploratório — sem caminho real** | Nova geração | BSP novo | Proibitivo |

### Qualidade alvo

| | Compila | Boot | Hardware | Diário |
|---|---|---|---|---|
| 11 | ✓ | ✓ | ✓ esperado | **Sim — alvo #1** |
| 12 | ✓ | ✓ | ✓ provável | **Sim — alvo #2 / longevidade** |
| 13 | ✓ | ✓ plausível | parcial→ok c/ trabalho | Talvez |
| 14 | ✓ GSI | experimental | evidência insuficiente | Não assumir |
| 15+ | teórico | não estável | não | Não |

---

## Respostas objetivas (seção 11 do briefing)

### 1. Qual é a versão exata do kernel?

**Linux 4.9.190+**, `#1 SMP PREEMPT Mon Dec 12 10:30:53 CST 2022`, clang **9.0.3** (5484270 / LLVM 9.0.3svn), `nobody@android-build`, aarch64, plataforma MT6765 / path `mediatek/k62v1_64_bsp`, branch `alps-mp-q0.mp1` / release `…tct.q0mp1.k61v1.64.bsp_P121`.  
**Comprovado:** string idêntica no aparelho e no `Image` do `boot.img` stock.

### 2. Existe código-fonte OEM disponível?

**Não encontrado** para 5029Y/TokyoPro/`v4FBP-0`. SourceForge Alcatel não lista o modelo. Existem trees ALPS 4.9 Q0 / MT6765 **próximos**, não equivalentes.

### 3. Versão máxima viável **mantendo o kernel original**?

Para **uso diário sustentável:** **Android 12** (com A11 como ramp-up mais seguro).  
**Android 13** é o teto **realista de esforço** ainda no kernel stock, com mais fragilidade.  
**Android 14** no mesmo kernel: só como **experimento/GSI**, não como meta de produto.

### 4. Android 14 é possível?

- **Boot GSI / prova de conceito:** possível em tese (Treble + VNDK isolated); **ainda sem prova** neste aparelho com vendor íntegro nesta rodada.  
- **ROM diária sustentável:** **não** com as evidências atuais; matriz AOSP não cobre 4.9; HALs/TEE antigos.

### 5. Android 15 é possível?

**Não de forma realista** sem novo kernel **e** vendor reconstruído. Classificação: não recomendada.

### 6. Android 16 tem possibilidade real?

**Não** no horizonte técnico atual (exploratório vazio).

### 7. Precisamos atualizar o kernel?

- Para **primeira Custom ROM utilizável (A11–A12):** **não**.  
- Para **segurança contínua em 4.9:** desejável (backports) quando houver fonte.  
- Para **A14+ “de verdade”:** **sim** (geração nova) — hoje inviável.

### 8. Precisamos reconstruir o vendor?

- Para A11–A13 comunitário: **não** — **preservar** vendor/ODM stock.  
- Para A15+ ou compliance AOSP moderna: **sim**, significativamente.

### 9. Melhor relação compatibilidade × esforço × longevidade?

**Android 12 (Lineage 19.1 ou equivalente) sobre vendor A10 + kernel stock**, com fase 0 em **GSI A11/A12** para validar HALs.  
Alternativa mais conservadora: **Android 11** primeiro se quiser minimizar surpresas.

### 10. Arquitetura da primeira Custom ROM?

```
boot      : kernel+ramdisk stock (prebuilt 4.9.190+)  [não substituir no início]
vendor    : stock v4FBP-0 (extract → vendor/tectoy/TokyoPro)
odm       : stock
system    : Lineage/AOSP 11 ou 12 (device tree próprio)  OU GSI arm64 para smoke
product   : conforme árvore escolhida
vbmeta    : flags coerentes com unlocked (já orange)
recovery  : TWRP L6 (emergência); não misturar BoardConfig ROM↔TWRP
```

Workspace: `~/android/rom` conforme `CUSTOM-ROM-ROADMAP.md`.  
Árvore sugerida: **LineageOS 19.1 (A12)** ou **18.1 (A11)** — não A15.

---

## Experimentos não destrutivos (validação)

Executados nesta investigação:

- [x] `uname` / `/proc/version` / `/proc/config.gz` / `/proc/modules`
- [x] Unpack `boot.img` + comparação banner Image ↔ live
- [x] DTB/DTBO parse (ADT big-endian)
- [x] VINTF vendor + lshal + build.prop
- [x] VNDK isolation (`ld.config.29.txt`)
- [x] Pesquisa GPL / candidatos de fonte

Pendentes (ainda **sem** flash):

- [ ] Extrair lista completa de strings LCM/touch/imgsensor do `Image` vs trees Q0
- [ ] Montar extract proprietário em `~/android/rom/vendor/tectoy/TokyoPro` (só arquivos no PC)
- [ ] Diff IKCONFIG stock × defconfig de candidato ALPS (quando clonado)
- [ ] Smoke **futuro** (com autorização): GSI A11/A12 **só system**, vendor intacto — fora do escopo desta sessão

**Proibido nesta fase:** flash de boot/vendor/super, wipe, factory reset, troca de kernel no aparelho.

---

## Recomendação final (sem otimismo artificial)

O limite técnico **honesto** do TokyoPro, com o que existe hoje (kernel 4.9.190+ OEM fechado + vendor A10 HIDL/Trustonic/PowerVR), é:

1. **Piso sólido:** Android 10 stock (já validado).  
2. **Teto diário recomendado:** **Android 12**.  
3. **Teto de esforço ainda no kernel stock:** **Android 13** (aceitanto mais bugs e manutenção).  
4. **Além disso (14+):** só com mudança de classe de projeto (fonte kernel + port BSP), não como evolução linear da ROM atual.

Não limitamos o projeto “por medo”: limitamos pelo **acoplamento real** kernel↔módulos Connsys↔TEE↔GPU e pela **ausência de fonte OEM**. A arquitetura Treble **abre** A11–A12 de forma sustentável; **não** transforma o aparelho em plataforma GKI A15.
