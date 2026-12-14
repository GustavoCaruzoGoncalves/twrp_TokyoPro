# Level 9.15 — Auditoria de inicialização Trustonic

## Caminhos vivos (antes → depois)

### L9.12 / L9.14 (corrida)

1. `init.recovery.mt6762.rc` importa `init.recovery.trustonic.rc`
2. `on fs` → `start tokyopro_persist_mount` (montagem **RO**)
3. `on property:tokyopro.persist.ready=1` → `start trustonic_start`
4. `trustonic_start` inicia `mobicore` / tee / KM / GK
5. Secure World tenta formatar Store com persist ainda RO → falha → HALTED

### L9.15 (deferred)

1. Mesmo import via `mt6762` / `mt6765`
2. `on fs` + `on post-fs` → **somente** `start tokyopro_tee_controller`
3. **Sem** trigger `property:persist.ready=1`
4. Controlador: RW mount → verificações → `bootstrap_authorized=1` → `start` dos serviços disabled
5. `trustonic_start` permanece disabled; se chamado manualmente, **recusa** sem autorização

## Serviços Trustonic (todos `disabled`)

| Serviço | Binário | Notas |
|---------|---------|-------|
| `tokyopro_tee_controller` | `tokyopro_tee_controller.sh` | único bootstrap |
| `tokyopro_persist_mount` | `tokyopro_persist_mount.sh` | diag/manual; não inicia TEE |
| `trustonic_start` | `tokyopro_trustonic_start.sh` | auth-gated |
| `hidl_memory_l91` | allocator HIDL | ordem stock-like |
| `mobicore` | `mcDriverDaemon -r …` | `-r` **inalterado** |
| `trustonic_tee` | `vendor.trustonic.tee@1.1-service` | |
| `trustonic_teeregistry` | `teeregistry@1.0-service` | |
| `trustonic_keymaster` | `keymaster@4.0-service.trustonic` | |
| `trustonic_gatekeeper` | `gatekeeper@1.0-service.trustonic` | |

## Caminhos bloqueados / não importados

| Item | Estado |
|------|--------|
| `vendor/etc/init/*.trustonic*.rc` | `*.stock-disabled` |
| `init.recovery.microtrust.rc` | presente no tree, **não importado** |
| `class_start` de TEE | ausente no trustonic.rc |
| `start mobicore` em triggers init | ausente (só via `start` do shell do controlador) |
| Props falsas `ready=1` | **não** disparam Trustonic |

## Ficheiros auditados

- `recovery/root/init.recovery.trustonic.rc`
- `recovery/root/init.recovery.mt6762.rc` / `mt6765.rc`
- `recovery/root/system/bin/tokyopro_tee_controller.sh`
- `recovery/root/system/bin/tokyopro_persist_mount.sh`
- `recovery/root/system/bin/tokyopro_trustonic_start.sh`
- `recovery/root/vendor/etc/init/*.stock-disabled`
