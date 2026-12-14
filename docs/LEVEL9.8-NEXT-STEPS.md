# Level 9.8 — Próximos passos (sem flash nesta fase)

## Fechado no L9.8 (stock only)

- Inventário Trustonic runtime stock.  
- Persist RW vs RO documentado.  
- Diff init / `-r` / binários MATCH.  
- Root cause: SWd Secure FS mount + ambiente TWRP (RO + bootstrap).

## Pendente (precisa autorização explícita)

1. **Hash Store RO** após boot stock — flash TWRP L9.6 recovery-only + mount RO, sem escrita.  
2. **L9.9 candidatos** (só com auth):  
   - experimentar mount persist **RW temporário** só para bootstrap TEE (risco: write persist);  
   - alinhar `-r` ao stock;  
   - alinhar ordem `start`/KM ao stock;  
   - **não** RPMB write / wipe / fabricar TEE files.

## Política

Recovery-only quando autorizado; persist RO default; sem wipe/RPMB write; sem git push.
