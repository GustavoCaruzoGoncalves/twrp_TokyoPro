# Pesquisa de código-fonte do kernel — TokyoPro / 5029Y

**Data:** 2026-12-11  
**Objetivo:** localizar fonte OEM correspondente ao kernel **4.9.190+** / `alps-mp-q0.mp1` / `k62v1_64_bsp` do stock `v4FBP-0`.  
**Política:** pesquisa e comparação; **sem** download indiscriminado nem substituição de kernel no aparelho.

---

## Resultado principal

| Pergunta | Resposta |
|---|---|
| Fonte OEM **exata** do TokyoPro / 5029Y-GB7TBRF2 publicada? | **Não encontrada** (até esta data) |
| GPL Alcatel/TCL com pacote `5029Y` / `TokyoPro`? | **Não listado** no SourceForge Alcatel Mobile |
| Base ALPS 4.9 próxima existe? | **Sim** (vários trees comunitários MT6761/62/65) |
| Pode-se assumir que “qualquer MT6765 4.9” serve? | **Não** |

---

## Identidade que a fonte precisa casar

Comprovado em `docs/KERNEL-FORENSICS.md`:

- Linux **4.9.190+**
- Build **2022-12-12 CST**, clang **9.0.3**
- `CONFIG_MTK_PLATFORM=mt6765`
- Path `mediatek/k62v1_64_bsp`
- Branch prop: `alps-mp-q0.mp1`
- Release: `alps-mp-q0.mp1-V1_tct.q0mp1.k61v1.64.bsp_P121`
- GPU PowerVR RGX `m1.9ED4940716`
- Trustonic TEE 410
- DTBO feature; não A/B
- Módulos: `wlan_drv_gen4m`, WMT, fpsgo

Qualquer candidato deve ser validado contra: **defconfig/IKCONFIG**, **DTS/DTBO**, **versão GPU/TEE**, **drivers de touch/câmera**, **ABI dos `.ko` Connsys**.

---

## Repositórios / fontes investigadas

### 1. Alcatel Mobile (SourceForge) — OEM oficial esperado

- URL: https://sourceforge.net/projects/alcatel/files/
- Mantenedores: `jrdcom`, `tctdeveloper`
- **Fato:** listagem pública **não contém** `5029Y`, `TokyoPro`, `k62v1` nem pacote datado alinhado a `v4FBP-0` (2022-12).
- Há releases de outros modelos (ex.: 5048Y, 5003, 5033…), o que prova que TCL/Alcatel **já publicou** kernels GPL para alguns SKUs — mas **não** o nosso.

### 2. TCL Mobile (SourceForge)

- Projeto associado ao mesmo ecossistema TCT.
- **Sem evidência** de pacote 5029Y/TokyoPro na varredura por nome nesta sessão.

### 3. Dumps de firmware `k62v1_64_bsp` (não são fonte)

| Repo | O que é | Utilidade |
|---|---|---|
| [Android-FW-Dumps/alps_k62v1_64_bsp_dump](https://github.com/Android-FW-Dumps/alps_k62v1_64_bsp_dump) | Dump eng ALPS A10 | Formato/partições; **não** kernel source |
| [Redmi-MT6765/alps_k62v1_64_bsp_dump](https://github.com/Redmi-MT6765/alps_k62v1_64_bsp_dump) | Idem | Referência de plataforma |

Fingerprint típico desses dumps: `alps/full_k62v1_64_bsp/.../mp1V91221` — **≠** `TECTOY/.../v4FBP-0`.

### 4. Trees kernel 4.9 MT676x (candidatos de base)

| Candidato | Escopo | Compatibilidade com TokyoPro |
|---|---|---|
| [mediatek-android-development/android_kernel_mediatek_mt6761-62-4.9](https://github.com/mediatek-android-development/android_kernel_mediatek_mt6761-62-4.9) | ALPS 4.9 MT6761/63/65 | **Base possível**; não é build TCT 2022-12; revisar DTS/GPU/TEE |
| [deletescape/mtk-t-alps-release-q0-kernel-4.9](https://github.com/deletescape/mtk-t-alps-release-q0-kernel-4.9) | ALPS Q0 4.9 | Branch **q0** alinhada ao nome `alps-mp-q0.mp1`; ainda assim **não** é o drop TCT `P121` |
| [deadman96385/android_kernel_zte_mt6761](https://github.com/deadman96385/android_kernel_zte_mt6761) | ZTE MT6761 + DTS k61v1 | Família próxima no nome TCT `k61v1`; SoC/board **diferentes** — só referência |
| GPL Alcatel 5059D (MT6739 4.4) | Outro SoC | Irrelevante como base |

### 5. Device tree / TWRP comunitário

- [IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-](https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-) — **recovery prebuilt**, não publica kernel source OEM.
- Útil para recovery; **não** resolve GPL do kernel de sistema.

### 6. AOSP / Android Common Kernel

- `android-4.9` / merges até 4.9.190 existem na história ACK.
- **Não** incluem BSP MediaTek (display, CCCI, Connsys, Trustonic, PowerVR, imgsensor).
- Servem para **diff de CVE/LTS**, não como drop-in.

---

## Critérios de aceitação de um candidato

Antes de compilar ou flashear (futuro, só com autorização):

1. `uname`/banner reconstruído ≈ `4.9.190+` + data próxima **ou** justificada.
2. Diff de `/proc/config.gz` stock vs `.config` candidato (especialmente GPU, TEE, FBE, binder, Connsys).
3. DTS/DTBO: overlay stock (`dtbo_entry0.dtb`) aplicável ou equivalente.
4. Módulos `wlan_drv_gen4m` / `wmt_drv` linkam contra símbolos do novo `Image`.
5. Trustonic 410 + keymaster Trustonic continuam operacionais.
6. Não reutilizar blobs de outro SKU (5028/5129) sem validar sensores/LCM/NFC.

---

## Estratégia recomendada (fonte)

**Ordem:**

1. **Solicitar / monitorar** release GPL TCL/Alcatel para 5029Y (SourceForge + suporte).
2. Enquanto isso, tratar como base de trabalho um tree **ALPS Q0 4.9** + port **seletivo** de DTS a partir do DTB/DTBO stock (engenharia reversa de device tree), **sem** substituir o boot do aparelho até validação em build host.
3. Usar o kernel **prebuilt stock** para a primeira Custom ROM (framework + vendor stock).
4. Só investir em rebuild do kernel quando houver objetivo concreto (backport, fix, módulo) e suite de regressão.

---

## Fatos vs hipóteses

| Tipo | Conteúdo |
|---|---|
| Fato | Não há pacote 5029Y na listagem SourceForge Alcatel consultada |
| Fato | Kernel stock casa com branch naming `alps-mp-q0.mp1` + produto `k62v1_64_bsp` |
| Hipótese | Um tree Q0 genérico + DT do stock pode gerar Image bootável após esforço médio–alto |
| Hipótese | TCL pode ainda publicar o drop sob outro nome de arquivo/SKU regional |
| Risco | Portar de Redmi/ZTE MT6765 “parecido” quebra PowerVR/Trustonic/câmera silenciosamente |

---

## Próximos passos não destrutivos

- [ ] Catalogar strings de drivers (touch, LCM, imgsensor) no `Image` stock vs trees candidatos (diff de símbolos).
- [ ] Pedir fonte GPL formalmente à TCL/TECTOY citando modelo + CUREF.
- [ ] Manter `artifacts/kernel-forensics/` como oracle de comparação.
