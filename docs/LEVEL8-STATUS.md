# TWRP Level 8 experimental — status

**Imagem:** `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img`  
**SHA-256:** `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af`  
**Tamanho:** 33 554 432 (32 MiB)  
**Version:** `TokyoPro-level8-exp`  
**Flash:** **Not authorized / NOT executed**

## Objetivos

Integrar Trustonic **stock** `v4FBP-0` de forma seletiva no ramdisk, sem substituir Level 5/6/7 e sem auto-start agressivo.

## O que entrou (seletivo)

Origin: `artifacts/firmware_stock_search_20261211/trustonic_export/vendor/` → `recovery/root/vendor/`

| Componente | Status |
|---|---|
| `mcDriverDaemon` | Packed; 'mobicore' service ** Disabled** |
| Keymaster 4.0 `.trustonic` | Packed; service**disabled** |
| Gatekeeper 1.0 | Packed; service**disabled** |
| `vendor.trustonic.tee@1.0` / teeregistry | Empacotados; **disabled** |
| `libMcClient.so`, `libTEECommon.so`, `kmsetkey.trustonic.so`, `libMcGatekeeper.so` | Empacotados (arm64) |
| `libkeymaster4*.so`, gatekeeper hw impls | Empacotados |
| `app/mcRegistry/` | 24 files presentes no vendor stock |
| `init.recovery.trustonic.rc` | Importado por `init.recovery.mt6765.rc` |
| Stock `vendor/etc/init/*.rc` | Renomeados `*.stock-disabled` (evita auto-start `class core`) |
| Props | `ro.hardware.kmsetkey=trustonic`, `ro.vendor.mtk_trustonic_tee_support=1` |
| ueventd mobicore | Already present (`ueventd.mt6765. rc`) |
| FBE flags Level 6/7 | Preserved |
| `tokyopro_diag.sh` | Preserved |

## ELF analysis (aarch64)

| Binary | Arch | NEEDED relevantes |
|---|---|---|
| mcDriverDaemon | ELF64 AArch64 | liblog, libc++, libc — **minimum** (good to recover) |
| keymaster@4.0-service.trustonic | ELF64 | libMcClient, libkeymaster4, HIDL keymaster@4.0, libcrypto, libhidlbase… |
| gatekeeper@1.0-service | ELF64 | gatekeeper@1.0 HIDL, libhardware, libhidl* |
| tee / teeregistry services | ELF64 | vendor.trustonic.*.so, libbinder, hidl memory |

HIDL frameworks (`android.hardware.keymaster@4.0.so`, etc.) **No** are on the seller stock export; they are expected to come from the system of the ramdisk TWRP. Pending runtime validation (after authorized flash).

## Limitations / absent ATs

The `trustonic.rc` OEM lists TAs that ** do not exist** in this `winder. img` stock:

`020b`, `030c`, `0514`, `0609`, `0706…7169`, widevine `4018…`, `9073…`, etc.

Level 8 carries only TAs **presents**. Impact: extra DRM/fp/spi features may be missing; keymaster/sec may depend on TAs present (`0512` sec, `020f` utils) — **to be confirmed in runtime**.

## WHAT DOES NOT Level 8 do alone

- It doesn't restore a seller on the super device.
- It does not guarantee userdata decrypt (userdata without F2FS valid in samples).
- Do not replace need for complete hwservicemanager/keystore for FBE.
- Microtrust (`teei daemon`) continues **absent** (correct for this HW).

## Validation made

- Build WSL OK (~1m49s).
- `mcDriverDaemon' present in the exit ramdisk.
- Hash gerado; Level 5/6/7 revalidados intactos.

## Pending validation (requires flash authorization)

1. Flash**only**`recovery` (not recovery2) with Level 8.  
2. Boot Vol+; ADB; `sh /system/bin/tokyopro diag.sh`.
3. `setprop ctl.start mobicore` → logs `/dev/mobicore*`.  
4. Tentativa controlada keymaster (se hwservicemanager up).  
5. Return immediately to Level 6/5 if regression.

## Riscos de instalar Level 8

- Low to brik (only recovery; recovery2 intact).  
- Medium for IU/crypto regression if libs conflict.  
- Restore: Level 6 ou Level 5 milestone.
