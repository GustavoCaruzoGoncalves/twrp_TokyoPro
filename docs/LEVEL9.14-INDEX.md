# Level 9.14 — Índice (persist RW) — PARCIAL

**Veredito:** hipótese de **restore da recovery pelo stock confirmada**; caminho LK `fastboot reboot-recovery` validado; teste RW **ainda não prova** format SWd porque o Trustonic auto-inicia em RO **antes** do ADB (~4.7s vs ~11s).

**Recovery no device:** L9.12 (via `reboot-recovery`, sem passar pelo Android).  
**Logs:** `logs/level9.14-rw-initialization/`

## Docs

| Doc | Conteúdo |
|-----|----------|
| [PERSIST-RW-TEST](LEVEL9.14-PERSIST-RW-TEST.md) | Backup, RW, race, restore stock |
| [TRUSTONIC-RESULTS](LEVEL9.14-TRUSTONIC-RESULTS.md) | Timeline SWd / HALTED |
| [STORE-CHANGES](LEVEL9.14-STORE-CHANGES.md) | Hashes |
| [NEXT-STEPS](LEVEL9.14-NEXT-STEPS.md) | L9.15 necessário |

## Achados-chave

1. **Stock restaura recovery** ao bootar Android (`init.svc.flash_recovery` + padrão empírico).  
2. **Não** usar `fastboot reboot` → Android após flash TWRP.  
3. Usar **LK** + `fastboot flash recovery` + **`fastboot reboot-recovery`** (com hífen).  
4. Auto-start L9.12 monta persist **RO** e tenta format **antes** do race-stop ADB → format falha → HALTED.  
5. Remount RW **depois** não recupera processos em D / TEE já preso.
