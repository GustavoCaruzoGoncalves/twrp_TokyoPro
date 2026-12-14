# Level 9.15 — Readiness (semantic)

| Propriedade | Significado | NOT MEANS |
|-------------|-------------|---------------|
| `tokyopro.persist.available` | Physical Mount + Files + Bunds OK | Valid TEE |
| `tokyopro.persist.rw` | Proven effective RW assembly | Secure World OK |
| `tokyopro.persist.store_present` | Store + authtok existem | Integrity Store |
| `tokyopro.persist.store_diagnostic` | Magic SFS4 reconhecido | Estrutura SFS validada |
| `tokyopro.persist.store_struct` | Code (`diag sfs4 magic`, `not rw`, ...) | |
| `tokyopro.persist.ready` | Gate persist passou (bootstrap permitido) | Auto-start (removido) |
| `tokyopro.tee.bootstrap_authorized` | Controlador autorizou start | SWD/KM |
| `tokyopro.tee.bootstrap` | Services start has been issued | SWD/KM |
| `tokyopro.tee.daemon` | `init.svc.mobicore=running` | Daemon↔SWD OK |
| `tokyopro.tee.swd` | (it stays 0 until evidence) | — |
| `tokyopro.tee.km` | (it stays 0 until evidence) | HAL registado ≠ KM funcional |
| `tokyopro.trustonic.bootstrapped` | Impotence of this sitting | |

## Regras

- processo existente ≠ daemon conectado ao SWD
- daemon ≠ Secure World operacional
- magic SPS4 
- HAL HIDL registado ≠ Keymaster funcional

`persist.ready=1` ** does not fire services via init — only the controller starts Trustonic after RW.
