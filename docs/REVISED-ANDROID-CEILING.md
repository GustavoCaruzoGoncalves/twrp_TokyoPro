# Teto Android revisado — TokyoPro (após precedentes LineageOS)

**Data:** 2026-12-11  
**Substitui parcialmente** a conclusão conservadora de `MAXIMUM-ANDROID-VERSION.md` (A12 como teto), **sem** invalidar os fatos de forensics/vendor.

**Mudança de postura:** o ecossistema Lineage **prova** que (1) **4.9 chega a Android 15 oficial** (Pixel 3a), (2) **MT6765+PowerVR chega a Android 17** (moto g pure) com kernel **4.19**, (3) **P22+PowerVR+4.9 chega a Android 13** (certus). O teto do TokyoPro depende da **estratégia**, não só do número 4.9.190.

---

## Tabela revisada (LineageOS)

| Android | Lineage | Compilável | Bootável | c/ vendor stock A10 | c/ kernel stock 4.9 | Exige backports | Exige rebuild vendor | Diário |
|---|---|---|---|---|---|---|---|---|
| 11 | 18.1 | Sim | Esperado | Sim | Sim | Não | Não | **Sim** |
| 12 | 19.1 | Sim | Esperado | Sim | Sim | Mínimos | Não | **Sim** |
| 13 | 20 | Sim | Plausível | Sim c/ trabalho | Sim (prec. certus) | Pontuais | Preferível shims | **Viável** |
| 14 | 21 | Sim | Plausível experimental | Parcial | Só c/ DT maduro | Sim | Shims / extract | Condicional |
| 15 | 22.1/22.2 | Sim | Possível *em tese* (sargo 4.9 oficial) | Frágil | Exige fonte+backports BPF | **Sim** | **Provável** | Só após B |
| 16 | 23.x | Teórico | Só padrão sargo (QC) | Não realista | Precisa backports A16 | **Sim (pesado)** | Sim | **Não agora** |
| 17 | 24.0 | — | ellis MT6765 | Não | Não (usa **4.19**) | N/A | Sim | Só via estratégia **C** |

Legenda: células sem teste no TokyoPro = inferência de precedente + inventário local.

---

## Revisão vs conclusão anterior

| Tema | Antes | Agora |
|---|---|---|
| Teto diário “seguro” | A12 | **A12 continua o melhor ROI**, mas **não** é o teto técnico absoluto |
| A13 | Stretch | **Viável** com precedente PowerVR/4.9 (certus LOS 20) |
| A14–A15 | Quase descartados por kernel | **Abertos** se estratégia **B** (backports 4.9) ou **C** (4.19) |
| A16 | Sem caminho | Caminho **existe** no ecossistema (sargo), **não** em MT6765 4.9 |
| Kernel 4.9 como bloqueio | Quase absoluto p/ A14+ | **Não absoluto** até A15 (política LOS); **bloqueio oficial** para A16+ |

---

## Estratégia recomendada (ambiciosa, mas baseada em código)

### Fase 0 — Validação Treble (sem ilusão de produto)
GSI / system A11–A13 com **vendor stock íntegro** (só com autorização de flash futura).

### Fase 1 — Produto sustentável
**LineageOS 19.1 (A12)** ou **18.1 (A11)** + kernel stock + vendor stock.  
Não por “medo”: por ser o único patamar com **baixo risco** e alinhado a vendor A10.

### Fase 2 — Empurrar o teto no 4.9
**LineageOS 20 (A13)** inspirado em certus/patches P22.  
Se estável: tentar **21 → 22.2**, **condicionado** a obter fonte ALPS e backports (espelhar exigências do sargo oficial 22.2).

### Fase 3 — Teto alto (projeto separado)
Avaliar port **4.19** a partir de [android_kernel_motorola_mt6765](https://github.com/LineageOS/android_kernel_motorola_mt6765) / Samsung mt6765 — único caminho com precedente MT6765+PowerVR para **A15–A17**.

### Fase 4 — A16
Só após Fase 2 ou 3 estável; seguir checklist sargo (`MADV_WIPEONFORK`, SELinux, cgroup, eBPF). **Não** começar o projeto por Android 16.

---

## Respostas diretas

### 1. Existe algum MT6765 com LineageOS 23?

**Não encontrado com kernel 4.9.**  
O MT6765 **ellis** está em **LineageOS 24.0** (acima de 23), com kernel **4.19**.

### 2. Existe MediaTek com kernel 4.9 no Android 16?

**Não há precedente verificável** nesta pesquisa.  
O único A16-on-4.9 sólido é **Pixel 3a (Qualcomm)**, não oficial.

### 3. Como conseguiram (os que avançaram)?

- **ellis / gta7lite:** kernel **4.19** fonte + vendor rebuild + HIDL MTK atualizado.  
- **sargo 22.2:** kernel 4.9 **fortemente backported** + manutenção oficial anos.  
- **sargo 23.2:** mais backports A16 + vendor 22.2; uso diário não recomendado pelo autor.  
- **certus:** 4.9.205 + DT/patches → **LOS 20**.

### 4. O 4.9.190 do TokyoPro é necessariamente um bloqueio?

**Não** para Android 11–13 (e, com fonte+backports, potencialmente 14–15).  
**Sim** como bloqueio **prático imediato** para A16 oficial e para qualquer coisa que exija eBPF 5.4-eq sem trabalho de kernel.  
**Sim** como bloqueio **enquanto não houver fonte** para aplicar backports com segurança.

### 5. Podemos manter o vendor Android 10?

**Sim** para A11–A13 comunitário (Treble + VNDK29 isolated).  
**Cada vez mais difícil** em A14–A15 (shims/extract quase mandatórios nos precedentes).  
**Insuficiente** sozinho para A16/A17 estilo ellis.

### 6. Maiores obstáculos?

1. Sem GPL/OEM kernel.  
2. Trustonic 410 / FBE.  
3. Módulos Connsys atados ao Image.  
4. PowerVR + ION/M4U MTK.  
5. eBPF/cgroup/binderfs gaps vs A15+.  
6. Distância vendor A10 ↔ shipping 30/31.

### 7. Caminho mais realista para 14 / 15 / 16?

| Alvo | Caminho realista |
|---|---|
| **14** | A → DT LOS 21 + vendor A10 + quirks; ou B se houver fonte |
| **15** | **B** (4.9 backported, modelo sargo) **ou C** (4.19, modelo ellis) |
| **16** | Após B/C; unoff. estilo sargo; **não** como primeiro marco |

### 8. Vale a pena tentar Android 16 agora ou começar no 12 e evoluir?

**Começar no 12 (ou 11) e evoluir.**  
Não por segurança emocional: porque **nenhum** precedente MT6765 4.9+Trustonic+A10 vendor saltou para A16, e o único A16-on-4.9 exigiu tree Qualcomm maduro + backports documentados.  
**Paralelamente**, caçar fonte e estudar ellis 4.19 — isso **sim** pode elevar o teto real para A15+.

---

## Classificação de evidências

| Afirmação | Tipo |
|---|---|
| ellis = MT6765+PowerVR+LOS 24.0+kernel 4.19 | **Evidência confirmada** (wiki + DT + Gerrit) |
| gta7lite = 4.19.325 + LOS 22.2 + PowerVR blobs | **Evidência confirmada** (clone Makefile/DT) |
| sargo oficial até 22.2 em 4.9 | **Evidência confirmada** (wiki) |
| sargo 23.2 A16 em 4.9 | **Evidência confirmada** (release + artigo); diário incompleto |
| certus LOS 20 em 4.9 PowerVR | **Precedente parcialmente comparável** |
| TokyoPro boota LOS 20 diário | **Hipótese técnica** (ainda sem build) |
| TokyoPro A16 diário sem novo kernel | **Possibilidade sem comprovação** — rejeitada como plano |

---

## Documentos relacionados

- `LINEAGEOS-PRECEDENTS.md`
- `ANDROID16-PORT-RESEARCH.md`
- `MTK6765-CUSTOM-ROM-COMPATIBILITY.md`
- `MAXIMUM-ANDROID-VERSION.md` (baseline anterior)
- Pesquisa clone: `~/android/research/lineage-precedents/`
