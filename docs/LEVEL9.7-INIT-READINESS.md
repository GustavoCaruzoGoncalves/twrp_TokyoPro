# Level 9.7 — Init readiness / corrida

## Evidence of race (~1s)

`tokyopro_trustonic_start.sh`:

```sh
start "$name"
sleep 1
# requires init.svc.name=running or FAIL
start_svc mobicore || exit 1
```

Efeitos observados L9.6:

- `start mobicore` chega a ser emitido (`ro.boottime.mobicore`).
- `trustonic_tee` / `teeregistry` / `keymaster` **ausentes** de `init.svc`.
- `tokyopro.trustonic.bootstrapped` vazio.

Interpretation: script may fail ** After** asking for the start, if in 1s the service is not yet running – tee/KM are never asked. This is ** independent** of TEE HALTED (the daemon already rises and fails alone).

## Ready conditions reais (proposta futura)

Do not use fixed sleep as the main solution. Prefer:

1. `tokyopro.persist.ready=1` (already exists).
2. Propriedade ou wait por `admin_open` / `init.svc.mobicore=running` com timeout limitado e log.  
3. Only then `start` tee → register → KM.
4. KM only after stable daemon **SWd without hung (hard condition without telemetry) — at least after stable running N seconds**without**restart.

Maintain supervision of init; without `nohup`/orphans.
