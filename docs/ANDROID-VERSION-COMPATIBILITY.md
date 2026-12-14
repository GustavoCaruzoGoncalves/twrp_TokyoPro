# Compatibilidade Android 11–16 × TokyoPro (kernel 4.9.190+ / vendor VNDK 29)

**Data:** 2026-12-11  
**Premissa do dispositivo:** kernel **4.9.190+** stock, vendor **A10 / VNDK 29** HIDL, Treble + VNDK isolated, first_api_level 29, PowerVR + Trustonic, não A/B, dynamic partitions.

Este documento **não** usa só o número do kernel. Cruza: requisitos AOSP (launch/feature kernels, VINTF, HALs), estado real do vendor/kernel, e prática comunitária (GSI/Lineage/PHH) — sempre separando **compila / boot / hardware / uso diário**.

---

## Matriz oficial AOSP (kernels *suportados* para plataforma)

Fonte: [Android common kernels](https://source.android.com/docs/core/architecture/kernel/android-common) (matriz GKI/ACK).

| Android | Kernels listados como suportados/testados (ACK/GKI) | 4.9 na matriz? |
|---|---|---|
| 12 | android12-5.10 | **Não** |
| 13 | 5.10 / 5.15 | **Não** |
| 14 | 5.10 / 5.15 / 6.1 | **Não** |
| 15 | 5.10 / 5.15 / 6.1 / 6.6 | **Não** |
| 16 | 5.10 … 6.12 | **Não** |

Notas AOSP relevantes:

- Android 14+: **5.4 deixou de ser suportado** para a plataforma (release notes).
- Launch kernels históricos A11: tipicamente **4.14 / 4.19 / 5.4** (não 4.9 como launch novo).
- Dispositivos **já lançados** com kernel antigo podem *receber upgrade de framework* via Treble **sem** entrar na matriz GKI — isso é caminho OEM/comunitário, não “certificação launch”.

**Interpretação para nós:** 4.9.190+ **não** é kernel de launch/feature para A12+. Isso **não** proíbe automaticamente GSI/ROM comunitária; **proíbe** pretender conformidade AOSP completa e aumenta dívida de backports.

---

## Interfaces de kernel observadas vs exigências modernas

| Interface / feature | TokyoPro agora | Pressão por versão |
|---|---|---|
| Binder clássico (`/dev/binder{,hw,vnd}`) | Sim | Base OK A10–A13 GSI |
| binderfs | **Não** | Preferido/exigido em GKI modernos; GSIs antigas toleram |
| ashmem | Sim | OK; memfd cresce em A11+ (userspace) |
| SELinux | Sim | Framework traz policy nova |
| cgroup pids / namespaces | **Off** | Isolamento/containers; alguns componentes A13+ reclamam |
| FUSE / EXT4 / F2FS / fscrypt | Sim | Adequado FBE A10-style |
| dm-verity | Sim (sem DM_VERITY_AVB cfg) | AVB userspace/vbmeta separado |
| PSI / schedtune | Sim | Útil power/hint |

---

## Análise por versão

### Android 11

| Critério | Avaliação |
|---|---|
| Kernel mínimo/recomendado (launch) | 4.14+ tipicamente; 4.9 é **upgrade path** legado |
| Binder / SELinux / cgroups | Suficiente com stock |
| VINTF / HAL | HIDL A10 casa bem com A11 |
| VNDK | System traz VNDK 30; vendor permanece 29 (Treble) |
| Vendor A10 | **Compatível** (padrão GSI A11) |
| Kernel novo? | Não necessário |
| Backports? | Opcionais (CVE) |
| Blobs | Preservar |

**Viabilidade utilizável:** **Alta** (com adaptações leves de DT/sepolicy).  
Camadas: compila ✓ · boot ✓ · hardware ✓ esperado · diário ✓ esperado.

### Android 12

| Critério | Avaliação |
|---|---|
| Kernel na matriz AOSP | 5.10 GKI — nosso 4.9 fora |
| Features A12 | Parte não backportável a 4.19 segundo AOSP; em 4.9 ainda mais limitado |
| HAL | Ainda HIDL-friendly; início da era AIDL no framework |
| Vendor A10 | **Usável** via Treble/GSI |
| Kernel novo? | Não obrigatório para boot comunitário |
| Esforço | Médio (DT Lineage 19.1 / GSI) |

**Viabilidade utilizável:** **Média–alta** com adaptações.  
Diário: realista se RIL/câmera/TEE OK.

### Android 13

| Critério | Avaliação |
|---|---|
| Kernel matriz | ≥5.10 | 4.9 fora |
| Vendor A10 | Possível; mais denials / quirks PHH |
| KeyMint / AIDL | Framework pode exigir shims; KM 4.0 Trustonic é ponto sensível |
| Evidência local | Projeto já teve **GSI A13** no system (com vendor quebrado na época) → framework **pode** iniciar |

**Viabilidade:** **Média** — boot/hardware parcial comprovável; **diário** depende de fechar RIL/TEE/câmera.  
Classificação: viável com adaptações / backports pontuais; **não** “com kernel+vendor atuais sem trabalho”.

### Android 14

| Critério | Avaliação |
|---|---|
| Kernel AOSP | 5.4+ **não** suportado; mínimo efetivo na matriz **5.10** |
| Nosso 4.9 | Fora de suporte oficial |
| Vendor A10 HIDL | GSI TrebleDroid/PHH pode bootar; HALs antigas |
| Necessidade prática | Muitos patches userspace; estabilidade diária **incerta** |
| Reconstrução vendor | Não obrigatória para experimento; **sim** para algo “sustentável” próximo de AOSP |

**Viabilidade:**  
- Compilar/boot GSI: **possível (experimental)**  
- Hardware completo: **sem evidências suficientes** neste aparelho com vendor íntegro  
- Diário sustentável: **não recomendada** sem upgrade sério de kernel **ou** aceitar forks sem suporte  

Classificação tabela: **Viável com adaptações fortes / experimental** — **não** “exige kernel” de forma absoluta para *boot*, mas **exige** para *meta AOSP-like sustentável*.

### Android 15

| Critério | Avaliação |
|---|---|
| Kernel matriz | ≥5.10 (tipicamente 6.x para launch) |
| VNDK | Deprecação VNDK no *novo* vendor A15; vendors antigos ainda usam APEX ≤14 no system |
| AIDL / KeyMint / graphics | Distância grande do vendor A10 |
| Kernel 4.9 | Sem caminho oficial |

**Viabilidade utilizável:** **Baixa / não recomendada** com kernel+vendor atuais.  
Exigiria atualização de kernel **e** reconstrução significativa do vendor (ou milagres PHH sem sustentabilidade).

### Android 16 (exploratório)

| Critério | Avaliação |
|---|---|
| Matriz kernels | 5.10–6.12 ACK |
| Relação com TokyoPro | Nenhuma base BSP pública alinhada |
| Esforço | Equivale a portar plataforma nova |

**Viabilidade:** **Sem possibilidade real** no horizonte do projeto (exploratório apenas em teoria).

---

## Tabela-síntese pedida

| Android | Viabilidade | Kernel necessário | Vendor compatível | Esforço |
|---|---|---|---|---|
| 11 | **Viável com adaptações** (diário realista) | Stock 4.9.190+ suficiente | A10/VNDK29 preservar | Baixo–médio |
| 12 | **Viável com adaptações** | Stock OK para comunitário; fora matriz AOSP | A10 preservar | Médio |
| 13 | **Viável com adaptações / backports pontuais** | Stock para boot; gaps de interface | A10 + quirks | Médio–alto |
| 14 | **Experimental**; diário **não recomendado** sem mais evidência | Stock pode *bootar* GSI; sustentável pede ≥5.10 + port | A10 experimental; ideal vendor mais novo | Alto |
| 15 | **Não recomendada** / exige kernel+vendor novos | Exige atualização de kernel | Exige reconstrução significativa | Muito alto |
| 16 | **Exploratório — sem evidências de caminho real** | Nova geração | BSP novo | Proibitivo |

### Diferenciação de qualidade

| Versão | Compila | Inicializa | Hardware funcional | Utilizável diariamente |
|---|---|---|---|---|
| 11 | Sim | Esperado | Esperado c/ DT cuidadoso | **Alvo primário** |
| 12 | Sim | Esperado | Provável c/ quirks | **Alvo forte** |
| 13 | Sim | Plausível (já houve GSI) | Parcial→completo c/ trabalho | Possível, mais frágil |
| 14 | Sim (GSI) | Plausível experimental | **Insuficiente evidência** | Não assumir |
| 15 | Teórico | Improvável estável | Improvável | Não |
| 16 | Teórico | Não realista | Não | Não |

---

## Fatos vs hipóteses

| Fato | Hipótese |
|---|---|
| VNDK isolated=true → Google admite GSI mais nova que o OS de launch | A14 GSI no TokyoPro com vendor stock será “diária” |
| Matriz AOSP A12+ não lista 4.9 | Todo feature A12 pode ser emulado só com backports |
| HALs HIDL 5.0/2.4/KM4 Trustonic estão no vendor | KeyMint A15 funcionará sobre Trustonic 410 sem reescrever |
| Kernel live = stock 4.9.190+ | — |
