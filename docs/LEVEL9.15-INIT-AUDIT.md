# Level 9.15 — Trustonic startup audit

## Caminhos vivos (antes → depois)

### L9.12 / L9.14 (corrida)

1. `init.recovery.mt6762.rc` importa `init.recovery.trustonic.rc`
2. ‘on fs’ → ‘start tokyopro persist mount’ (mount **RO**)
3. `on property:tokyopro.persist.ready=1` → `start trustonic_start`
4. `trustonic_start` inicia `mobicore` / tee / KM / GK
5. Secure World tenta formatar Store com persist ainda RO → falha → HALTED

### L9.15 (deferred)

1. Mesmo import via `mt6762` / `mt6765`
2. ‘on fs’ + ‘on post-fs’ → **only**‘start tokyopro tee controller’
3. **Sem** trigger `property:persist.ready=1`
4. Controller: RW mount → checks → `bootstrap authorized=1` → 'start' services disabled
5. `trustonic start` remains disabled; if manually called, **refuse** without authorization

## Trustonic services (all 'disabled')

| Service | Binary | Notas |
|---------|---------|-------|
| `tokyopro_tee_controller` | `tokyopro_tee_controller.sh` | single bootstrap |
| `tokyopro_persist_mount` | `tokyopro_persist_mount.sh` | diag/manual; does not start TEE |
| `trustonic_start` | `tokyopro_trustonic_start.sh` | auth-gated |
| `hidl_memory_l91` | allocator HIDL | ordem stock-like |
| `mobicore` | `mcDriverDaemon -r …` | `-r` **inalterado** |
| `trustonic_tee` | `vendor.trustonic.tee@1.1-service` | |
| `trustonic_teeregistry` | `teeregistry@1.0-service` | |
| `trustonic_keymaster` | `keymaster@4.0-service.trustonic` | |
| `trustonic_gatekeeper` | `gatekeeper@1.0-service.trustonic` | |

## Blocked/not imported paths

| Item | Estado |
|------|--------|
| `vendor/etc/init/*.trustonic*.rc` | `*.stock-disabled` |
| `init.recovery.microtrust.rc` | present in the tree, not imported** |
| `class_start` de TEE | ausente no trustonic.rc |
| `start mobicore` em triggers init | missing (only controller shell start) |
| Props falsas `ready=1` | ♪ Don't shoot Trustonic ♪ |

## Files audited

- `recovery/root/init.recovery.trustonic.rc`
- `recovery/root/init.recovery.mt6762.rc` / `mt6765.rc`
- `recovery/root/system/bin/tokyopro_tee_controller.sh`
- `recovery/root/system/bin/tokyopro_persist_mount.sh`
- `recovery/root/system/bin/tokyopro_trustonic_start.sh`
- `recovery/root/vendor/etc/init/*.stock-disabled`
