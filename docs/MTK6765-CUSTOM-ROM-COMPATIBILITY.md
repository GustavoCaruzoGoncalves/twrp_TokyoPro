# Compatibilidade Custom ROM — MT6765 × TokyoPro

**Data:** 2026-12-11  
**Objetivo:** cruzar precedentes MT6765/P22 com o stock TokyoPro e avaliar três estratégias.

Baseline TokyoPro (fatos — `docs/KERNEL-FORENSICS.md`, `VENDOR-TREBLE-ANALYSIS.md`):

- Kernel **4.9.190+** stock, clang 9.0.3, ALPS `q0.mp1`, `k62v1_64_bsp`
- Vendor **A10 / VNDK 29**, HIDL, Treble, VNDK isolated
- GPU **PowerVR RGX** (`m1.9ED4940716` / libs `libIMGegl`/`libPVR*`)
- TEE **Trustonic 410** + keymaster@4.0-service.trustonic
- Dynamic partitions, **não A/B**
- Sem fonte OEM publicada

---

## Comparação lado a lado

| Aspecto | TokyoPro | ellis (Moto) | gta7lite (Samsung) | certus (Xiaomi) |
|---|---|---|---|---|
| SoC | MT6765 | MT6765 G25 | MT8768T/mt6765 | MT6762 P22 |
| GPU | PowerVR | PowerVR GE8320 | PowerVR GE8320 | PowerVR GE8320 |
| Kernel ROM | 4.9.190+ | **4.19** | **4.19.325** | **4.9.205** |
| Fonte kernel | Não | Sim (LOS) | Sim (community) | Sim (lotus) |
| Vendor base | A10 VNDK29 | ~A11/12 shipping 30/31 | ~A11 + shims | MIUI A8.1 → rebuild |
| TEE/KM | Trustonic 410 | KM 4.1 HIDL (Moto/MTK) | Samsung KM | (MIUI stack) |
| A/B | Não | Sim | Não | Não |
| LOS teto evid. | — | **24.0** | **22.2** | **20** |

---

## O que os precedentes ensinam tecnicamente

### Framework ↔ Vendor

- Treble + VNDK isolation (TokyoPro: **sim**) permite system mais novo.
- Devices que chegaram a A15+ **não** ficaram no vendor A10 intocado: extract + shims (`libbinder-v32` no Samsung) + shipping API atualizado.
- HIDL permanece viável até A17 no ellis (audio 7.0, KM 4.1) — **AIDL total não é pré-requisito**, mas versões de HAL sobem.

### Kernel

- MT6765 “moderno” na Lineage = **4.19** com Connsys gen4m ainda presente (patches Gerrit wlan).
- 4.9 só sustentou **LOS 20** de forma clara na família PowerVR/P22 (certus) e **LOS 22.2** em Qualcomm (sargo).
- binderfs/namespaces: TokyoPro stock não tem; sargo trees longamente patchados têm o necessário para A15.

### Graphics / PowerVR

- Blobs `libPVR*` + composer 2.1 são o padrão comum (Samsung proprietary-files).
- Reutilizar **blobs TokyoPro** com framework novo é o caminho curto; misturar PVR de outro OEM = risco alto.

### Trustonic

- Nenhum precedente MT6765 LOS alto usa exatamente Trustonic 410 documentado como no TCL.
- Samsung/Moto usam stacks KM próprios.
- **Maior obstáculo específico do TokyoPro** para subir de versão sem quebrar FBE.

---

## Três estratégias

### A. LineageOS sobre kernel 4.9 original + vendor stock

| | |
|---|---|
| Ideia | boot/kernel/vendor stock; system Lineage |
| Viabilidade | **Alta** para LOS 18.1–19.1; **média** para 20; **baixa–média** para 21+ |
| Esforço | Baixo–médio (DT + overlays + sepolicy) |
| Riscos | Denials SELinux; RIL/câmera/TEE; FBE |
| Dependências | Vendor íntegro; TWRP; extract props |
| Precedentes | Certus≈LOS20 em 4.9 PowerVR; GSI Treble no próprio aparelho |
| Limitações | Fora matriz “confortável” A14+; sem backports de eBPF |

**Diário esperado:** A11–A12 sólido; A13 possível com combate a bugs.

### B. Kernel 4.9 com backports (fonte adaptada)

| | |
|---|---|
| Ideia | Manter major 4.9; portar BPF/MADV/cgroup/SELinux/features A15–A16 |
| Viabilidade | **Média** *se* houver tree ALPS Q0; **baixa** sem fonte |
| Esforço | Alto |
| Riscos | Quebra `.ko` Connsys / Trustonic / PowerVR ABI |
| Dependências | GPL ou ALPS próximo + rebuild módulos |
| Precedentes | sargo msm-4.9 → 22.2 oficial / 23.2 unoff.; lotus 4.9.205 |
| Limitações | LOS oficial para 4.9 para em **22.2**; A16 fica unoff. |

**Diário esperado:** A13–A15 *se* backports e validação hardware fecharem; A16 só experimental.

### C. Port / atualização de kernel (alvo 4.19 família MT6765)

| | |
|---|---|
| Ideia | Base `android_kernel_motorola_mt6765` ou Samsung 4.19 + DT TokyoPro |
| Viabilidade | **Baixa–média** (precedente SoC+GPU existe; port TCL é outro produto) |
| Esforço | **Muito alto** |
| Riscos | Modem, display, Trustonic, touch, imgsensor, DTBO |
| Dependências | Engenharia DT a partir de DTB stock; possivelmente blobs re-linkados |
| Precedentes | ellis → A17; gta7lite → A15 |
| Limitações | Não é “ligar um defconfig”; é reescrever board support |

**Diário esperado:** único caminho com precedente MT6765 para **A15–A17**.

---

## Patches / shims reaproveitáveis (com verificação)

| Origem | Candidato a estudo | Checagem obrigatória |
|---|---|---|
| moto mt6765-common | `device/mediatek/sepolicy_vndr`, FCM Mediatek, init `fstab.mt6765`, Wi‑Fi WMT props | Partitions A/B vs não-A/B TokyoPro |
| gta7lite | Lista `libPVR*`, VNDK versioned libs, BoardConfig header v2 offsets | Offsets ramdisk/tags ≠ TokyoPro stock |
| sargo write-up | Checklist backports A16 | Só após fonte 4.9 bootável |
| certus | Abordagem LOS 20 em 4.9 PowerVR | Board/DT completamente diferente |

**Não** copiar: `Image`, DTBO, vendor blobs, Trustonic firmware, modem `md1img` de outro aparelho.

---

## Maiores obstáculos TokyoPro (ordenados)

1. **Ausência de fonte kernel OEM** (bloqueia B e C).  
2. **Trustonic 410 + FBE** (precedentes altos usam outros KM).  
3. **Vendor A10** vs shipping 30/31 dos ports A15+.  
4. **Connsys gen4m `.ko`** acoplados ao Image 4.9.190.  
5. **PowerVR userspace** version-locked ao kernel/ION/M4U MTK.  
6. Política LOS: **A16 oficial** exige eBPF que 4.9 stock não tem.
