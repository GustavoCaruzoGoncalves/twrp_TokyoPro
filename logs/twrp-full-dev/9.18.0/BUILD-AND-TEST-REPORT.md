# BUILD-AND-TEST-REPORT — 9.18.0

## Build

| Item | Resultado |
|---|---|
| `mka recoveryimage` | SUCCESS |
| Repack props/fstab/lib MTP | SUCCESS |
| SHA-256 | `fab6f91e9a861eb7294053b4a4085a96af25707a44f5c4e4d261ddfe0340410b` |
| Size | 33554432 |
| Versão ramdisk | `3.7.1_12-TokyoPro-level9.18.0-FULL-DEV` |
| fstab data | `encryptable=footer` |
| Strings crypto + MTP | PASS (`OFFLINE-CHECKS.txt`) |

## Testes offline

| Suite | Resultado |
|---|---|
| crypto_state_machine_sim | 8/8 PASS |
| mtp_reconnect_sim | 10/10 PASS |
| mtp_exclusive_open regression | 10/10 PASS |

## Alterações principais

1. Fstab LIVE-aligned + `Apply_Honest_Crypto_Status`  
2. `Set_Crypto_State` sem forçar encrypted  
3. MTP reconnect settle  
4. Versão 9.18.0-FULL-DEV  

## Não feito

Flash, HW validation, FBE unlock, backup/ZIP HW.
