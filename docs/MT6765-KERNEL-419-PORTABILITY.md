# Portabilidade kernel 4.19 MT6765 — ellis × TokyoPro

**Date:** 2026-12-11  
**Complementa:** `ELLIS-KERNEL-ANALYSIS.md`, forensics TokyoPro (`KERNEL-FORENSICS.md`).

---

## Matriz de compatibilidade

| Domain | TokyoPro (stock) | ellis (LOS 24 / 4.19) | Compatibilidade |
|---|---|---|---|
| SoC | MT6765 | Helio G25 (MT6765) | ** High** (same family) |
| Arch | ARM64 | ARM64 | **Alta** |
| Plataforma nome | `k62v1_64_bsp` / path Image | `mt6765` + defconfig `k62v1_64_bsp` no tree | ** Average** (shared name; BSP was different) |
| ALPS / generation | `alps-mp-q0.mp1` / kernel **4.9.190+** | ALPS **kernel-4.19.325** (tiramisu build configs) | **Baixa como drop-in**; **alta como base de port** |
| GPU HW | PowerVR RGX (GE8320-class) | PowerVR GE8320 | **Alta (HW)** |
| GPU DDK KM | `m1.9ED4940716` | build `doma` → **m1.13ED5776728** | **Baixa (ABI/userspace)** |
| GPU userspace | `libIMGegl` / PVR TCL A10 | `gralloc.rogue` / PVR Moto extract | ** Do not mix blindly** |
| TEE | Trustonic **410** | Trustonic (Kconfig default **500**; KM **4.1** service) | ** Low-average** (TEE / blobs version) |
| Keymaster | `@4.0-service.trustonic` | `@4.1-service.trustonic` | Requer stack userspace alinhado |
| Wi‑Fi stack | `wlan drv gen4m` + WMT (modules 4.9) | **gen4m source**in-tree 4.19 | **Alta se recompilar**; **nula** com `.ko` 4.9 |
| FM | (drv stock) | `MT6631_FM` | Verificar chip Connsys TokyoPro |
| Display res | **720×1520** | **720×1600** | Diferente |
| LCM | `tokyo_ft8006p`, `ili9881h/82n`, `ft8006s` | Mot HX/NT/ILI Panels | **Incompatible** — port drivers LCM TCL |
| Touch | **Focaltech `fts_ts`** | Himax / Ilitek / NT36 MMI | **Incompatible** — port/adapt fts |
| Camera | OV/S5K/GC lista TCL | hi1336 / ov02b1b / sc500cs… Mot | **Incompatible** — port imgsensor |
| PMIC | MT6357 | MT6357 | **Alta** |
| Charger | bq2560x + mt6370 (sysfs) | bq25601 + mt6370 + PD extras | ** Medium–high** (DT/config) |
| Modem | MD1 support / CCCI stock | `CONFIG_MTK_MD1_SUPPORT=9` | **Hypothesis** of similarity; validate NVRAM/md1img |
| USB | mt6765-usb20 | USB PD / Type-C flags ellis | Adaptar DT |
| Audio | MTK A10 HALs | MTK + extras Mot (AW8155…) | Userspace + DT |
| Sensors | stk / akm etc. | Moto algo (ALS/PS, gestures) | Reescrever DT/drivers board |
| Partitions | Dynamic, not A/B** | Dynamic, **A/B**, recovery-as-boot | **BoardConfig diferente** |
| Vendor | A10 VNDK 29 | shipping API 30/31 + extract | Do not reuse Mot vendor in TCL |
| AVB | unlocked / orange | AVB DT habilitado | Partial signature procedure |

---

## Three possibilities

### 1. Adapt ellis kernel 4.19 to TokyoPro

| | |
|---|---|
| Ideia | Fork `android_kernel_motorola_mt6765` + `tokyopro.config` + DTS/DTBO derivados do stock |
| Viabilidade | ** Average** — best public starting point MT6765+PowerVR+Trustonic+gen4m |
| O que reutilizar | Core MT6765, Connsys gen4m**source**, GUD Trustonic, GPU KM m1.13, gpufreq/GED, infra ALPS |
| What ** not** reuse | ellis.config (LCM/touch/cam), DT overlays Mot, binary image, vendor Mot, A/B assumptions |
| Effort | **High**(months): complete DT from DTB/DTBO/IKCONFIG TokyoPro + port LCM/fts/imgsensor |
| Risco | tee.img 410 vs driver 500; PVR userspace; modem; display bring-up |

### 2. MediaTek tree of origin (4.19 BSP) as its own base

| | |
|---|---|
| Ideia | Use the same repo (already multi-board) from `k62v1 64 bsp defconfig` + overlays TCL, **without** inherit `ellis. config` |
| Viabilidade | ** Medium–high as method** (is the correct engineering path) |
| Vantagem vs “copiar ellis” | Menos lixo Mot; nome de produto alinhado a `k62v1_64_bsp` |
| Dependency | It is still the tree Lineage/Motorola (ALPS origin); there is no drop GPL TCL 4.19 |
| Effort | Similar to (1); cleaner organization |
| Risco | Tree k62 defconfig **not**Trustonic alloy – need to merge options of `motorola/base defconfig` |

**Relative verdict:** (2) is preferable to “port literal ellis”; ellis proves that the tree** works in product**, and common Mot is a reference to Trustonic/GPU/Connsys configs.

### 3. Manter 4.9 e backports progressivos

| | |
|---|---|
| Ideia | Source ALPS Q0 / lotus-like + backports sargo style |
| Viabilidade | ** Immediate download** (without source OEM TokyoPro); **average** if GPL appears |
| Effort | High in safety/eBPF; lower in DT (already known as 4.9) |
| Teto LOS oficial | **22.2 (A15)**; A16 only unoff. |
| Risco | Without source, there is nothing to safely backdoor |

---

## Drivers: portar / reescrever / substituir

| Componente | Action | Source available? |
|---|---|---|
| Kernel core MT6765 | Reutilizar tree 4.19 | Sim (Lineage) |
| Connsys WMT + **gen4m** | **Recompile** no 4.19; 4.9 | Sim in-tree |
| PowerVR KM | Compilar m1.13 (`doma`); alinhar **userspace** | KM yes; UM = extract Mot **or**find DDK compatible (TCL m1.9 **not** on tree) |
| Trustonic GUD | Compilar do tree; casar com **tee.img** / daemon | Partial — version 410 vs 500 is risk |
| LCM Tokyo | **Port** Image/GPL drivers if they appear; other than reverse engineering / extract from 4.9 source | ** No** on tree ellis |
| Touch Focaltech | Portar `fts` para 4.19 / integrar TPD | ** No** (ellis uses other CIs) |
| Imgsensor TCL | Portar lista CONFIG_CUSTOM_KERNEL_IMGSENSOR | ** No** on tree Mot |
| Fingerprint Focaltech/Goodix/SW | Userspace HALs stock + kernel nodes | Partial |
| Audio / USB / sensors | DT + HALs vendor A10 ou Mot shims | Misto |
| Modem CCCI | Flags MD1 + firmware `md1img` stock | Hypothesis; testing only with safe future protocol |

**Rule:** modules `.ko` Connsys from stock **4.9 do not work** in 4.19 — kernel ABI fact; tree ellis already brings the source to rebuild.

---

## GPU PowerVR — detalhe

| Camada | TokyoPro | After port 4.19 (ellis path) |
|---|---|---|
| HW | RGX | RGX |
| KM no kernel | m1.9 (built-in stock) | m1.13 (source tree) |
| UM | blobs TCL A10 | Need A new KM compatible** |

Scenes:

1. **Use A Moto/ellis** with KM m1.13 — possible if BVNC/GE8320 marry; validate only in built host + authorized future boot.
2. **Maintain a TCL m1.9** with KM m1.13 — **probable failure**.  
3. **Find DDK m1.9 to 4.19** — **is not** in this tree; hypothesis without proof.

---

## Trustonic / Keymaster

| | TokyoPro | ellis tree / vendor |
|---|---|---|
| Kernel flag | Trustonic **410** | Support y; Kconfig default **500** |
| KM HAL | 4.0 Trustonic | **4.1** Trustonic |
| Daemon | mcDriverDaemon (stock) | mcDriverDaemon (extract) |

Port 4.19 **not** removes the need for TEE; may **require**to update TEE/KM userspace and possibly incompatibility with `tee.img` TCL 410. This is one of the biggest risks of “Sustainable Android” post-port.

---

## Vendor / VINTF / Android 14–17

A kernel 4.19**alone** does not enable Android 17. Ellis reaches LOS 24.0 because it combines:

- Kernel 4.19 with features required by recent LOS policy  
- Vendor extract shipping **30/31**  
- HALs atualizados (audio 7.0, KM 4.1, etc.)  
- sepolicy + FCM Mediatek Lineage  

Para TokyoPro:

| Alvo | Kernel 4.19 ajuda? | Vendor A10 basta? |
|---|---|---|
| Android 14 | Yes (required in practice for sustainability) | Maybe c/ shims; fragile |
| Android 15 | Sim (alinhado a LOS 22) | Rebuild/extract quase certo |
| Android 16 | Yes (eBPF/politics); still unoff. if gaps | Rebuild |
| Android 17 | Sim (precedente ellis) | ** No** – Needs modern vendor |

---

## Estimated effort (order of magnitude)

| Fase | Content | Effort |
|---|---|---|
| F0 | Inventory DT stock → dtsi skeleton | Semanas |
| F1 | Boot 4.19 UART/fb + Tokyo CML | Alto |
| F2 | Touch + charging + USB | Medium–high |
| F3 | Connsys rebuild + Wi‑Fi/BT | Medium (source exists) |
| F4 | GPU KM+UM alinhados | Alto |
| F5 | Trustonic/FBE | Alto / incerto |
| F6 | Camera / RIL | Alto |
| F7 | Vendor/LOS 21–24 | Projeto paralelo |

**Total:** Large size design** (comparable to new device bring-up), not a defconfig cherry-pick.
