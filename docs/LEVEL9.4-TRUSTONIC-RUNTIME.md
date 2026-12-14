# Level 9.4 — Trustonic em runtime

## Import (objetivo principal) — **OK**

| Check | Evidência |
|-------|-----------|
| `ro.hardware` | `mt6762` |
| `init.recovery.mt6762.rc` | `import /init.recovery.trustonic.rc` presente |
| Serviço registado | `init.svc.tokyopro_trustonic_start=[stopped]` (oneshot correu) |
| Contraste L9.3 | L9.3: `Could not find 'tokyopro_trustonic_start'` |

## Auto-start — **parcial**

Evidência de arranque **automático** (sem comando manual):

- dmesg ~4.1s: `mcDriverDaemon` TGID 404  
- ~8.9s: banner `teeKeyMaster4` + PID keymaster  
- Logs `/tmp/tokyopro-*.log` criados no boot  

Depois (~23s+): `daemon not connected after 10s/20s/30s` — daemon **morreu**.  
No momento da inspeção (~30s+): só `hwservicemanager` vivo.

Conclusão: o **import e o start automático funcionam**; a **persistência** da stack no boot early ainda falha (processos não ficam de pé).

## Pós-evidência (diagnóstico)

Reinício manual do script (após registo do estado auto): stack sobe e permanece (`ps` OK). Sessão TEE continua `res 4`.

## Nodes

`/dev/mobicore`, `mobicore-user`, `rpmb0` presentes. `/dev/t-base-tui` ausente (esperado; chmod best-effort no script).
