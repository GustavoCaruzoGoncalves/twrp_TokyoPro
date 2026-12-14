# Level 7 experimental — preparação (sem flash)

**Imagem:** `builds/experimental/twrp-TokyoPro-20261211-134124-level7-exp.img`  
**SHA-256:** `578be3c5073c610d359ad7e0d1919226c65eec692154edfb2010809e95cc41f2`  
**Tamanho:** 33 554 432 bytes (32 MiB)  
**Versão:** `3.7.1_12-TokyoPro-level7-exp`

## Alterações vs Level 6

- `TW_DEVICE_VERSION` → `TokyoPro-level7-exp`
- Script RO `recovery/root/system/bin/tokyopro_diag.sh`
- `init.recovery.tokyopro_diag.rc` (serviço oneshot desabilitado; start manual)
- Comentários fstab/BoardConfig alinhados à investigação vendor/GSI/Trustonic
- Flags FBE Level 6 **preservadas** (`TW_INCLUDE_CRYPTO_FBE`, policy v2, metadata)

## O que NÃO entrou

- Blobs Trustonic empacotados (vendor stock ainda necessário)
- Qualquer flash automático
- Alteração em Level 5 / Level 6 / dumps

## Riscos se flashar

- Baixos para UI/ADB/touch (base Level 6)
- **Não** resolve `/data` sozinho (userdata zerada + sem keymaster)
- Restore: Level 6 ou Level 5 milestone

## Autorização

Aguardar revisão do usuário antes de `fastboot flash recovery`.
