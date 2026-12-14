# Pesquisa Trustonic / FBE para Nível 7 (TokyoPro / MT6765)

**Escopo:** compatibilidade legítima com criptografia stock. Sem bypass de chaves, sem format data.

## Estado atual no aparelho (Level 6 exp)

| Item | Evidência |
|---|---|
| Tipo | FBE (`ro.crypto.type=file`) |
| Policy | `fbe.contents=aes-256-xts` · `fbe.filenames=aes-256-cts:v2` (TWRP reconhece) |
| Metadata | `/metadata` → `md_udc` montável; vazio (`lost+found` only) |
| TEE | `/dev/mobicore`, `/dev/mobicore-user`, `/dev/rpmb0` |
| Keymaster | `keymaster_ver=` vazio; sem vendor manifest HAL |
| Vendor montado | não (mapper lê zeros sem contexto Android) |

## Cadeia de decrypt (referência TWRP/MTK)

1. servicemanager / hwservicemanager  
2. **Trustonic** `mcDriverDaemon` + `mcRegistry`  
3. keystore  
4. **keymaster** HAL `.trustonic` (4.0 / 4.1 / KeyMint)  
5. gatekeeper  
6. fscrypt / metadata decrypt → mount `/data`

Fonte consolidada (MediaTek device trees): [lopestom gist — Copying firmware files](https://gist.github.com/lopestom/c4a2648958db5c3db03d32033a3583cd); notas FBE MTK 2025 ([mocn.top](https://blog.mocn.top/posts/67fc599b/)).

## Componentes Trustonic típicos (extrair do **vendor stock**)

Copiar para `recovery/root/vendor/` (ou system conforme tree):

- `vendor/bin/mcDriverDaemon`
- `vendor/bin/hw/android.hardware.keymaster@4.x-service.trustonic` (ou keymint)
- `vendor/bin/hw/android.hardware.gatekeeper@1.0-service`
- `vendor/bin/hw/vendor.trustonic.tee@1.1-service` (se existir)
- `vendor/app/mcRegistry/**`
- `vendor/lib64/libMcClient.so`, `libTEECommon.so`, `libkmsetkey.so`, `libladder.so`, …
- `vendor/lib64/hw/gatekeeper.trustonic.so`, `kmsetkey.trustonic.so`, …
- `vendor/etc/vintf/manifest*.xml` + init `.rc` dos serviços

BoardConfig (já parcial no Level 6 exp):

- `TW_INCLUDE_CRYPTO` / `TW_INCLUDE_CRYPTO_FBE` / `TW_INCLUDE_FBE_METADATA_DECRYPT`
- `TW_USE_FSCRYPT_POLICY := 2` (alinhado a `aes-256-cts:v2`)
- `BOARD_USES_METADATA_PARTITION := true`

Init: iniciar `mobicore` → keymaster/gatekeeper em `hwservicemanager.ready` / `crypto.ready` (padrão trees Trustonic).

## IvanIsOK

- fstab: `/metadata` → `md_udc` (igual ao nosso)
- BoardConfig gerado **sem** flags crypto explícitas; ramdisk de referência traz `libfscrypttwrp.so` + scripts FBE
- Não documenta lista completa de blobs Trustonic no DT público

## Próximos passos seguros

1. Obter `vendor.img` stock (super unpack oficial ou dump mtkclient da partição lógica) **somente leitura**.
2. Inventariar nomes exatos `*trustonic*` / `mcDriver*` / keymaster version.
3. Empacotar no ramdisk TWRP e validar `keymaster_ver` ≠ vazio.
4. Só então tentar decrypt de `/data` — sem format.

## Não fazer

- Format data / change encryption / soft keymaster como substituto de TEE  
- Flash de vbmeta/lk para “desligar” crypto sem necessidade comprovada
