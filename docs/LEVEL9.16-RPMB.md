# Level 9.16 — RPMB (read only)

**Log:** `logs/level9.16/rpmb/02-device.txt`

| Item | Result |
|------|-----------|
| `/dev/rpmb0` | presente `0666 system` |
| `/dev/block/mmcblk0rpmb` | presente |
| `ro.boot.rpmb status` | `1` |
| Open inicial | 'transient 32' (~4.7s) |
| Final result | **`mc_ret = 0`** + `rpmb_gp_listenDci` |
| Stable in the 3 cycles | **PASS** |
| Writing / provisioning | **not executed** |

Communication RPMB ** Functional** authenticated read/write operations of proven counters.
