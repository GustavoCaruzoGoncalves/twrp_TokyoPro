# Level 9.16 — Funções gerais da recovery

| Componente | Resultado | Nota |
|------------|-----------|------|
| Interface / process `recovery` | **PASS** | processo ativo |
| Touchscreen | **PASS** (nó) | `fts_ts` em `/dev/input`; gesto UI não cronometrado |
| ADB | **PASS** | shell estável |
| MTP | **PASS** | `sys.usb.config=mtp,adb` |
| USB | **PASS** | reconexão após ciclos LK |
| MicroSD | **NOT TESTED** | sem `mmcblk1` |
| OTG | **NOT TESTED** | sem mídia |
| GPT / by-name | **PASS** | recovery=p4, persist=p22, userdata=p50 |
| Super / dynamic | **PASS** | `ro.boot.dynamic_partitions=true`, `dm-0..3` |
| Fstab | **PASS** | `/etc/recovery.fstab` alinhado stock |
| Logs | **PASS** | dmesg + props coletados |
| Backup/restore | **NOT TESTED** | só avaliação estática fstab |

Cold boot sem Android: **PASS** via LK `fastboot reboot-recovery` (com settle 3s pós-fastboot).
