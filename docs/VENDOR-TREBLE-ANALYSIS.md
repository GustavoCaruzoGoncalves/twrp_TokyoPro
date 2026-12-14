# Análise Vendor / Treble — stock v4FBP-0

**Data:** 2026-12-11  
**Fontes:** aparelho live + `vendor.img` stock (`simg2img` → ext4 → `debugfs`)  
**Artefatos:** `artifacts/kernel-forensics/vendor-extract/`, `artifacts/kernel-forensics/live/`

---

## Resumo

O vendor stock é **Android 10 / API 29 / VNDK 29**, Project Treble **habilitado**, com isolamento VNDK (`namespace.default.isolated = true` em `/system/etc/ld.config.29.txt` seção `[vendor]`). HALs são predominantemente **HIDL** (hwbinder). TEE **Trustonic**; GPU **PowerVR**; RIL/câmera/Wi‑Fi fortemente **MediaTek**.

Isso favorece **framework-only upgrades** (GSI / system custom) **desde que** o vendor permaneça íntegro — experiência já observada no projeto (GSI sobe; vendor quebrado derruba HALs).

---

## Identidade vendor

| Prop / campo | Valor |
|---|---|
| `ro.vendor.build.version.release` | 10 |
| `ro.vendor.build.version.sdk` | 29 |
| `ro.vendor.build.version.incremental` | v4FBP-0 |
| `ro.vendor.build.id` | QP1A.190711.020 |
| `ro.vendor.build.security_patch` | 2022-12-05 |
| `ro.vendor.build.date` | Mon Dec 12 11:55:21 CST 2022 |
| `ro.product.first_api_level` | 29 |
| `ro.vndk.version` | 29 |
| `ro.treble.enabled` | true |
| `ro.board.platform` | mt6765 |
| `ro.vendor.mediatek.version.branch` | alps-mp-q0.mp1 |
| `ro.vendor.mediatek.version.release` | alps-mp-q0.mp1-V1_tct.q0mp1.k61v1.64.bsp_P121 |
| `ro.vendor.mtk_trustonic_tee_support` | 1 |
| `ro.hardware.kmsetkey` | trustonic |
| `ro.hardware.egl` | mtk |
| `ro.vendor.wlan.gen` | gen4m |
| Dynamic partitions | true |
| A/B | não (`slot_count` 0) |

Fabricante vendor: **TCL**; marca comercial: **TECTOY**.

---

## VINTF

### Device manifest (`/vendor/etc/vintf/manifest.xml`)

- **51 HALs** declaradas (HIDL / hwbinder, mapper passthrough).
- `<sepolicy><version>29.0</version></sepolicy>`
- Sem `target-level` FCM moderno explícito no manifest vendor (padrão A10).

### Compatibility matrix device

`compatibility_matrix.xml` vendor exige frameworks HIDL básicos + **vendor-ndk 29** + **system-sdk 29**.

### ODM overlays

`/odm/etc/vintf/` contém dezenas de manifests por SKU (5028/5029/5128/5129, EEA, RU, TECTOY, etc.), inclusive `manifest_5029Yeu5029ytectoy_dsds.xml` — família multi-SKU compartilhada.

---

## Inventário HAL (preservar × adaptar)

### AOSP HIDL — preservar com framework novo (Treble)

| HAL | Versão | Notas |
|---|---|---|
| audio / effect | 5.0 | MTK service |
| bluetooth / bt.audio | 1.0 / 2.0 | |
| camera.provider | 2.4 | `camerahalserver` |
| drm | 1.0 + 1.2 clearkey/widevine | |
| gatekeeper | 1.0 | |
| gnss | 1.1 + 2.0 | |
| graphics allocator/composer/mapper | 2.0 / 2.1 / 2.1 | PowerVR stack |
| health | 2.0 | |
| keymaster | **4.0 Trustonic** | Crítico FBE/TEE |
| light / memtrack / vibrator | 2.0 / 1.0 / 1.0 | |
| power | 1.3 | + HALs MTK power |
| sensors | 2.0 | |
| thermal | 1.0 | |
| usb | 1.1 | |
| wifi / hostapd / supplicant | 1.3 / 1.1 / 1.2 | |
| fingerprint | 2.1 | + Focaltech/Goodix/SW vendors |
| media.omx | 1.0 | |

### Vendor MediaTek / TCL / Trustonic — preservar; framework deve tolerar

| HAL | Papel |
|---|---|
| `vendor.mediatek.hardware.*` (power, pq, nvram, lbs, mms, gpu, radioex via libs, …) | Stack MTK |
| `vendor.trustonic.tee` / `teeregistry` / `tui` | TEE userspace |
| `vendor.tct.hardware.radio.simlock` | Simlock TCT |
| `vendor.focaltech` / `goodix` / `sw.swfingerprint` | Biometria |
| NFC / secure_element (ODM/services) | ST (`st21nfc` no I2C) |

### Serviços `/vendor/bin/hw` (amostra comprovada via debugfs)

Inclui: `android.hardware.keymaster@4.0-service.trustonic`, `camerahalserver`, `android.hardware.audio@5.0-service-mediatek`, Wi‑Fi lazy MTK, graphics 2.x, gatekeeper, health, USB, sensors, `vendor.trustonic.*`, `vendor.mediatek.hardware.mtkpower@1.0-service`, etc. (44 entradas em `/vendor/bin/hw`).

---

## O que um framework mais novo exige do vendor

| Tema | Situação TokyoPro | Impacto |
|---|---|---|
| HIDL → AIDL migration (A12+) | Vendor **só HIDL** | Frameworks novos ainda falam HIDL via adapters; **OK** se FCM/GSI permitir |
| VNDK 29 | Presente; isolation true | GSI mais nova **pode** ser usada (critério Google GSI); VNDK APEX no system |
| Graphics | Composer 2.1 / Allocator 2.0 | Suficiente até faixas A11–A13 típicas; A14+ pode exigir patches PHH |
| Keymaster 4.0 Trustonic | Sem StrongBox/AIDL KeyMint | A13+ KeyMint: depende de wrappers; risco em attestation/FBE edge cases |
| Camera 2.4 HIDL | Sem AIDL camera | GSI/Lineage costuma funcionar com quirks MTK |
| Radio | HIDL + `mtkradioex` | RIL é ponto frágil em GSI MTK |
| SEPolicy | 29.0 | Framework mais novo traz sepolicy própria; vendor labels antigas → denials |

---

## Preservar vs reconstruir

| Camada | Recomendação |
|---|---|
| `vendor` + `odm` stock | **Preservar** como baseline da ROM |
| HALs Trustonic / keymaster / gatekeeper | **Não substituir** sem stack TEE completo |
| Graphics PowerVR | **Preservar** blobs; sem fonte |
| Wi‑Fi/BT `.ko` + HALs | Preservar; rebuild só com kernel source casado |
| Framework `system`/`product` | Substituível (GSI ou DT Lineage) |
| `boot` kernel | Manter stock na 1ª ROM |

**Reconstruir vendor do zero** só se houver BSP MediaTek novo + blobs recompiláveis — fora do alcance atual.

---

## Treble: GSI ≠ ROM utilizável

**Fato histórico do projeto:** GSI no `system` já inicializou componentes com vendor inválido → prova Treble parcial, **não** prova ROM diária.

Checklist mínimo para “utilizável” com vendor A10:

1. Vendor/ODM íntegros (hash vs firmware).
2. Boot stock (kernel 4.9.190+).
3. Keymaster/gatekeeper/TEE up → FBE.
4. RIL, Wi‑Fi, áudio, display, touch, GPS.
5. Sem denials SELinux críticos em boot completo.

---

## Evidências de arquivos

- `artifacts/kernel-forensics/vendor-extract/files/etc/vintf/manifest.xml`
- `.../compatibility_matrix.xml`
- `.../build.prop`
- `.../bin_hw_names.txt`, `lib64_hw_names.txt`
- `artifacts/kernel-forensics/live/lshal.txt`
- `artifacts/kernel-forensics/live/ld.config.29.txt`
