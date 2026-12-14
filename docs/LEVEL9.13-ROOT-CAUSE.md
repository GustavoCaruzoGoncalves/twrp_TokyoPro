# Level 9.13 — Root cause (comparação L9.6 / hipóteses)

## vs L9.6

| Pergunta | Resposta |
|----------|----------|
| 1. Bloqueio ready=0 por 18432 eliminado? | **Sim** — ready=1 com Store 4096 |
| 2. SFS4 reconhecido? | **Sim** — `diag_sfs4_magic` |
| 3. Bootstrap começou? | **Sim** |
| 4. Trustonic avançou além do gate? | **Sim** — chegou a Mounting/Format |
| 5. Secure World respondeu? | **Sim** (tee_log) |
| 6. TEE HALTED? | **Sim** (~60s) |
| 7. 1º ponto de divergência vs stock? | Mount SFS partition 1 **falha** → SWd declara **corrupted** → tenta **format** → falha (RO) → hang/HALTED |
| 8. Hipóteses L9.11/9.12? | **Confirmadas em parte:** gate era bloqueio artificial; RO impede update/format do Store; SFS4 diag ≠ storage válido |

## Cadeia causal (evidência L9.13)

1. Gate L9.12 permite bootstrap (novo).  
2. SWd tenta montar partition 1 (`Store_1.tf` via `--P1`).  
3. Mount falha → “Partition 1 is corrupted”.  
4. SWd tenta **format** (escrita no host FS / estado seguro).  
5. Format **falha** sob persist **RO**.  
6. Sessões MCP falham (32/8); rpmb timeouts; **TEE HALTED**.

## Interpretação do “corrupted”

- **Não prova** que os 4096 B sejam lixo aleatório (magic SFS4 + stock KM4 OK no Android).  
- **Prova** que o SWd **nesta recovery RO** não monta o contentor e escolhe caminho de format.  
- Possíveis causas (não exclusivas): RO impede repair/write; mismatch `-r`/drivers; estado SFS vs expectativa SWd; RPMB.

## O que NÃO foi sucesso Trustonic

Daemon running ≠ SWd ready ≠ KM ready. Props `tee.swd`/`km` corretamente **0**.
