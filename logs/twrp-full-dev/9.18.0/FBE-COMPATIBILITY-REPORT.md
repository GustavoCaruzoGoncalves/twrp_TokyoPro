# FBE-COMPATIBILITY-REPORT — 9.18.0

Herdado e atualizado da fase full-dev:

- Live: **unencrypted** + `encryptable=footer`.  
- FOTA: `fileencryption=aes-256-xts` (não ativo).  
- Unlock FBE: stub **REFUSED**.  
- 9.18.0 corrige **detecção**; **não** implementa desbloqueio.  
- Sem ecrã de senha artificial.  
- Sem conversão FBE / wipe.

Suporte senha crypto Android na TWRP: **NOT SUPPORTED** no baseline atual (e corretamente sem prompt).
