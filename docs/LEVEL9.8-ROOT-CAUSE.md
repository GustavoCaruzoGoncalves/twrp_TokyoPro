# Level 9.8 — Root cause (stock vs TWRP)

## Evidência consolidada

1. Trustonic **funciona** no Android 10 stock (daemon + Kinibi KM4).  
2. Persist stock = **RW**; TWRP L9.6 = **RO** (política consciente).  
3. Binários Trustonic TWRP = extract stock (MATCH).  
4. Init stock ≠ TWRP: fstab RW, `start` nativo, lista `-r` completa, auth token sob `/data/vendor`.  
5. Falha TWRP: SWd `Mounting partition 1` → MCP 50s → **TEE HALTED**.

## Causa raiz (hipótese principal)

**Secure World mount de Secure Storage falha no ambiente TWRP** sob combinação de:

1. **Persist RO** (diferença #1 vs stock) — bloqueia escritas host que o stock permite durante bootstrap TEE.  
2. **Bootstrap/race** — script + sleep vs `start mobicore` nativo + early_hal KM.  
3. **Lista `-r` incompleta** — drivers SWd em falta (secundário; fault uuid 0705 é comum).

Não é “Trustonic quebrado no device”: stock prova o contrário.

## O que NÃO é

- Corrupção óbvia dos binários no tree TWRP.  
- Necessidade de fabricar Store/authtok.  
- Prova de RPMB write necessária para explicar (ainda não medido com Store hash pós-stock).
