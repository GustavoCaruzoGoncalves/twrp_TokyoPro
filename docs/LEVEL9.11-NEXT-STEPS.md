# Level 9.11 — Próximos passos (sem RW nesta fase)

## Fechado

- Hash pós-stock no disco persist (via TWRP RO)  
- Estrutura SFS4 do Store atual  
- Lacuna: sem binário 18432 preservado; sem hash ADB stock live  
- Gate L9.6 incompatível com Store atual  
- Daemon MATCH; atualização stock **inferida**

## Corrigível **sem** escrever na persist

1. Atualizar `EXPECT_STORE_BYTES` / política do gate para o tamanho/hash **atuais** (ou validar “existe + SFS4 + auth 152” sem cravar 18432).  
2. Alinhar lista `-r` ao stock.  
3. Alinhar ordem init/auth paths (sem tocar conteúdo persist).

## Dados em falta antes de autorizar teste **RW**

| Dado | Porquê |
|------|--------|
| Critérios PASS/FAIL explícitos | evitar “experimento aberto” |
| Aceite de que o daemon **pode** reescrever Store | risco consciente |
| Plano de observação (`Mounting partition 1`, MCP, KM) | atribuir causa |
| Política de **não** restaurar 18432 | evidência histórica only |
| Auth explícita do utilizador | obrigatória |

## Explicitamente fora de escopo até nova auth

- Montar persist RW  
- Restaurar Store 18432  
- Flash / rollback  
- RPMB write / provisionamento  

## Estado a manter

Recovery **L9.6** · sem rollback automático · persist RO em coletas TWRP.
