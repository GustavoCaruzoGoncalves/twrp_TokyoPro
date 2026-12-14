# Trustonic Search / FBE for Level 7 (TokyoPro / MT6765)

** Scope:** Legitimate compatibility with stock encryption. No key bypasses, no date format.

## Current state on the device (Level 6 exp)

| Item | Evidence |
|---|---|
| Tipo | FBE (`ro.crypto.type=file`) |
| Policy | `fbe.contents=aes-256-xts` · `fbe.filenames=aes-256-cts:v2` (TWRP reconhece) |
| Metadata | `/metadata` → `md udc` mountable; empty (`lost+found` only) |
| TEE | `/dev/mobicore`, `/dev/mobicore-user`, `/dev/rpmb0` |
| Keymaster | `keymaster_ver=` vazio; sem vendor manifest HAL |
| Vendor montado | no (mapper reads zeros without Android context) |

## Decrypt chain (TWRP/MTK reference)

1. servicemanager / hwservicemanager  
2. **Trustonic** `mcDriverDaemon` + `mcRegistry`  
3. keystore  
4. **keymaster** HAL `.trustonic` (4.0 / 4.1 / KeyMint)  
5. gatekeeper  
6. fscrypt / metadata decrypt → mount `/data`

Consolidated source (MediaTek device trees): [lopestom gist — Copying firmware files](https://gist.github.com/lopestom/c4a2648958db5c3db03d32033a3583cd); FBE notes MTK 2025 ([mocn.top](https://blog.mocn.top/posts/67fc599b/)).

## Typical Trustonic components (extract from the** stock vendor**)

Copy to `recovery/root/vendor/` (or system as tree):

- `vendor/bin/mcDriverDaemon`
- `vendor/bin/hw/android.hardware.keymaster@4.x-service.trustonic` (ou keymint)
- `vendor/bin/hw/android.hardware.gatekeeper@1.0-service`
- `vendor/bin/hw/vendor.trustonic.tee@1.1-service` (se existir)
- `vendor/app/mcRegistry/**`
- `vendor/lib64/libMcClient.so`, `libTEECommon.so`, `libkmsetkey.so`, `libladder.so`, …
- `vendor/lib64/hw/gatekeeper.trustonic.so`, `kmsetkey.trustonic.so`, …
- ‘vendor/etc/vintf/manifest’. xml` + service init `.rc`

BoardConfig (already partial in Level 6 exp):

- `TW_INCLUDE_CRYPTO` / `TW_INCLUDE_CRYPTO_FBE` / `TW_INCLUDE_FBE_METADATA_DECRYPT`
- `TW_USE_FSCRYPT_POLICY := 2` (alinhado a `aes-256-cts:v2`)
- `BOARD_USES_METADATA_PARTITION := true`

Init: start `mobicore` → keymaster/gatekeeper in `hwservicemanager.ready` / `crypto.ready` (Trustonic tree standard).

## IvanIsOK

- fstab: `/metadata` → `md_udc` (igual ao nosso)
- generated BoardConfig **No explicit crypto flags; reference ramdisk brings `libfscrypttwrp. so` + FBE scripts
- No full list of Trustonic blobs in public DT

## Next safe steps

1. Get `vendor. img` stock (official super unpack or mtkclient dump of logical partition) ** Reading only**.
2. Inventariar nomes exatos `*trustonic*` / `mcDriver*` / keymaster version.
3. Empacotar no ramdisk TWRP e validar `keymaster_ver` ≠ vazio.
4. Only then try '/date' decrypt — no format.

## Do Not Do

- Format data / change encryption / soft keymaster como substituto de TEE  
- Flash de vbmeta/lk para “desligar” crypto sem necessidade comprovada
