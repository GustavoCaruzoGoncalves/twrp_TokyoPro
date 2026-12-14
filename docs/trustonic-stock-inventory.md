# Trustonic Inventory — stock vendor FOTA `v4FBP-0`

**Source:** TCL FOTA CUREF `5029Y-GB7TBRF2` / tv `4FBPTYP0`  
**Vendor raw SHA-256:** `b0230a2b08e0e6120ea82719f8f02cfd9cadc8bd39a17da90260ee795bfc0412`  
**Export copied (offline):** `artifacts/firmware stock search 2026121/trust export/vendor/`

## Props

```
ro.vendor.mtk_trustonic_tee_support=1
ro.hardware.kmsetkey=trustonic
ro.vendor.build.version.incremental=v4FBP-0
ro.vendor.build.security_patch=2022-12-05
ro.board.platform=mt6765
```

## Binaries / services (required for TWRP FBE)

| Caminho | SHA-256 (prefix) | Papel |
|---|---|---|
| `vendor/bin/mcDriverDaemon` | `cbe99b0e…affe6` | Daemon MobiCore |
| `vendor/bin/hw/android.hardware.keymaster@4.0-service.trustonic` | `d6b43f8d…e28e` | Keymaster 4.0 HAL |
| `vendor/bin/hw/android.hardware.gatekeeper@1.0-service` | `53fe8392…474a` | Gatekeeper |
| `vendor/bin/hw/vendor.trustonic.tee@1.0-service` | `93c753b7…363f` | TEE HIDL |
| `vendor/bin/hw/vendor.trustonic.teeregistry@1.0-service` | `0485072c…dfa6c` | Registry HIDL |
| `vendor/bin/hw/vendor.mediatek.hardware.keymaster_attestation@1.1-service` | — | Attestation MTK |
| `vendor/bin/kmsetkey_ca` | — | Keybox helper |

## Bibliotecas

| Caminho | SHA-256 |
|---|---|
| `vendor/lib64/libMcClient.so` | `b95dd4b3…ef03` |
| `vendor/lib64/libTEECommon.so` | `705e2cdc…21fb` |
| `vendor/lib64/hw/kmsetkey.trustonic.so` | `352d817a…5289` |
| `vendor/lib64/hw/libMcGatekeeper.so` | — |
| `vendor/lib64/libkmsetkey.so` | — |
| `vendor/lib64/libkeymaster4.so` / `libkeymaster4support.so` | — |
| `vendor/lib64/vendor.trustonic.tee@1.0.so` | — |
| `vendor/lib64/vendor.trustonic.teeregistry@1.0.so` | — |

(32-bit mirrors in 'vendor/lib/' also present.)

## Init

- `vendor/etc/init/trustonic.rc`
- `android.hardware.keymaster@4.0-service.trustonic.rc`
- `android.hardware.gatekeeper@1.0-service.rc`
- `vendor.trustonic.tee@1.0-service.rc`
- `vendor.trustonic.teeregistry@1.0-service.rc`
- `vendor.mediatek.hardware.keymaster_attestation@1.1-service.rc`

## mcRegistry (TAs)

Directory `vendor/app/mcRegistry/` — ~24 files `.drbin` / `.tlbin` / `.tabin` (full list in `extract/trustonic stack listing.txt`).

Also required in runtime: `/date/vendor/mcRegistry` and/or `/mnt/vendor/persist/mcRegistry` (not available with zero userdata — expected for new ROM / tests with formatted date** only with future authorisation**).

## Relationship with device dump

| Offset | Stock vs device mapper |
|---|---|
| 0–64 MiB | Stock tem FS; device = **zeros** |
| ≥64 MiB | **Identical ID5** on all sampled windows |

Conclusion: the vendor of the device ** is this package**, with the first 64 MiB destroyed.

## Next use (TWRP)

Packaging `trustonic export/vendor/` in the experimental 8+ ramdisk level, start `trustonic.rc` / mobicore, validate `keymaster ver`. ** Do not flash vendor on the device without authorization.**
