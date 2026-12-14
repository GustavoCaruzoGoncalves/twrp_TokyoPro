# Level 9.6 — Validação TEE / MCP

## Escopo desta etapa

Sem flash da imagem L9.6 → **sem** nova timeline MCP no ramdisk L9.6.

Referência L9.5 (L9.4 instalado, persist tmpfs):

| Código | Significado | Observado L9.5 |
|--------|-------------|----------------|
| res 32 | `DOWNGRADE_NOT_AUTHORIZED` | primeira falha @~4.7s |
| res 8 | `INVALID_PARAM` | sim |
| res 4 | `NO_MORE_SESSIONS` | KM + retries |
| daemon not connected | admin.c após morte userspace | consequência |

## Hipótese L9.6 a validar **após** flash autorizado

1. Persist RO montado **antes** do mobicore.  
2. Daemon permanece com `admin_open` estável (lifecycle init).  
3. Reavaliar se res 32 desaparece com Store/auth reais.  
4. Não declarar sucesso só porque o daemon está conectado.

## Limitação RO

Se open session melhorar mas o daemon precisar escrever Store, registar `EROFS`/falhas de escrita e **parar** — não montar RW sem nova autorização.
