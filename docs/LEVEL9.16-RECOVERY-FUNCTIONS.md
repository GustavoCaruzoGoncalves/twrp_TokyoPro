# Level 9.16 — General functions of recovery

| Componente | Result | Nota |
|------------|-----------|------|
| Interface / process `recovery` | **PASS** | processo ativo |
| Touchscreen | **PASS** (no) | `fts ts` in `/dev/input`; untimed UI gesture |
| ADB | **PASS** | stable shell |
| MTP | **PASS** | `sys.usb.config=mtp,adb` |
| USB | **PASS** | reconnection after LK cycles |
| MicroSD | **NOT TESTED** | sem `mmcblk1` |
| OTG | **NOT TESTED** | without media |
| GPT / by-name | **PASS** | recovery=p4, persist=p22, userdata=p50 |
| Super / dynamic | **PASS** | `ro.boot.dynamic partitions=true`, `dm-0.3` |
| Fstab | **PASS** | `/etc/recovery.fstab` alinhado stock |
| Logs | **PASS** | dmesg + props coletados |
| Backup/restore | **NOT TESTED** | static evaluation only fstab |

Cold boot without Android: **PASS** via LK `fastboot rebound-recovery` (with settle 3s post-fastboot).
