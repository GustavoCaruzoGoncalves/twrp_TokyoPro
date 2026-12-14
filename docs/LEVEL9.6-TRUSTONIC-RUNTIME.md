# Level 9.6 — Trustonic runtime

## Ordem automática (sem restart manual)

1. `tokyopro_persist_mount` → ready=1  
2. `tokyopro_trustonic_start` → `start hidl_memory_l91` + `start mobicore`  
3. `mcDriverDaemon` `admin_open` TGID 568 @ ~9.5s  
4. TEE: `Mounting partition 1...` @ ~9.9s  
5. ~50s sem resposta MCP → **TEE HALTED**  
6. `mobicore` SIGALRM (14) @ ~65s → init **restart loop** (exit 1)

## Serviços

| Serviço | Estado observado |
|---------|------------------|
| hidl_memory_l91 | running (estável) |
| mobicore | running breve → restarting loop |
| trustonic_tee / teeregistry / keymaster / gatekeeper | **ausentes** de `init.svc` (bootstrap provavelmente saiu após race de 1s em `start_svc mobicore`) |
| tokyopro.trustonic.bootstrapped | vazio |

## Lifecycle vs L9.5

- **Melhoria:** daemons já não são filhos de oneshot com `&`; init supervisiona `mobicore`.  
- **Problema novo:** após TEE HALT, init reinicia `mobicore` em loop (status 1). Loop parado com `stop mobicore` **após** captura de logs (não destrutivo).  
- `daemon not connected` reaparece como consequência da morte/fecho do admin após HALT — não como causa primária.

## Hipótese

Persist RO + “Mounting partition 1” no SWd → hang/fault (uuid ligada a driver `0705…`). Diferente de L9.5 (`res 32` com Store tmpfs). **Não** se montou RW para “corrigir”.
