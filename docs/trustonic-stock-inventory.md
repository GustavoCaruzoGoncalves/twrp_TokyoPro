# Inventário Trustonic — vendor stock FOTA `v4FBP-0`

**Fonte:** TCL FOTA CUREF `5029Y-GB7TBRF2` / tv `4FBPTYP0`  
**Vendor raw SHA-256:** `b0230a2b08e0e6120ea82719f8f02cfd9cadc8bd39a17da90260ee795bfc0412`  
**Export copiado (offline):** `artifacts/firmware_stock_search_20261211/trustonic_export/vendor/`

## Props

```
ro.vendor.mtk_trustonic_tee_support=1
ro.hardware.kmsetkey=trustonic
ro.vendor.build.version.incremental=v4FBP-0
ro.vendor.build.security_patch=2022-12-05
ro.board.platform=mt6765
```

## Binários / serviços (obrigatórios para TWRP FBE)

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

(32-bit espelhos em `vendor/lib/` também presentes.)

## Init

- `vendor/etc/init/trustonic.rc`
- `android.hardware.keymaster@4.0-service.trustonic.rc`
- `android.hardware.gatekeeper@1.0-service.rc`
- `vendor.trustonic.tee@1.0-service.rc`
- `vendor.trustonic.teeregistry@1.0-service.rc`
- `vendor.mediatek.hardware.keymaster_attestation@1.1-service.rc`

## mcRegistry (TAs)

Diretório `vendor/app/mcRegistry/` — ~24 arquivos `.drbin` / `.tlbin` / `.tabin` (lista completa em `extract/trustonic_stack_listing.txt`).

Também necessário em runtime: `/data/vendor/mcRegistry` e/ou `/mnt/vendor/persist/mcRegistry` (não disponível com userdata zerada — esperado para ROM nova / testes com data formatada **só com autorização futura**).

## Relação com dump do aparelho

| Offset | Stock vs device mapper |
|---|---|
| 0–64 MiB | Stock tem FS; device = **zeros** |
| ≥64 MiB | **MD5 idêntico** em todas as janelas amostradas |

Conclusão: o vendor do aparelho **é este pacote**, com os primeiros 64 MiB destruídos.

## Próximo uso (TWRP)

Empacotar `trustonic_export/vendor/` no ramdisk Level 8+ experimental, iniciar `trustonic.rc` / mobicore, validar `keymaster_ver`. **Não flashar vendor no aparelho sem autorização.**
