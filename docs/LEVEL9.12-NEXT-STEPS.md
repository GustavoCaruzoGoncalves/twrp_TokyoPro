# Level 9.12 — Próximos passos (L9.13+)

## Fechado sem flash

- Gate SFS4 diagnóstico + bounds  
- Props separadas persist vs tee  
- Testes host + audit  
- Imagem experimental (sem flash)

## Candidatos L9.13 (requerem auth explícita)

1. Flash recovery-only L9.12 + validar `ready=1` com Store 4096 real  
2. Observar se `Mounting partition 1` / TEE HALTED **persistem** sob RO (prova RO↔HALTED)  
3. Alinhar `-r` ao stock (com evidência)  
4. Teste RW **só** com auth + critérios PASS/FAIL (escreve Store naturalmente)

## Não fazer sem auth

- Flash · persist RW · restore 18432 · RPMB write · claims `tee.swd=1` sem prova  
