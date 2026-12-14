# Level 9.13 — Próximos passos (proposta L9.14 — sem implementação aqui)

## Fechado

- L9.12 flash + readback + boot  
- Gate SFS4 diag funciona em hardware  
- Trustonic avança até mount/format SFS e **HALTED** sob RO  

## Proposta L9.14 (requer auth explícita)

1. Teste controlado de persist **RW temporário** só para bootstrap TEE, com:
   - critérios PASS/FAIL;
   - aceitação de possível rewrite do Store;
   - observação se “Formatting partition 1” completa e se HALTED desaparece;
   - **sem** restore manual do Store 18432.  
2. Em paralelo (sem RW): alinhar `-r` ao stock e retestar sob RO.  
3. Não declarar KM ready sem HIDL/consulta não destrutiva.

## Estado a manter até auth

Recovery **L9.12** · persist RO default · sem flash extra · sem código alterado neste nível.
