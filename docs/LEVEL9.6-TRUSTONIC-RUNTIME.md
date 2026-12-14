# Level 9.6 — Trustonic runtime

## Automatic order (no manual restore)

1. `tokyopro_persist_mount` → ready=1  
2. `tokyopro_trustonic_start` → `start hidl_memory_l91` + `start mobicore`  
3. `mcDriverDaemon` `admin_open` TGID 568 @ ~9.5s  
4. TEE: `Mounting partition 1...` @ ~9.9s  
5. ~50s sem resposta MCP → **TEE HALTED**  
6. `mobicore` SIGALRM (14) @ ~65s → init **restart loop** (exit 1)

## Services

| Service | Estado observado |
|---------|------------------|
| hidl_memory_l91 | running (stable) |
| mobicore | running breve → restarting loop |
| trustonic_tee / teeregistry / keymaster / gatekeeper | ** Absent** from `init.svc` (bootstrap probably left after race of 1s in `start svc mobicore`) |
| tokyopro.trustonic.bootstrapped | vazio |

## Lifecycle vs L9.5

- **Improvement:**daemons are no longer children of oneshot with `&`; init supervises `mobicore`.
- * New problem: ** After TEE HALT, init restarts `mobicore' in loop (status 1). Loop stopped with `stop mobicore` ** capture of logs (not destructive).
- ‘daemon not connected’ reappears as a consequence of the death/close of the admin after HALT — not as a primary cause.

## Hypothesis

Persist RO + “Mounting partition 1” in SWd → hang/fault (uuid connected to driver `0705...`). Unlike L9.5 (`res 32` with Store tmpfs). **No**RW set up to “correct”.
