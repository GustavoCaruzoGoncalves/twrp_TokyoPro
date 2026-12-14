# Level 9.7 — Init readiness / corrida

## Evidência da corrida (~1s)

`tokyopro_trustonic_start.sh`:

```sh
start "$name"
sleep 1
# exige init.svc.$name=running senão FAIL
start_svc mobicore || exit 1
```

Efeitos observados L9.6:

- `start mobicore` chega a ser emitido (`ro.boottime.mobicore`).
- `trustonic_tee` / `teeregistry` / `keymaster` **ausentes** de `init.svc`.
- `tokyopro.trustonic.bootstrapped` vazio.

Interpretação: o script pode sair com falha **depois** de pedir o start, se em 1s o serviço ainda não está `running` — tee/KM nunca são pedidos. Isso é **independente** do TEE HALTED (o daemon já sobe e falha sozinho).

## Ready conditions reais (proposta futura)

Não usar sleep fixo como solução principal. Preferir:

1. `tokyopro.persist.ready=1` (já existe).  
2. Propriedade ou wait por `admin_open` / `init.svc.mobicore=running` com timeout limitado e log.  
3. Só então `start` tee → registry → KM.  
4. KM só após daemon estável **e** SWd sem hung (condição difícil sem telemetria) — no mínimo após `running` estável N segundos **sem** restart.

Manter supervisão do init; sem `nohup`/órfãos.
