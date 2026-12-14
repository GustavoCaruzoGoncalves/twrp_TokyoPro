# Level 9.16 — RPMB (somente leitura)

**Log:** `logs/level9.16/rpmb/02-device.txt`

| Item | Resultado |
|------|-----------|
| `/dev/rpmb0` | presente `0666 system` |
| `/dev/block/mmcblk0rpmb` | presente |
| `ro.boot.rpmb_status` | `1` |
| Open inicial | `res 32` transitório (~4,7s) |
| Resultado final | **`mc_ret = 0`** + `rpmb_gp_listenDci` |
| Estável nos 3 ciclos | **PASS** |
| Escrita / provisionamento | **não executados** |

Comunicação RPMB **funcional** ≠ operações autenticadas de leitura/escrita de contadores comprovadas.
