# FBE-COMPATIBILITY-REPORT — TokyoPro

## Compatibilidade teórica (FOTA / AOSP 10)

| Requisito | Estado |
|---|---|
| Android 10 + fscrypt v2 | Alinhado a `TW_USE_FSCRYPT_POLICY=2` |
| `fileencryption=aes-256-xts` no FOTA | Presente |
| Metadata `md_udc` | Presente (first_stage_mount) |
| userdata f2fs | Presente |
| Keymaster 4.0 Trustonic | Presente no vendor |
| Gatekeeper Trustonic | Presente |
| TWRP `TW_INCLUDE_CRYPTO` / `_FBE` / metadata decrypt | **true** no BoardConfig |

## Compatibilidade prática (baseline live)

| Requisito | Estado |
|---|---|
| Vendor fstab FBE | **NÃO** — `encryptable=footer` |
| `ro.crypto.state=encrypted` | **NÃO** — `unencrypted` |
| Chaves DE/CE / user_keys | **NÃO** |
| Prompt senha TWRP | **NÃO aplicável** ao estado atual |
| Unlock CE em recovery | **Stub REFUSED** |

**Veredicto:** a **plataforma pode** correr FBE (FOTA), mas o **dispositivo atual não está em FBE**. Qualquer “suporte FBE” na TWRP permanece **não validável em hardware** até existir userdata realmente criptografado — o que exige autorização à parte (tipicamente wipe + vendor FOTA) e **não** faz parte desta fase.

## Integração TWRP existente (código)

| Peça | Avaliação |
|---|---|
| Decrypt path genérico TWRP 12.1 | Presente |
| fstab recovery com fileencryption | **Desalinhado** do live → falsos positivos `Is_Encrypted` |
| `tokyopro_fbe_unlock.sh` | Recusa explícita (seguro para RO) |
| keystore2 em recovery | Historicamente problemático (crash loop); documentado L9.17.7 |
| HALs Trustonic | Não substituir por stubs de sucesso |

## Pedido de senha Android na TWRP

| Afirmação | Estado |
|---|---|
| “TWRP deveria pedir PIN porque o Android pede” | **Falso** no baseline atual |
| “Ausência de pedido = FBE quebrado” | **Incompleto** — ausência esperada se unencrypted |
| “Suporte senha concluído” | **NÃO** — falta FBE real + fluxo CE validado |

## Pré-requisitos para validação futura de FBE+TWRP (só com nova auth)

1. TEE estável (`TEE HALTED=0`, Store íntegro).  
2. Decisão explícita de aceitar **wipe userdata** (ou outro método autorizado).  
3. Vendor/fstab com `fileencryption=aes-256-xts`.  
4. Wizard + PIN novo → `ro.crypto.state=encrypted`, DE/CE presentes.  
5. Só então: recovery com detecção correta + prompt + unlock sem stubs falsos.  
6. Rollback plan para nofbe se falhar.

**Nenhuma destas etapas está autorizada agora.**
