# Level 9.5 — RPMB (trilha separada)

## Policy

No RPMB writing, no provisioning, no format at this stage. Just reading logs and us.

## Node and driver

- `/dev/rpmb0` presente (`0666`, major 227).
- Kernel: `mmcblk0rpmb` 16 MiB; thread `rpmb_open` / `mmcqd/0rpmb`.

## Error sequence (boot L9.4)

| t | MCP / NWd | Interpretation |
|--:|-----------|---------------|
| 4.707 | res **32** / `result(9)` | DOWNGRADE_NOT_AUTHORIZED / INVALID_OPERATION |
| 6.894+ | res **4** / `result(6)` | NO_MORE_SESSIONS / UNKNOWN |
| 23+ | daemon not connected | daemon userspace morto |
| 55.856 (after rest) | `rpmb_gp_open_session mc_ret=0` | ** GP RPMB session can succeed** with stable daemon |

## Independence vs Keymaster

- RPMB and Keymaster share the same daemon/driver, but **failures are not the same session**.
- After restoration: RPMB reached `mc ret=0` while Keymaster ** continued** res 4.
- Therefore **no** the FBE/Keymaster failure should be automatically assigned to the RPMB.

## Relationship with persist/auth

The first RPMB failure (res 32) occurs in the same environment without real persist / without authtokcont. It is plausible that the open session GP path of the RPMB also depends on the container state in the SWd aligned to the Store/auth of the device — evidence favorable to the hypothesis persist, **without** proving that RPMB is the cause of KM.

## What not to do

- Do not interpret `result(6)` as "corrupted RMB" without more data.
- Do not write keys or “repair” RPMB to “test”.
- Do not clean userdata to bypass FBE.
