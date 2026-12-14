# Level 9.6 — Validation of TEE / MCP

## Scope of this step

Sem flash da imagem L9.6 → **sem** nova timeline MCP no ramdisk L9.6.

Reference L9.5 (L9.4 installed, persist tmpfs):

| Code | Significado | Observado L9.5 |
|--------|-------------|----------------|
| res 32 | `DOWNGRADE_NOT_AUTHORIZED` | primeira falha @~4.7s |
| res 8 | `INVALID_PARAM` | sim |
| res 4 | `NO_MORE_SESSIONS` | KM + retries |
| daemon not connected | admin.c after death userspace | consequence |

## Hypothesis L9.6 to validate after authorised flash

1. Persist RO montado **antes** do mobicore.  
2. Daemon remains stable (lifecycle init).
3. Reavaliar se res 32 desaparece com Store/auth reais.  
4. Do not declare success just because the daemon is connected.

## RO Limitation

If open session improves but the daemon needs to write Store, register ‘EROFS’/writing failures and **stop** — do not mount RW without new authorization.
