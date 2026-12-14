# Portabilidade kernel 4.19 MT6765 — ellis × TokyoPro

**Data:** 2026-12-11  
**Complementa:** `ELLIS-KERNEL-ANALYSIS.md`, forensics TokyoPro (`KERNEL-FORENSICS.md`).

---

## Matriz de compatibilidade

| Domínio | TokyoPro (stock) | ellis (LOS 24 / 4.19) | Compatibilidade |
|---|---|---|---|
| SoC | MT6765 | Helio G25 (MT6765) | **Alta** (mesma família) |
| Arch | ARM64 | ARM64 | **Alta** |
| Plataforma nome | `k62v1_64_bsp` / path Image | `mt6765` + defconfig `k62v1_64_bsp` no tree | **Média** (nome compartilhado; BSP era diferente) |
| ALPS / geração | `alps-mp-q0.mp1` / kernel **4.9.190+** | ALPS **kernel-4.19.325** (tiramisu build configs) | **Baixa como drop-in**; **alta como base de port** |
| GPU HW | PowerVR RGX (GE8320-class) | PowerVR GE8320 | **Alta (HW)** |
| GPU DDK KM | `m1.9ED4940716` | build `doma` → **m1.13ED5776728** | **Baixa (ABI/userspace)** |
| GPU userspace | `libIMGegl` / PVR TCL A10 | `gralloc.rogue` / PVR Moto extract | **Não misturar às cegas** |
| TEE | Trustonic **410** | Trustonic (Kconfig default **500**; KM **4.1** service) | **Média–baixa** (versão TEE / blobs) |
| Keymaster | `@4.0-service.trustonic` | `@4.1-service.trustonic` | Requer stack userspace alinhado |
| Wi‑Fi stack | `wlan_drv_gen4m` + WMT (módulos 4.9) | **gen4m fonte** in-tree 4.19 | **Alta se recompilar**; **nula** com `.ko` 4.9 |
| FM | (drv stock) | `MT6631_FM` | Verificar chip Connsys TokyoPro |
| Display res | **720×1520** | **720×1600** | Diferente |
| LCM | `tokyo_ft8006p`, `ili9881h/82n`, `ft8006s` | Painéis Mot HX/NT/ILI | **Incompatível** — portar drivers LCM TCL |
| Touch | **Focaltech `fts_ts`** | Himax / Ilitek / NT36 MMI | **Incompatível** — portar/adaptar fts |
| Camera | OV/S5K/GC lista TCL | hi1336 / ov02b1b / sc500cs… Mot | **Incompatível** — portar imgsensor |
| PMIC | MT6357 | MT6357 | **Alta** |
| Charger | bq2560x + mt6370 (sysfs) | bq25601 + mt6370 + PD extras | **Média–alta** (DT/config) |
| Modem | MD1 support / CCCI stock | `CONFIG_MTK_MD1_SUPPORT=9` | **Hipótese** de similaridade; validar NVRAM/md1img |
| USB | mt6765-usb20 | USB PD / Type-C flags ellis | Adaptar DT |
| Audio | MTK A10 HALs | MTK + extras Mot (AW8155…) | Userspace + DT |
| Sensors | stk / akm etc. | Moto algo (ALS/PS, gestures) | Reescrever DT/drivers board |
| Partitions | dynamic, **não A/B** | dynamic, **A/B**, recovery-as-boot | **BoardConfig diferente** |
| Vendor | A10 VNDK 29 | shipping API 30/31 + extract | Não reutilizar vendor Mot no TCL |
| AVB | unlocked / orange | AVB DT habilitado | Processo de assinatura à parte |

---

## Três possibilidades

### 1. Adaptar o kernel 4.19 do ellis para o TokyoPro

| | |
|---|---|
| Ideia | Fork `android_kernel_motorola_mt6765` + `tokyopro.config` + DTS/DTBO derivados do stock |
| Viabilidade | **Média** — melhor ponto de partida público MT6765+PowerVR+Trustonic+gen4m |
| O que reutilizar | Core MT6765, Connsys gen4m **fonte**, GUD Trustonic, GPU KM m1.13, gpufreq/GED, infra ALPS |
| O que **não** reutilizar | ellis.config (LCM/touch/cam), DT overlays Mot, Image binário, vendor Mot, A/B assumptions |
| Esforço | **Alto** (meses): DT completo a partir de DTB/DTBO/IKCONFIG TokyoPro + port LCM/fts/imgsensor |
| Risco | tee.img 410 vs driver 500; PVR userspace; modem; display bring-up |

### 2. Árvore MediaTek de origem (4.19 BSP) como base própria

| | |
|---|---|
| Ideia | Usar o mesmo repo (já é multi-board) partindo de `k62v1_64_bsp_defconfig` + overlays TCL, **sem** herdar `ellis.config` |
| Viabilidade | **Média–alta como método** (é o caminho correto de engenharia) |
| Vantagem vs “copiar ellis” | Menos lixo Mot; nome de produto alinhado a `k62v1_64_bsp` |
| Dependência | Continua sendo o tree Lineage/Motorola (origem ALPS); não há drop GPL TCL 4.19 |
| Esforço | Similar ao (1); organização mais limpa |
| Risco | Defconfig k62 do tree **não** liga Trustonic — precisa fundir opções do `motorola/base_defconfig` |

**Veredito relativo:** (2) é preferível a “portar ellis literal”; ellis prova que a árvore **funciona em produto**, e o common Mot é referência de configs Trustonic/GPU/Connsys.

### 3. Manter 4.9 e backports progressivos

| | |
|---|---|
| Ideia | Fonte ALPS Q0 / lotus-like + backports estilo sargo |
| Viabilidade | **Baixa imediata** (sem fonte OEM TokyoPro); **média** se aparecer GPL |
| Esforço | Alto em segurança/eBPF; menor em DT (já conhecido no 4.9) |
| Teto LOS oficial | **22.2 (A15)**; A16 só unoff. |
| Risco | Sem fonte, não há o que backportar com segurança |

---

## Drivers: portar / reescrever / substituir

| Componente | Ação | Fonte disponível? |
|---|---|---|
| Kernel core MT6765 | Reutilizar tree 4.19 | Sim (Lineage) |
| Connsys WMT + **gen4m** | **Recompilar** no 4.19; **não** carregar `.ko` 4.9 | Sim in-tree |
| PowerVR KM | Compilar m1.13 (`doma`); alinhar **userspace** | KM sim; UM = extract Mot **ou** achar DDK compatível (TCL m1.9 **não** no tree) |
| Trustonic GUD | Compilar do tree; casar com **tee.img** / daemon | Parcial — versão 410 vs 500 é risco |
| LCM Tokyo | **Portar** drivers do Image/GPL se surgir; senão engenharia reversa / extrair de 4.9 source | **Não** no tree ellis |
| Touch Focaltech | Portar `fts` para 4.19 / integrar TPD | **Não** (ellis usa outras ICs) |
| Imgsensor TCL | Portar lista CONFIG_CUSTOM_KERNEL_IMGSENSOR | **Não** no tree Mot |
| Fingerprint Focaltech/Goodix/SW | Userspace HALs stock + nós kernel | Parcial |
| Audio / USB / sensors | DT + HALs vendor A10 ou Mot shims | Misto |
| Modem CCCI | Flags MD1 + firmware `md1img` stock | Hipótese; testar só com protocolo seguro futuro |

**Regra:** módulos `.ko` Connsys do stock **4.9 não funcionam** em 4.19 — fato de ABI de kernel; o tree ellis já traz a fonte para rebuild.

---

## GPU PowerVR — detalhe

| Camada | TokyoPro | Após port 4.19 (caminho ellis) |
|---|---|---|
| HW | RGX | RGX |
| KM no kernel | m1.9 (built-in stock) | m1.13 (fonte tree) |
| UM | blobs TCL A10 | Precisa UM **compatível com KM novo** |

Cenários:

1. **Usar UM Moto/ellis** com KM m1.13 — possível se BVNC/GE8320 casar; validar só em build host + boot futuro autorizado.  
2. **Manter UM TCL m1.9** com KM m1.13 — **provável falha**.  
3. **Encontrar DDK m1.9 para 4.19** — **não está** neste tree; hipótese sem comprovação.

---

## Trustonic / Keymaster

| | TokyoPro | ellis tree / vendor |
|---|---|---|
| Kernel flag | Trustonic **410** | Support y; Kconfig default **500** |
| KM HAL | 4.0 Trustonic | **4.1** Trustonic |
| Daemon | mcDriverDaemon (stock) | mcDriverDaemon (extract) |

Port 4.19 **não** remove a necessidade de TEE; pode **exigir** atualizar userspace TEE/KM e possivelmente incompatibilidade com `tee.img` TCL 410. Isso é um dos maiores riscos de “Android sustentável” pós-port.

---

## Vendor / VINTF / Android 14–17

Um kernel 4.19 **sozinho** não viabiliza Android 17. O ellis chega a LOS 24.0 porque combina:

- Kernel 4.19 com features exigidas pela política LOS recente  
- Vendor extract shipping **30/31**  
- HALs atualizados (audio 7.0, KM 4.1, etc.)  
- sepolicy + FCM Mediatek Lineage  

Para TokyoPro:

| Alvo | Kernel 4.19 ajuda? | Vendor A10 basta? |
|---|---|---|
| Android 14 | Sim (necessário na prática p/ sustentabilidade) | Talvez c/ shims; frágil |
| Android 15 | Sim (alinhado a LOS 22) | Rebuild/extract quase certo |
| Android 16 | Sim (eBPF/política); ainda unoff. se gaps | Rebuild |
| Android 17 | Sim (precedente ellis) | **Não** — precisa vendor moderno |

---

## Esforço estimado (ordem de grandeza)

| Fase | Conteúdo | Esforço |
|---|---|---|
| F0 | Inventário DT stock → dtsi skeleton | Semanas |
| F1 | Boot 4.19 UART/fb + LCM Tokyo | Alto |
| F2 | Touch + charging + USB | Médio–alto |
| F3 | Connsys rebuild + Wi‑Fi/BT | Médio (fonte existe) |
| F4 | GPU KM+UM alinhados | Alto |
| F5 | Trustonic/FBE | Alto / incerto |
| F6 | Câmera / RIL | Alto |
| F7 | Vendor/LOS 21–24 | Projeto paralelo |

**Total:** projeto de **grande porte** (comparável a bring-up de device novo), não um “cherry-pick de defconfig”.
