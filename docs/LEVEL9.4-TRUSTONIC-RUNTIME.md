# Level 9.4 — Trustonic em runtime

## Import — **OK**

| Check | Evidence |
|-------|-----------|
| `ro.hardware` | `mt6762` |
| `init.recovery.mt6762.rc` | `import /init.recovery.trustonic.rc` presente |
| Registered service | `init.svc.tokyopro_trustonic_start=[stopped]` (oneshot correu) |
| Contraste L9.3 | L9.3: `Could not find 'tokyopro_trustonic_start'` |

## Auto-start — Partial**

Start-up evidence**automatic** (no manual control):

- dmesg ~4.1s: `mcDriverDaemon` TGID 404  
- ~8.9s: banner `teeKeyMaster4` + PID keymaster  
- Logs `/tmp/tokyopro-*.log` created on boot

Depois (~23s+): `daemon not connected after 10s/20s/30s` — daemon **morreu**.  
At the time of inspection (~30s+): only live hwservicemanager.

Conclusion: **import and automatic start work**; **persistence** of stack in early boot still fails.

## Post-evidence (diagnosis)

Manual script restart (after auto status record): stack goes up and stays (`ps` OK). TEE session continues 'res 4'.

## Nodes

`/dev/mobicore`, `mobicore-user`, `rpmb0` presentes. `/dev/t-base-tui` ausente (esperado; chmod best-effort no script).
