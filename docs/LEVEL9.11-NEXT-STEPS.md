# Level 9.11 — Next steps (no RW at this stage)

## Fechado

- Post-stock hash on persist disk (via TWRP RO)
- Estrutura SFS4 do Store atual  
- Lacuna: no binary 18432 preserved; no hash ADB stock live
- Gate L9.6 incompatible with current Store
- Daemon MATCH; Stock Update **Inferred**

## Correct ** without** write on persist

1. Update `EXPECT STORE BYTES` / gate policy to the current size/hash** (or validate "exist + SFS4 + auth 152" without nail 18432).
2. Alinhar lista `-r` ao stock.  
3. Align order init/auth paths (without playing content persist).

## Dados em falta antes de autorizar teste **RW**

| Dado | Why? |
|------|--------|
| Criteria PASS/FAIL Explicit | evitar “experimento aberto” |
| Aceite de que o daemon **pode** reescrever Store | risco consciente |
| Observation Plan (`Mounting Partition 1`, MCP, KM) | atribuir causa |
| Policy to restore 18432 | historical evidence only |
| User explicit Auth | mandatory |

## Explicitly out of scope until new auth

- Montar persist RW  
- Restaurar Store 18432  
- Flash/rollback
- RPMB write / provisionamento  

## Estado a manter

Recovery **L9.6** · no automatic rollback · persist RO in TWRP collections.
