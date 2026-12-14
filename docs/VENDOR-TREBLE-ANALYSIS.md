# Vendor / Treble Analysis — Stock v4FBP-0

**Date:** 2026-12-11  
**Sources:** live + `winder. img` stock (`simg2img` → ext4 → `debugfs`)
**Artefatos:** `artifacts/kernel-forensics/vendor-extract/`, `artifacts/kernel-forensics/live/`

---

## Summary

The stock vendor is **Android 10 / API 29 / VNDK 29**, Project Treble **enabled**, VNDK isolation (`namespace. default.isolated = true` in `/system/etc/ld.config.29. txt` section `[solder]`). HALs are predominantly HIDL** (hwbinder). TEE **Trustonic**; GPU **PowerVR**; RIL/camera/Wi-Fi strongly **MediaTek**.

This favors **framework-only upgrades** (GSI/system custom) ** Since** the vendor remains intact — experience already observed in the project (GSI rises; broken vendor knocks down HALs).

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
| A/B | no (`slot count` 0) |

Fabricante vendor: **TCL**; marca comercial: **TECTOY**.

---

## VINTF

### Device manifest (`/vendor/etc/vintf/manifest.xml`)

- **51 HALs** declaradas (HIDL / hwbinder, mapper passthrough).
- `<sepolicy><version>29.0</version></sepolicy>`
- No target-level Modern explicit FCM in the vendor manifest (standard A10).

### Compatibility matrix device

`compatibility matrix. xml` vendor requires frameworks Basic HIDL + ==References====External links==

### ODM overlays

‘/odm/etc/vintf/’ contains dozens of manifestations by SKU (5028/5029/5128/5129, EEA, RU, TECTOY, etc.), including ‘manifest 5029Yeu5029ytectoy dsds.xml’ — shared multi-SKU family.

---

## HAL Inventory (preserve × adapt)

### AOSP HIDL — preservar com framework novo (Treble)

| HAL | Version | Notas |
|---|---|---|
| audio / effect | 5.0 | MTK service |
| bluetooth / bt.audio | 1.0 / 2.0 | |
| camera.provider | 2.4 | `camerahalserver` |
| drm | 1.0 + 1.2 clearkey/widevine | |
| gatekeeper | 1.0 | |
| gnss | 1.1 + 2.0 | |
| graphics allocator/composer/mapper | 2.0 / 2.1 / 2.1 | PowerVR stack |
| health | 2.0 | |
| keymaster | **4.0 Trustonic** | Critical FBE/TEE |
| light / memtrack / vibrator | 2.0 / 1.0 / 1.0 | |
| power | 1.3 | + HALs MTK power |
| sensors | 2.0 | |
| thermal | 1.0 | |
| usb | 1.1 | |
| wifi / hostapd / supplicant | 1.3 / 1.1 / 1.2 | |
| fingerprint | 2.1 | + Focaltech/Goodix/SW vendors |
| media.omx | 1.0 | |

### Vendor MediaTek / TCL / Trustonic — preserve; framework must tolerate

| HAL | Papel |
|---|---|
| `vendor.mediatek.hardware.*` (power, pq, nvram, lbs, mms, gpu, radioex via libs, …) | Stack MTK |
| `vendor.trustonic.tee` / `teeregistry` / `tui` | TEE userspace |
| `vendor.tct.hardware.radio.simlock` | Simlock TCT |
| `vendor.focaltech` / `goodix` / `sw.swfingerprint` | Biometria |
| NFC / secure_element (ODM/services) | ST (`st21nfc` no I2C) |

### Services `/seller/bin/hw` (debugfs proven sample)

Inclui: `android.hardware.keymaster@4.0-service.trustonic`, `camerahalserver`, `android.hardware.audio@5.0-service-mediatek`, Wi‑Fi lazy MTK, graphics 2.x, gatekeeper, health, USB, sensors, `vendor.trustonic.*`, `vendor.mediatek.hardware.mtkpower@1.0-service`, etc. (44 entradas em `/vendor/bin/hw`).

---

## What a younger framework requires from the vendor

| Tema | TokyoPro Situation | Impacto |
|---|---|---|
| HIDL → AIDL migration (A12+) | Vendor **HIDL only** | Frameworks novos ainda falam HIDL via adapters; **OK** se FCM/GSI permitir |
| VNDK 29 | Presente; isolation true | Newer GSI **can** be used (Google GSI criteria); VNDK APEX in the system |
| Graphics | Composer 2.1 / Allocator 2.0 | Enough up to typical A11–A13 tracks; A14+ can require PHH patches |
| Keymaster 4.0 Trustonic | Sem StrongBox/AIDL KeyMint | A13+ KeyMint: depende de wrappers; risco em attestation/FBE edge cases |
| Camera 2.4 HIDL | Sem AIDL camera | GSI/Lineage costuma funcionar com quirks MTK |
| Radio | HIDL + `mtkradioex` | RIL is fragile point in GSI MTK |
| SEPolicy | 29.0 | Newer framework brings sepolicy itself; old vendor labels → denials |

---

## Preservar vs reconstruir

| Camada | Recommendation |
|---|---|
| `vendor` + `odm` stock | **Preservar** como baseline da ROM |
| HALs Trustonic / keymaster / gatekeeper | * * Do not replace** without complete stack TEE |
| Graphics PowerVR | ** Preserve** blobs; no font |
| Wi‑Fi/BT `.ko` + HALs | Preserve; Rebuild only with married kernel source |
| Framework `system`/`product` | Replaceable (GSI or DT Lineage) |
| kernel boot | Manter stock na 1ª ROM |

**Rebuild vender from zero** only if there is new BSP MediaTek + recompilable blobs — out of current reach.

---

## Treble: GSI 

**Project History Fact:** GSI in system already started components with invalid vendor → proof Partial treble, not daily ROM test.

Minimum checklist for “usable” with A10 vendor:

1. Integrity Vendor/ODM (hash vs firmware).
2. Boot stock (kernel 4.9.190+).
3. Keymaster/gatekeeper/TEE up → FBE.
4. RIL, Wi-Fi, audio, display, touch, GPS.
5. No denials SELinux full boot criticisms.

---

## File Evidence

- `artifacts/kernel-forensics/vendor-extract/files/etc/vintf/manifest.xml`
- `.../compatibility_matrix.xml`
- `.../build.prop`
- `.../bin_hw_names.txt`, `lib64_hw_names.txt`
- `artifacts/kernel-forensics/live/lshal.txt`
- `artifacts/kernel-forensics/live/ld.config.29.txt`
