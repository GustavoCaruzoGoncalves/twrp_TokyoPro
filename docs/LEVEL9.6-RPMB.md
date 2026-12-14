# Level 9.6 — RPMB (trilha separada)

## Política

Sem escrita, provisionamento ou alteração de chaves nesta etapa (nem na validação RO de persist).

## L9.5 (contexto)

- Falhas MCP partilhadas com o ecossistema TEE.
- Com daemon estável, RPMB chegou a `mc_ret=0` enquanto KM ficou em res 4.
- Não usar sucesso RPMB como prova de Keymaster.

## L9.6

Nenhuma alteração de código específica de RPMB.  
Reavaliação de sessões GP fica para runtime pós-flash autorizado, ainda em modo observação.
