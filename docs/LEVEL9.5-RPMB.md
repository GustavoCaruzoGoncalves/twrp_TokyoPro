# Level 9.5 — RPMB (trilha separada)

## Política

Nenhuma escrita RPMB, nenhum provisionamento, nenhum format nesta etapa. Apenas leitura de logs e nós.

## Nó e driver

- `/dev/rpmb0` presente (`0666`, major 227).
- Kernel: `mmcblk0rpmb` 16 MiB; thread `rpmb_open` / `mmcqd/0rpmb`.

## Sequência de erros (boot L9.4)

| t | MCP / NWd | Interpretação |
|--:|-----------|---------------|
| 4.707 | res **32** / `result(9)` | DOWNGRADE_NOT_AUTHORIZED / INVALID_OPERATION |
| 6.894+ | res **4** / `result(6)` | NO_MORE_SESSIONS / UNKNOWN |
| 23+ | daemon not connected | daemon userspace morto |
| 55.856 (após restart) | `rpmb_gp_open_session mc_ret=0` | **Sessão GP RPMB pode ter sucesso** com daemon estável |

## Independência vs Keymaster

- RPMB e Keymaster partilham o mesmo daemon/driver, mas **falhas não são a mesma sessão**.
- Após restart: RPMB chegou a `mc_ret=0` enquanto Keymaster **continuou** res 4.
- Portanto **não** se deve atribuir automaticamente a falha FBE/Keymaster ao RPMB.

## Relação com persist/auth

A primeira falha RPMB (res 32) ocorre no mesmo ambiente sem persist real / sem authtokcont. É plausível que o caminho de open session GP do RPMB também dependa do estado de containers no SWd alinhado ao Store/auth do aparelho — evidência favorável à hipótese persist, **sem** provar que RPMB seja a causa do KM.

## O que não fazer

- Não interpretar `result(6)` como “RPMB corrompido” sem mais dados.
- Não escrever chaves ou “reparar” RPMB para “testar”.
- Não limpar userdata para contornar FBE.
