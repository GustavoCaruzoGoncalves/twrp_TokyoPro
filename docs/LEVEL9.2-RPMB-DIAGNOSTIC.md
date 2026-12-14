# Level 9.2 — RPMB diagnosis (read only)

** Policy:** Zero writing/provisioning/change of keys in the RPMB.
** Post-flash L9.2:** `logs/level9.2-flash-2026121/09-manual-trustonic.txt`, `12-fbe-rpmb.txt`.

## We (recovery L9.2)

| Node | Presente |
|------|----------|
| `/dev/block/mmcblk0rpmb` | sim (179:96) |
| `/dev/rpmb0` | sim |
| `/dev/mobicore` / `mobicore-user` | sim |
| by-name `mmcblk0rpmb`, `tee1`, `tee2` | sim |

Threads: `[rpmb_open]` (estado D, retries), `[mmcqd/0rpmb]`.

## Sintoma (inalterado vs L9/L9.1)

```
[rpmb_open] Trustonic TEE: ERROR -16 mcp_cmd: open session: res 4
[rpmb_open] rpmb_gp_open_session, mc_open_session failed, result(6), times(N)
```

Sequence observed after daemon manual start:

1. `res 32` (primeiro open, rpmb_open)  
2. `res 8` (`mcDriverDaemon`)  
3. `res 4` / `result(6)` repetido  
4. Banner `teeKeyMaster4` + TA version 0400
5. KM userspace: mesmo `open session: res 4`

## Stock vs recovery (atualizado)

| Aspecto | Stock v4FBP-0 | Recovery L9.2 (after script) |
|---------|---------------|------------------------------|
| `mcDriverDaemon` | running | running |
| KM Trustonic | HAL OK | processo up; session **falha** |
| RPMB open | functional (historical) | `res 4` / `result(6)` |
| RPMB writing in tests | no | ** No |

## Conclusions

- VINTF L9.2 ** did not change the RPMB block.
- Connected Daemon is not enough: open session GP/RPMB continues to fail.
- Open hypothesis (RO only): timing `rpmb open` vs daemon no boot recovery; auth token / persistent paths; GUD/kernel recovery vs boot stock; SELinux/perms in `/dev/rpmb0` (permissive but relevant for stock parity).

## Next steps RO (9.3+)

- Capture dmesg stock on the same apparatus in parallel (already partially pre-flashed)
- Comparar ordem de start `rpmb_gp_Dci` vs recovery  
- * *No** provide or record RPMB
