# Level 9.6 — Ciclo de vida Trustonic

## Problema L9.4/L9.5

`tokyopro trustonic start.sh` did `binary &` (fork). The oneshot service on exit destroyed the tree/cgroup → `mcDriverDaemon` died → kernel `daemon not connected`.

## Desenho L9.6

```
on fs → tokyopro persist mount (oneshot, only mounts RO)
     → property tokyopro.persist.ready=1
     → tokyopro trustonic start (oneshot, only flame init `start`)
     → Long-running services supervised by init
```

Services without**`oneshot` (init supervises):

- `hidl_memory_l91`
- `mobicore` (+ `setenv MC_AUTH_TOKEN_PATH=/mnt/vendor/persist/backup`)
- `trustonic_tee`
- `trustonic_teeregistry`
- `trustonic_keymaster`
- `trustonic_gatekeeper`

Bootstrap idempotente: `tokyopro.trustonic.bootstrapped=1`.  
Gate: without `persist.ready=1` the bootstrap** abort** (doesn't fake success).

## Files

- `init.recovery.trustonic.rc`
- `system/bin/tokyopro_trustonic_start.sh`
- Import preserved in `init.recovery. mt6762.rc` /`mt6765.rc`

## Runtime na imagem L9.6

** Not validated** (flash not authorised at this stage).
Host audit confirms absence of `&` forks and presence of `start "$name'`.
