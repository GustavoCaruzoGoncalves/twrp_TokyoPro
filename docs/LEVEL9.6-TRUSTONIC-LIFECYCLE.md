# Level 9.6 — Ciclo de vida Trustonic

## Problema L9.4/L9.5

`tokyopro_trustonic_start.sh` fazia `binary &` (fork). O serviço oneshot ao sair destruía a árvore/cgroup → `mcDriverDaemon` morria → kernel `daemon not connected`.

## Desenho L9.6

```
on fs → tokyopro_persist_mount (oneshot, só monta RO)
     → property tokyopro.persist.ready=1
     → tokyopro_trustonic_start (oneshot, só chama init `start`)
     → serviços long-running supervisionados pelo init
```

Serviços **sem** `oneshot` (init supervisiona):

- `hidl_memory_l91`
- `mobicore` (+ `setenv MC_AUTH_TOKEN_PATH=/mnt/vendor/persist/backup`)
- `trustonic_tee`
- `trustonic_teeregistry`
- `trustonic_keymaster`
- `trustonic_gatekeeper`

Bootstrap idempotente: `tokyopro.trustonic.bootstrapped=1`.  
Gate: sem `persist.ready=1` o bootstrap **aborta** (não finge sucesso).

## Ficheiros

- `init.recovery.trustonic.rc`
- `system/bin/tokyopro_trustonic_start.sh`
- Import preservado em `init.recovery.mt6762.rc` / `mt6765.rc`

## Runtime na imagem L9.6

**Não validado** (flash não autorizado nesta etapa).  
Host audit confirma ausência de forks `&` e presença de `start "$name"`.
