# Level 9.7 — Comunicação MobiCore

## Cadeia

`mcDriverDaemon` ↔ `/dev/mobicore*` ↔ GUD kernel ↔ MCP/NQ ↔ SWd (t-base 410a)

## L9.6 observado

| t | Evento |
|--:|--------|
| 9.52s | `admin_open` OK (canal admin vivo) |
| 9.93s | SWd: Mounting partition 1 |
| 20–50s | `wait_mcp_notification: no answer` (kernel, 10s steps) |
| 60s | timeout → `nq_signal_tee_hung` → **TEE HALTED** dump |
| 60s+ | `mcp_cmd` invalid/sending failed; rpmb result(11)/(15) |
| 65s | `admin_release`; SIGALRM no daemon |

## Interpretação

- Dispositivos e `admin_open` **não** bastam.  
- A falha é **perda de resposta MCP do SWd** a meio da montagem segura.  
- ABI userspace = stock (L9.5 MATCH) — não aponta para ioctl errado como causa primária.
