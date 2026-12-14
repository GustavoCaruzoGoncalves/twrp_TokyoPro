# Level 9.15 — Readiness (semântica)

| Propriedade | Significado | NÃO significa |
|-------------|-------------|---------------|
| `tokyopro.persist.available` | Mount físico + ficheiros + bounds OK | TEE válido |
| `tokyopro.persist.rw` | Montagem efetiva RW comprovada | Secure World OK |
| `tokyopro.persist.store_present` | Store + authtok existem | Store íntegro |
| `tokyopro.persist.store_diagnostic` | Magic SFS4 reconhecido | Estrutura SFS validada |
| `tokyopro.persist.store_struct` | Código (`diag_sfs4_magic`, `not_rw`, …) | |
| `tokyopro.persist.ready` | Gate persist passou (bootstrap permitido) | Auto-start (removido) |
| `tokyopro.tee.bootstrap_authorized` | Controlador autorizou start | SWD/KM |
| `tokyopro.tee.bootstrap` | Start dos serviços foi emitido | SWD/KM |
| `tokyopro.tee.daemon` | `init.svc.mobicore=running` | Daemon↔SWD OK |
| `tokyopro.tee.swd` | (fica 0 até evidência) | — |
| `tokyopro.tee.km` | (fica 0 até evidência) | HAL registado ≠ KM funcional |
| `tokyopro.trustonic.bootstrapped` | Idempotência desta sessão | |

## Regras

- processo existente ≠ daemon conectado ao SWD
- daemon ≠ Secure World operacional
- magic SFS4 ≠ armazenamento seguro válido
- HAL HIDL registado ≠ Keymaster funcional

`persist.ready=1` **não** dispara serviços via init — apenas o controlador inicia Trustonic após RW.
