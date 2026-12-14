# Level 9.14 — Resultados Trustonic

## Timeline (boot TWRP fresco via `reboot-recovery`)

| t (s) | Evento |
|------:|--------|
| 4.74 | `admin_open` |
| 5.71 | `Mounting partition 1` → **failed to mount** |
| 5.71 | MCP res 32; rpmb open fail |
| 5.72 | `Partition 1 is corrupted` → **Formatting** → **failed to format** |
| 6.72 | `admin_release` |
| 9.74 | novo `admin_open` / Mounting hang |
| 19–50 | MCP wait 10s…50s |
| 60.0 | **TEE HALTED** |

Persist já estava **RW** quando observámos o HALTED, mas o **format falhou aos 5.7s sob RO**. Remount RW posterior não desfez o HALT.

## Critérios de sucesso

| Critério | Resultado |
|----------|-----------|
| Persist RW confirmada | **Sim** (após race) |
| Partition 1 init OK | **Não** (format falhou em RO) |
| Sem TEE HALTED | **Não** |
| Daemon estável | **Não** (D `mcp_open_session`) |
| SWd operacional | **Não** |
| Kinibi KM4 | **Não** |
| RPMB manual | nenhuma |

## Conclusão

RW sozinha **depois** do auto-start não basta. É preciso Trustonic iniciar **já com persist RW** (ou sem auto-start até autorização) — candidato L9.15.
