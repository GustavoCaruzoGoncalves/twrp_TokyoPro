# Viabilidade de Custom ROM — TECTOY ON (TokyoPro / 5029Y)

**Date:** 2026-12-11  
**Scope:** parallel study to TWRP. **No change in system/vendor/boot in this step.

## Contexto

- Stock Android 10 (ODM: `QP1A.190711.020`, incremental `v4FBP-0`, TCL/TECTOY).
- On the apparatus today: **GSI A13** in `system` + **SWIDER DESTROYED** + userdata looking zero.
- No ROM stock complete local; firmware Alcatel 5029Y public candidate.

Old userdata decrypt and new ROM boot are**independent problems**. Wipe/date format (only with future authorisation) would be required for clean ROM — **do not**do now.

## Treble / GSI

| Item | Evidence |
|---|---|
| Treble | Family TCL 5029Y is Project Treble; GSI A13 ** has already been written in `system` |
| GSI result | System rises as image; ** Dead winder** → Missing HALs → incomplete Android boot |
| Next GSI test | Only after **Valid stock seller** restored (or compatible port vendor) |

Recommendation: first recover 'seller' (+ `odm`) stock; then test GSI (Phh/Lineage GSI) with A/B slot as LP.

## Arquitetura observada

| Camada | Estado |
|---|---|
| SoC | MT6765 / Helio P22 (`ro.hardware=mt6762` board name comum) |
| Kernel | Prebuild recovery/boot MTK; cmdline `JRD VERSION MARK ... ` |
| Super / LP | Dynamic: `system`, `vendor`, `odm` (+ names ` a/ b` in the metadata) |
| VNDK | Stock Android 10 → VNDK 29 esperado no vendor |
| VINTF/FCM | MDG brings multi-SKU demonstrations 5028/5029; HALs radio/NFC/SE in the ODM overlay |
| AVB | `vbmeta*` presentes; recovery custom usa test-keys / flags 3 em builds TWRP |
| DTB/DTBO | Prebuilts no device tree TWRP; dump stock em `artifacts/device_dump_*` |

## HALs / drivers

- Trustonic TEE (kernel nodes vivos; userspace no vendor danificado).
- MediaTek radio (`mtkradioex`), camera (`mtkcam` strings on remnant vendor), PowerVR GPU strings.
- No mountable vendor → incomplete HAL inventory up to firmware unpack.

## Caminhos de Custom ROM (ordem sugerida)

1. **TWRP stable** (currently) — selective backup/flash.
2. **Recover stock vendor** from validated firmware 5029Y (without playing userdata).
3. **GSI test** with restored vendor (Android 10/11/13 GSI according to VNDK).
4. **Device tree Lineage/crDroid** separado (`device/TCL/TokyoPro` ROM tree ≠ recovery tree).
5. Build kernel itself only if sources are obtained (today: prebuild).

## Riscos

- Flash from `super`/wrong winder → logical crack (mitigate with mtkclient dumps).
- AVB / Orange state already unlocked — yet vbmeta matters.
- NVRAM/IMEI: nunca incluir em experimentos de ROM.
- Trustonic/RPMB: new ROM can recreate FBE; ** does not recover old data if zero userdata.

## Veredito inicial

**Viable**, with critical dependence of **solder stock**. The device has already been shown to accept GSI in the system, which is a positive Treble signal. Current lock = vendor. Custom ROM should be **repository/separate project** from TWRP.
