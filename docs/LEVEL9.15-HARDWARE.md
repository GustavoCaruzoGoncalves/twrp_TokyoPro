# Level 9.15 — Hardware (flash + smoke)

**Flash:** recovery-only · `fastboot reboot-recovery` · serial `EYDYTOAQAYLROBWO`  
**Imagem:** `01c461948206d4a136b7f6a272a06dfd43fa876969f8be30c5d84e853469d15d`  
**Logs:** `logs/level9.15/hardware/`

## Main result

| Item | Result |
|------|-----------|
| Boot L9.15 | **OK** `9.15-exp` |
| Persist RW Physics before the Trustonic | **OK** `mmcblk0p22` rw ext4 |
| Gate SFS4 diag | **OK** `diag_sfs4_magic` · 4096 · auth 152 |
| Corrida RO L9.14 | ** Eliminated** (daemon ~12,5s with RW already mounted) |
| Mount/format SWd partition 1 | **AINDA FALHA** (`Partition 1 not found` → format fail) |
| `tee.swd` / `tee.km` | **0** (negative evidence) |

## Timeline (dmesg)

- Persist RW comprovada pelo gate (props `rw=1`, `bootstrap_authorized=1`)
- `~12.53s` — `start mobicore` / `admin_open`
- `~12.80s` — `Mounting partition 1` → **failed to mount**
- `~14.99s` / `~21.47s` — `Partition 1 not found` → **failed to format**
- KM TA aparece no log apesar das falhas STH2

## Problemas colaterais observados

1. **Binary tee@1.1 absent** — RC ask `vendor.trustonic.tee@1.1-service`; no ramdisk only exists `@1.0-service` → `trustonic tee` does not rise.
2. * *Controler stayed `ctl.busy=1`** / `tee.bootstrap=0` despite mobibore+teereregistry+KM running — probable hang on wait/`sleep 0.1` or on tee start@1.1 missing.
3. **Store hash** in the device: `acd33fcc...` (post-stock L9.14), not the host `2ea75d5a...` backup.

## Conclusion

The goal L9.15 (first Trustonic attempt** only after** persist RW) was achieved.
Partition 1 mount/format SWd failure ** No** is further explained by the RO race – there is residual cause (Store/RPMB/STH2/binary path).
