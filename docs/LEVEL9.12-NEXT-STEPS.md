# Level 9.12 — Next steps (L9.13+)

## Fechado sem flash

- Gate SFS4 diagnosis + bundles
- Props separadas persist vs tee  
- Testes host + audit  
- Imagem experimental (sem flash)

## Candidates L9.13 (explicit auth require)

1. Flash recovery-only L9.12 + validar `ready=1` com Store 4096 real  
2. Observar se `Mounting partition 1` / TEE HALTED **persistem** sob RO (prova RO↔HALTED)  
3. Align `-r` to stock (with evidence)
4. RW test **only with auth + PASS/FAIL criteria (write Store naturally)

## Do Not Do Without Auth

- Flash · persist RW · restore 18432 · RPMB write · claims `tee.swd=1` sem prova  
