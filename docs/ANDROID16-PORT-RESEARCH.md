# Pesquisa Android 16 / LineageOS 23 em dispositivos antigos

**Data:** 2026-12-11  
**Pergunta:** alguém chegou a Android 16 com hardware/kernel antigo de forma verificável? Como?

---

## Resposta curta

| Pergunta | Resposta baseada em evidência |
|---|---|
| Existe MT6765 com LOS 23 / Android 16? | **Não encontrado** com kernel 4.9. MT6765 oficial (**ellis**) está em **LOS 24.0**, porém com kernel **4.19**. |
| Existe MediaTek 4.9 em Android 16? | **Nenhum precedente verificável** nesta pesquisa. |
| Existe *algum* 4.9 em Android 16? | **Sim** — Pixel 3a (`sargo`), Qualcomm, **não oficial**, código publicado. |
| LineageOS oficial permite 4.9 em A16? | **Não** — só até **22.2**; 23+ exige eBPF ~5.4-equivalent. |

---

## Caso 1 — Pixel 3a / LineageOS 23.2 (Android 16) em kernel 4.9

### Identidade

| # | Campo | Valor |
|---|---|---|
| 1 | Modelo | Google Pixel 3a (`sargo`) |
| 2 | SoC | Qualcomm SDM670 |
| 3 | Kernel | **4.9.337** (tree msm-4.9 com backports) |
| 4 | Vendor | Blobs alinhados a **lineage-22.2** (não GSI pura) |
| 5 | Android original | até 12 Google |
| 6 | Device tree | [xbill9/android_device_google_bonito](https://github.com/xbill9/android_device_google_bonito) (bonito/sargo family) |
| 7 | Kernel | [xbill9/android_kernel_google_msm-4.9](https://github.com/xbill9/android_kernel_google_msm-4.9) tag `lineage-23.2-sargo-20261021` |
| 8 | GSI vs ROM | **ROM específica** Lineage 23.2 |
| 9 | Kernel atualizado? | Mesma **major 4.9**, com backports (não GKI 5.10+) |
| 10 | Backports | Sim — documentados |
| 11 | HALs adaptadas | DT/netd/camera fixes; vendor 22.2 reutilizado |
| 12 | O que falta | Calls, data, BT, audio, GPS, NFC, FP **não testados** no write-up |
| 13 | Diário? | Autor recomenda **22.2** para uso diário; 23.2 = spare/experimental |

Fontes:

- https://dev.to/gde/android-16-on-a-49-kernel-lineageos-232-on-the-pixel-3a-5e79  
- https://github.com/xbill9/android_kernel_google_msm-4.9/releases/tag/lineage-23.2-sargo-20261021  
- Wiki oficial sargo: oficial **só até 22.2**

### Bloqueios A16 que o autor encontrou no 4.9

1. **`MADV_WIPEONFORK`** (userspace A16 ↔ kernel; flag desde Linux 4.14 → backport).  
2. **Formato / checagem SELinux** incompatível até ajustar policy/kernel path.  
3. **Opção de mount cgroup** exigida pelo init/netd moderno.

Adicionalmente: BPF já estava backported ~nível 5.4 nesse tree (trabalho anterior) — alinhado à exigência LOS de eBPF.

### Diferenciação de qualidade (sargo 23.2)

| Camada | Estado reportado |
|---|---|
| Boot | ✓ SELinux enforcing, slot successful |
| Framework | ✓ sobe |
| HALs core (Wi‑Fi, cameras) | ✓ testados no write-up |
| Rádio / BT / áudio / GPS | ⚠ não testados |
| Uso diário | ✗ não recomendado pelo autor vs 22.2 |

**Tipo de evidência:** confirmada (código + release + artigo técnico). **Não** transferível 1:1 ao MTK.

---

## Caso 2 — Motorola ellis MT6765 em LOS 24.0 (Android 17)

Não é Android 16-on-4.9; é o **teto oficial** da família MT6765+PowerVR.

| Campo | Valor |
|---|---|
| Modelo | moto g pure |
| SoC / GPU | MT6765 / PowerVR GE8320 |
| Kernel | **4.19** fonte Lineage |
| Vendor | extract Motorola (shipping API 30/31) |
| Estratégia | **atualizar kernel + rebuild vendor**, não manter 4.9 stock |

Prova: família TokyoPro **pode** chegar a Android moderno **se** houver fonte de kernel adequada e vendor refeito — o caminho usado pela indústria Lineage **não** foi “framework novo + boot 4.9 stock”.

---

## Caso 3 — Samsung gta7lite LOS 22.2 (A15), PowerVR, kernel 4.19

Confirma A15 em MT6765+PowerVR com:

- Kernel **4.19.325** compilado do tree Samsung.  
- Vendor Samsung + shims VNDK (`libbinder-v32`, etc.).  
- Keymaster **Samsung**, não Trustonic.

Útil como referência de blobs PowerVR e BoardConfig MT6765; não como receita A16-on-4.9.

---

## Caso 4 — Xiaomi certus LOS 20 em 4.9 PowerVR

Teto **confirmado** para P22/PowerVR/**4.9** na comunidade: **Android 13**.  
Sem evidência de A16.

---

## Como conseguiram avançar (padrões técnicos)

### Padrão α — Manter 4.9 + backports + vendor relativamente novo (sargo)

- Framework LOS 22/23.  
- Kernel 4.9 com **anos** de backports BPF/Android.  
- Vendor não é A10 cru; acompanhou Pixel/LOS.  
- Trabalho pontual para cada quebra de boot A16.

### Padrão β — Subir kernel para 4.19 + vendor reconstruído (ellis / gta7lite)

- Abre A15–A17 oficiais.  
- Exige GPL OEM ou tree próximo + port DT/drivers.  
- HALs HIDL ainda presentes (audio 7.0, KM 4.1 no Moto).

### Padrão γ — GSI sobre vendor stock

- Prova Treble; hardware incompleto.  
- **Não** equivale a LOS 23 sustentável.

---

## Relevância para TokyoPro

| Elemento A16 | TokyoPro hoje | Gap |
|---|---|---|
| eBPF 5.4-eq | 4.9.190+ OEM; BPF parcial (`CGROUP_BPF`) | Alto — sem fonte para portar 1:1 |
| MADV_WIPEONFORK | Desconhecido no Image stock | Provável backport necessário |
| binderfs | Ausente | Pode ser necessário em paths novos |
| namespaces / cgroup pids | Off | Init moderno pode exigir |
| Vendor | A10 VNDK29 Trustonic KM4.0 | Longe de vendor ellis/sargo |
| Fonte kernel | Ausente | Bloqueia α e β |

**Hipótese técnica:** um port A16 no TokyoPro só é crível após (1) obter/adaptar fonte 4.9 com backports estilo sargo **ou** (2) portar para 4.19 estilo ellis. Ambos são projetos multi‑mês; (2) tem precedente MT6765+PowerVR oficial.

**Possibilidade sem comprovação:** “alguém flasheou GSI A16 no TokyoPro e boota launcher” — não pesquisado como prova de ROM diária.

---

## Conclusão desta pesquisa

Android 16 em hardware antigo **existe** (sargo 4.9 unoff.; ellis MT6765 com 4.19 em A17).  
Android 16 em **MT6765 + kernel 4.9** **não** tem precedente verificável.  
Para TokyoPro, A16 hoje é **R&D**, não meta de produto.
