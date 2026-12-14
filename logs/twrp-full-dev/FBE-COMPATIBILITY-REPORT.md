# FBE-COMPATIBILITY-REPORT — TokyoPro

## Theoretical compatibility (FOTA / AOSP 10)

| Requisito | Estado |
|---|---|
| Android 10 + fscrypt v2 | Alinhado a `TW_USE_FSCRYPT_POLICY=2` |
| `fileencryption=aes-256-xts` no FOTA | Presente |
| Metadata `md_udc` | Presente (first_stage_mount) |
| userdata f2fs | Presente |
| Keymaster 4.0 Trustonic | Presente no vendor |
| Gatekeeper Trustonic | Presente |
| TWRP `TW_INCLUDE_CRYPTO` / `_FBE` / metadata decrypt | **true** no BoardConfig |

## Practical compatibility (baseline live)

| Requisito | Estado |
|---|---|
| Vendor fstab FBE | ** NO** — `encryptable=footer` |
| `ro.crypto.state=encrypted` | ** NO** — ‘unencrypted’ |
| Chaves DE/CE / user_keys | ** NO** |
| Prompt senha TWRP | **Not applicable** to current status |
| Unlock CE em recovery | **Stub REFUSED** |

**Verdict:** the **platform may** run FBE (FOTA), but the current device is not in FBE**. Any “FBE support” in TWRP remains unvalidable in hardware** until there is actually encrypted userdata — which requires separate authorization (typically wipe + FOTA vendor) and **not** is part of this phase.

## Existing TWRP integration (code)

| Ask. | Evaluation |
|---|---|
| Generic Decrypt path TWRP 12.1 | Presente |
| fstab recovery com fileencryption | **Desalinhado** do live → falsos positivos `Is_Encrypted` |
| `tokyopro_fbe_unlock.sh` | Explicit refusal (insurance for RO) |
| keystore2 em recovery | Historically problematic (crash loop); documented L9.17.7 |
| HALs Trustonic | Do not replace with successful stubs |

## Pedido de senha Android na TWRP

| Statement | Estado |
|---|---|
| “TWRP deveria pedir PIN porque o Android pede” | **Falso** no baseline atual |
| “No application = broken FBE” | ** Incomplete** — expected absence if unencrypted |
| “End password support” | ** NO** — real FBE missing + validated EC flow |

## Prerequisites for future validation of FBE+TWRP (only with new auth)

1. Stable TEE (`TEE HALTED=0`, Store intact).
2. Explicit decision to accept **wipe userdata** (or other authorised method).
3. Vendor/fstab com `fileencryption=aes-256-xts`.  
4. Wizard + PIN novo → `ro.crypto.state=encrypted`, DE/CE presentes.  
5. Only then: recovery with correct detection + prompt + unlock without false stubs.
6. Rollback plan for nofbe if it fails.

* *None of these steps is authorized now. **
