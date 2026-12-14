# Android Search 16 / LineageOS 23 on old devices

**Date:** 2026-12-11  
**Question:** Has anyone reached Android 16 with old hardware/kernel verifiable? How?

---

## Resposta curta

| Pergunta | Evidence-based response |
|---|---|
| Existe MT6765 com LOS 23 / Android 16? | **Not found** with kernel 4.9. MT6765 official (**ellis**) is in **Los 24.0**, but with kernel **4.19**. |
| Existe MediaTek 4.9 em Android 16? | * *No verifiable precedent** in this research. |
| Existe *algum* 4.9 em Android 16? | **Yes** — Pixel 3a (`sargo`), Qualcomm, **unofficial**, published code. |
| LineageOS oficial permite 4.9 em A16? | ** No** — only up to **22.2**; 23+ requires eBPF ~5.4-equivalent. |

---

## Caso 1 — Pixel 3a / LineageOS 23.2 (Android 16) em kernel 4.9

### Identidade

| # | Campo | Valor |
|---|---|---|
| 1 | Modelo | Google Pixel 3a (`sargo`) |
| 2 | SoC | Qualcomm SDM670 |
| 3 | Kernel | **4.9.337** (tree msm-4.9 com backports) |
| 4 | Vendor | Blobs aligned to **lineage-22.2** (not pure GSI) |
| 5 | Android original | up to 12 Google |
| 6 | Device tree | [xbill9/android_device_google_bonito](https://github.com/xbill9/android_device_google_bonito) (bonito/sargo family) |
| 7 | Kernel | [xbill9/android_kernel_google_msm-4.9](https://github.com/xbill9/android_kernel_google_msm-4.9) tag `lineage-23.2-sargo-20261021` |
| 8 | GSI vs ROM | **Specific ROM** Lineage 23.2 |
| 9 | Kernel atualizado? | Same ** Major 4.9**, with backports (not GKI 5.10+) |
| 10 | Backports | Sim — documentados |
| 11 | HALs adaptadas | DT/netd/camera fixes; vendor 22.2 reutilizado |
| 12 | O que falta | Calls, date, BT, audio, GPS, NFC, FP**not tested** in write-up |
| 13 | Journal? | Author recommends **22.2** for daily use; 23.2 = spare/experimental |

Sources:

- https://dev.to/gde/android-16-on-a-49-kernel-lineageos-232-on-the-pixel-3a-5e79  
- https://github.com/xbill9/android_kernel_google_msm-4.9/releases/tag/lineage-23.2-sargo-20261021  
- Official wiki sargo: official ** Only up to 22.2**

### Bloqueios A16 que o autor encontrou no 4.9

1. **`MADV_WIPEONFORK`** (userspace A16 ↔ kernel; flag desde Linux 4.14 → backport).  
2. **Format / check SELinux** incompatible until adjustment policy/kernel path.  
3. **Option of mount cgroup** required by modern init/netd.

In addition: BPF was already backported ~level 5.4 in this tree (previous work) — aligned with the LOS requirement of eBPF.

### Quality differentiation (sarch 23.2)

| Camada | Estado reportado |
|---|---|
| Boot | ✓ SELinux enforcing, slot successful |
| Framework | ✓ sobe |
| HALs core (Wi‑Fi, cameras) | ✓ testados no write-up |
| Radio / BT / audio / GPS |  |
| Daily use |  |

**Type of evidence:** confirmed (code + release + technical article). **No**transferable 1:1 to MTK.

---

## Caso 2 — Motorola ellis MT6765 em LOS 24.0 (Android 17)

It's not Android 16-on-4.9; it's the MT6765+PowerVR family.

| Campo | Valor |
|---|---|
| Modelo | moto g pure |
| SoC / GPU | MT6765 / PowerVR GE8320 |
| Kernel | **4.19** Lineage font |
| Vendor | extract Motorola (shipping API 30/31) |
| Strategy | **Updating kernel + rebuild vendor**, do not keep 4.9 stock |

Proof: TokyoPro family **can**get to modern Android ** If there is suitable kernel source and row vendor — the path used by the Lineage industry **was “new framework + boot 4.9 stock”.

---

## Caso 3 — Samsung gta7lite LOS 22.2 (A15), PowerVR, kernel 4.19

Confirma A15 em MT6765+PowerVR com:

- Kernel **4.19.325** compilado do tree Samsung.  
- Vendor Samsung + shims VNDK (`libbinder-v32`, etc.).  
- Keymaster**Samsung**, not Trustonic.

Useful as reference for PowerVR blobs and BoardConfig MT6765; not as recipe A16-on-4.9.

---

## Caso 4 — Xiaomi certus LOS 20 em 4.9 PowerVR

Teto **confirmed** for P22/PowerVR/**4.9** in community: **Android 13**.  
No evidence of A16.

---

## How they managed to advance (technical standards)

### Standard α — Maintain 4.9 + backports + relatively new vendor (sargo)

- Framework LOS 22/23.  
- Kernel 4.9 com **anos** de backports BPF/Android.  
- Vendor is not raw A10; accompanied Pixel/LOS.  
- On time for every A16 boot break.

### Standard β — Up kernel to 4.19 + rebuilt vendor (ellis / gta7lite)

- Abre A15–A17 oficiais.  
- Requires OEM GPL or near tree + DT port/drivers.  
- HALs HIDL ainda presentes (audio 7.0, KM 4.1 no Moto).

### Standard γ — GSI on stock vendor

- Treble proof; incomplete hardware.  
- **No** equals LOS 23 sustainable.

---

## Relevance to TokyoPro

| Elemento A16 | TokyoPro hoje | Gap |
|---|---|---|
| eBPF 5.4-eq | 4.9.190+ OEM; Partial BPF ('GCROUP BPF`) | High — no source to bear 1:1 |
| MADV_WIPEONFORK | Desconhecido no Image stock | Probably necessary backport |
| binderfs | Ausente | Can be required in new paths |
| namespaces / cgroup pids | Off | Init moderno pode exigir |
| Vendor | A10 VNDK29 Trustonic KM4.0 | Longe de vendor ellis/sargo |
| kernel font | Ausente | Bloqueia α e β |

**Technical hypothesis:** a port A16 in Tokyo Pro is only believable after (1) obtain/adapt font 4.9 with backports sargo style ** or** (2) port to 4.19 ellis style. Both are multi-month projects; (2) has official MT6765+PowerVR precedent.

**Possibility without proof:** “someone flashed GSI A16 in TokyoPro and boota Launcher” — not researched as proof of daily ROM.

---

## Conclusion of this research

Android 16 em hardware antigo **existe** (sargo 4.9 unoff.; ellis MT6765 com 4.19 em A17).  
Android 16 in **MT6765 + kernel 4.9** It has a verifiable precedent.  
For TokyoPro, A16 today is **R&D**, not product meta.
