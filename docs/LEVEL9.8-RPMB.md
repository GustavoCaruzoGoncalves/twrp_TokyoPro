# Level 9.8 — RPMB / Secure Storage (leitura)

## Stock

- Sem acesso shell a `/sys` RPMB / `mmc_rpmb` (permission denied).  
- Inferência: Secure Storage Trustonic operacional (KM TEE + daemon estável).  
- **Sem** provas de escrita RPMB nesta fase (política L9.8).

## TWRP L9.6

- Persist host RO; Store/authtok/backup não escritos pelo host.  
- SWd ainda tenta montar Secure FS (`partition 1`) — tipicamente envolve estado em RPMB/TEE, não só host RO.

## Hipótese

RO no host **não** impede a tentativa de mount SWd; pode falhar se o SWd esperar metadados host RW ou sincronização com RPMB que o stock completa com RW.  
**Não** recriar arquivos TEE nem escrever RPMB.
