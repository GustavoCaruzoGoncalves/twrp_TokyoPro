# MTP-RECONNECT-ANALYSIS — 9.18.0

## Preservado (9.17.13)

- `MtpDevHandle::start` **reutiliza** fd se ≥0 (sem 2.º `open` → sem EBUSY).  
- `run()` faz `close()` ao sair → liberta `open_excl`.  
- Path real: `/dev/mtp_usb` (sem FFS mtp).

## Problema observado em 9.17.13 HW

Após fim de sessão (ex. unmount gvfs), `run()` retornava e `wait_mtp_transport_ready` via **0 ms** (UDC+mtp_usb ainda “ready”) → milhares de reopen.

## Correção 9.18.0

`wait_mtp_reconnect_settle()`:

1. Cooldown 800 ms  
2. Espera até 3 s por aresta **not-ready**  
3. Depois espera ready (timeout 5 s)  
4. Só então novo `run()` / open  

Sem sleep arbitrário como única sincronização; estado explícito ready/not-ready + cooldown mínimo.

## Riscos residuais

- Cabo sempre ligado sem unbind UDC: cooldown ainda evita spin a 0 ms; reopen periódico possível até IO estabilizar — melhor que 1238 loops/s.  
- Validação HW: **NOT VALIDATED** nesta fase (HOST only).
