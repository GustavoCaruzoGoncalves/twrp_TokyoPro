# TWRP Level 9.1 — status (investigation + experimental build)

**Date:** 2026-12-11  
* * Base installed on the device (without flash L9.1):** Level 9-prep `5531b619...d65f`
* *Reference Firmware:** Stock `v4FBP-0` / CUREF `5029Y-GB7TBRF2`
**Artefate:**`builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img` (**not flashed**)
**Espelho:** `builds/mint-repro/twrp-TokyoPro-20261211-174314-level9.1-exp.img`  
**SHA-256:** `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d`  
**Tamanho:** 33 554 432 (32 MiB)  
* ==References====External links==
**Logs prep:** `logs/level9.1-prep-20261211/`  
**Blobs stock arquivados:** `artifacts/level9.1_stock_abi_20261211/`  

## 1. Causa de cada falha (L9-prep)

| Falha | Cause root (evidence) |
|-------|-------------------------|
| `libhidlmemory.so` not found | Ausente no ramdisk TWRP; tee/teeregistry NEEDED → stock `/system/lib64/libhidlmemory.so` (+ `android.hidl.memory@1.0`, token, allocator) |
| `PureSoftKeymasterContext` / `libkeymaster4` | Stock `vendor/lib64/libkeymaster4. only're required **No args** ` ZN9keymaster24PureSoftKeymasterContextC1Ev` and `AndroidKeymaster(Context*, ulong)`. TWRP soft `libpuresoftkeymasterdevice. only exports ctor `(KmVersion, security level)`; `libkeymaster portable` TWRP has ctor **3 args**. ABI = New AOSP  |
| `ctl.start` bloqueado | Init: binary `rootfs` ** or** (even with `system file`) ** without** `domain transition` from `u:r:init:s0` when `seclabel` is not honored on the start path — AOSP message `ComputeContextFromExecutable`. Stock types (`mobicore exec`, ...) **do not map** on policy recovery (“left unmapped”) |
| `keymaster_ver=''` | HAL Trustonic did not link; TWRP crypto not via KM 4.0 |
| `fscrypt_initialize_systemwide_keys` fail | Sem KM Trustonic operacional no momento do decrypt |
| RPMB `mcp_cmd open session res 4` / ERROR -16 | Present with active daemon; nodes `/dev/block/mmcblk0rpmb`, `/dev/rpmb0` exist (RO). Not written. Can affect KM TA after load |

## 2. Identified dependencies (minimum)

### HIDL (system, stock v4FBP-0)

- `libhidlmemory.so`
- `android.hidl.memory@1.0.so`
- `android.hidl.memory.token@1.0.so`
- `android.hidl.allocator@1.0.so`
- `hw/android.hidl.memory@1.0-impl.so`
- `libhidlallocatorutils.so` (auxiliar)
- bin: `android.hidl.allocator@1.0-service` (opt-in)

Already present in TWRP and reused: `libhidlbase`, `libhidltransport`, `libhwbinder`, `libbinder`, `hwservicemanager`.

### Keymaster ABI (alinhar ao vendor Trustonic)

| Lib | Origin stock | SHA-256 (prep) |
|-----|--------------|----------------|
| `libpuresoftkeymasterdevice.so` | `system/lib64/vndk-29/` | `0f03768b…3097` |
| `libkeymaster_portable.so` | `system/lib64/` | `b43f6af7…c22c` |
| `libkeymaster_messages.so` | `system/lib64/` | `518ca208…0693` |
| `libkeymaster4.so` | vendor (already in L8/L9) | `154557c4…48fd` |

* * No** Mix PureSoft TWRP-12 with `libkeymaster4` OEM.

### Daemons / ordem

1. `android.hidl.allocator@1.0-service`  
2. `mcDriverDaemon` (+ TAs subset existentes)  
3. `vendor.trustonic.tee@1.0-service`  
4. `vendor.trustonic.teeregistry@1.0-service`  
5. `android.hardware.keymaster@4.0-service.trustonic`  
6. `android.hardware.gatekeeper@1.0-service` (opcional p/ FBE volume)

## 3. Corrections implemented (tree L9.1)

- Minimum HIDL package in `recovery/root/system/lib64/` (+ allocator bin).
- Empacote stack ABI stock em `vendor/lib64/` **e** mirror em `system/lib64/` (evita shadow do soft TWRP).
- `sepolicy/file contexts` — bins Trustonic/`mcRegistry` → `system file` (not `rootfs`; does not use invalid stock types in recovery).
- `tokyopro trustonic start.sh` + `setprop tokyopro.trustonic.start 1` (trusted bypass of `ctl.start`).
- `TW_DEVICE_VERSION=TokyoPro-level9.1-exp`, prop `ro.twrp.tokyopro.level=9.1-exp`.
- Script `scripts/level9.1-sync-stock-abi.sh`.
- L5–L9 artifacts**preserved** (hashes in `logs/level9. 1-prep-2026121/00-preserve-levels.txt`).

## 4. Compatibilidade das bibliotecas

| Componente | Compatible with TWRP ramdisk? | Nota |
|------------|------------------------------|------|
| Stock `libhidlmemory` + memory/allocator HIDL | Sim (live) | Linka contra `libhidlbase` TWRP; processos sobem |
| Stock VNDK-29 PureSoft + portable/messages | Sim (live) | Solves symbol `PureSoftKeymasterContextC1Ev` |
| Stock `libkeymaster4` + KM Trustonic bin | Sim (live) | Processo KM sobe; TA `teeKeyMaster4` carrega no dmesg |
| Replace only KM soft TWRP | Intencional | Soft TWRP **No* is for Trustonic FBE keys |

## 5. Estado do SELinux

- Recovery: **Permissive**; init `u:r:init:s0`.
- Stock Labels OEM ** invalid** in the policy recovery if applied raw.
- `file_contexts` L9.1 → `system_file` nos bins relevantes.
- `ctl.start` can still fail without type transition `init`→domain; **use** `tokyopro.trustonic.start=1`.
- SELinux is not disabled globally.

## 6. RPMB State (read only)

| Item | Result |
|------|-----------|
| `/dev/block/mmcblk0rpmb` | Presente |
| `/dev/rpmb0` | Presente |
| Writing / provisioning | **Not executed** |
| Erros runtime | ‘open session res 4’ / ERROR -16 after KM; ERROR -1 res 8 in another open |
| Impacto | Possible blocking of operations KM that depend RPMB; TA carries anyway |

## 7. Estado do Keymaster

**Live overlay on L9-prep after push of stock libs:**

- Linker: **OK**
- Processo `keymaster@4.0-service.trustonic`: **running**
- dmesg: `teeKeyMaster4-package-4.0.2` / API 4 — **TA loaded**
- `keymaster ver`: still `'`` in the tested session (TWRP hasn't re-started crypto path)
- ‘functional’ HAL for FBE: **pending** (RPMB + TWRP discovery)

## 8. Estado do Gatekeeper

- Binary rises (already in L9); utility for volume decrypt**unproven**.
- Included in the opt-in L9.1 script.

## 9. Possibilidade de descriptografia FBE

| Criteria | Estado |
|----------|--------|
| Userdata FBE stock | Confirmed (names encrypted in `/date/system`, `ro.crypto. state=encrypted`) |
| Bypass / format / wipe | ** No** |
| KM Trustonic link+TA | Real advance vs L9 |
| `fscrypt` systemwide keys / mount plaintext | * *Not yet** in prep session |
| Expectativa L9.1 flash | Retest decrypt after** `tokyopro.trustonic.start=1` and without format |

## 10. Pendencies

1. Flash L9.1 **only with authorization**.
2. Smoke paridade L6/L9.  
3. `setprop tokyopro.trustonic.start 1` → validar HALs + `keymaster_ver`.  
4. Retest FBE sem wipe.  
5. Diagnosis RPMB RO deeper (why res 4 with TA up).
6. MicroSD/OTG with media.
7. Optional: type transition SELinux minimum if you want `ctl.start` native.

## Rollback (if flash in the future)

```bash
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9-prep.img
# SHA-256: 5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f
# ou L6: builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img
# SHA-256: 7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f
```

## Test procedure (post-authorisation)

1. Pre-checks serial `EYDYTOAQAYLROBWO`, SHA L9.1, size 32 MiB, only `recovery`.
2. 'fastboot flash recovery' (LK, not fastbootd).
3. `fastboot reboot recovery` → smoke UI/ADB/touch.  
4. `adb shell setprop tokyopro.trustonic.start 1`  
5. Verificar processos + dmesg TA Keymaster.  
6. Mount/Decrypt `/data` — **cancelar** se pedir format.  
7. No media: SD/OTG pending.

## Diff resumido vs Level 9-prep

- + HIDL memory/allocator stock  
- + PureSoft/portable/messages ABI stock (vendor+system)  
- + `sepolicy/file_contexts`  
- + starter script / property  
- Version string `level9.1-exp`  
- Kernel/fstab/UI L6 **inalterados** por design  
