# Level 9.11 — Índice (forense Store_1.tf)

**Escopo:** só leitura. Sem flash, sem persist RW, sem RPMB write, sem restore do Store antigo.  
**Device:** EYDYTOAQAYLROBWO · TECTOY_5029Y · recovery L9.6  
**Logs:** `logs/level9.11-store-forensics/`  
**Scripts:** `tests/level9.11/` (host-only / RO)

## Documentos

| Doc | Conteúdo |
|-----|----------|
| [STORE1-FORENSICS](LEVEL9.11-STORE1-FORENSICS.md) | Timeline, hashes, estrutura SFS4 |
| [MCREGISTRY](LEVEL9.11-MCREGISTRY.md) | Daemon/strings/caminhos (estático) |
| [STOCK-VS-TWRP](LEVEL9.11-STOCK-VS-TWRP.md) | Ambientes + gate L9.6 |
| [INTEGRITY](LEVEL9.11-INTEGRITY.md) | Cópias históricas / preservação |
| [ROOT-CAUSE](LEVEL9.11-ROOT-CAUSE.md) | Divergência + impacto TEE |
| [NEXT-STEPS](LEVEL9.11-NEXT-STEPS.md) | Dados em falta / pré-RW |

## Respostas objetivas (§12)

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Hash Store pós-stock? | **`2ea75d5a944b495a7c990070f3eff386827a60ca707584f5a619e03ca607e24d`** (via TWRP RO L9.10/9.11; **não** existe hash ADB no Android stock live) |
| 2 | 4096 B = estado pós-stock? | **Sim, no disco persist** após boots stock — comprovado por leitura RO da mesma `mmcblk0p22` |
| 3 | authtok idêntico? | Tamanho **152** estável; SHA completo só medido pós-stock (`1b708f7b…2630`); mtime inalterado desde 2019 → **provável idêntico**, SHA pré-stock **não arquivado** |
| 4 | Stock atualiza registry? | **Sim (inferido forte):** daemon tem `mcRegistry store`/`fwrite`/`ftruncate`; stock Trustonic+KM4 operacionais com persist RW; Store mudou entre L9.6 e L9.10 |
| 5 | Truncamento vs recriação? | **Não comprovado.** Favorável a **rewrite/SFS novo**: magic `SFS4` intacto, tamanho exatamente 4096, baixa densidade ≠ lixo. Truncamento bruto **não excluído** (sem binário 18432) |
| 6 | Estrutura? | Store: **SFS4** + payload esparso; auth: contentor 152 B (`mcSoAuthTokenCont_t`) |
| 7 | Formato vs versão Trustonic? | Daemon stock ≡ TWRP (`cbe99b0e…`); formato SFS4 no host file — versão SWd **não** medida nesta etapa |
| 8 | `-r` influencia mount SFS? | `-r` carrega **secure drivers**; mount partition 1 é `--P1`/SFS. Influência **indireta** possível; **não** prova causal isolada |
| 9 | Persist RW necessária? | Stock usa RW; TWRP RO + evidência L9.6/9.7 de hang no mount SWd → **hipótese forte**, não prova absoluta |
| 10 | 1º ponto divergência stock/TWRP? | Persist **RW vs RO** + bootstrap/`-r`/auth paths (L9.8); **agora** também gate L9.6 rejeita Store≠18432 |
| 11 | Corrigível sem write persist? | Alinhar `-r`/init; **atualizar gate** L9.6 para aceitar tamanho/hash atuais (só leitura); **não** restaurar 18432 |
| 12 | Falta para autorizar RW? | Critérios de sucesso/rollback; aceitar escrita natural do Store; plano de observação MCP; auth explícita |

## Restrições finais

Recovery **L9.6** · persist **RO** nas coletas · sem rollback · sem RPMB/userdata/metadata write · sem restore Store.
