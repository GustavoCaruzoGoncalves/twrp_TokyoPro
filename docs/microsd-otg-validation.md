# MicroSD and USB-OTG validation — TECTY ON

**Date:** 2026-12-11  
**TWRP:** Level 6 exp (`3.7.1_12-TokyoPro-level6-exp`)  
* * State:** confirmed hardware paths; ** Physical media not yet tested** (no card/no flash drive).

## Paths (sysfs) — confirmed on the apparatus

| Function | Path |
|---|---|
| MicroSD host | `/devices/platform/externdevice/mmc_host/mmc1` |
| USB OTG | `/devices/platform/mt_usb/musb-hdrc/usb1` |

`recovery.fstab` Level 6:

```
/external_sd auto /devices/platform/externdevice/mmc_host/mmc1* ...
/usb_otg     auto /devices/platform/mt_usb/musb-hdrc* ...
```

## Results without media (2026-12-11)

| Teste | Result |
|---|---|
| `ls` sysfs mmc1 | Presente (`device`, `power`, `uevent`, …) |
| `ls` sysfs usb1 | Presente (incl. `1-0:1.0`, `authorized`, …) |
| `/dev/block/mmcblk1*` | ** Absent** (expected without card) |
| `/dev/block/sd*` | **Ausente** (esperado sem pendrive) |
| `/proc/partitions` | Only 'mmcblk0' + `dm-*` + ram |

Partial conclusion: **host controllers OK**; storage enumeration depends on physical insertion.

## Procedure when there is MicroSD card

Read only in initial tests (do not format user media).

1. Insert card with TWRP already running (or restart recovery with card).
2. Registrar:
   ```
   ls /sys/devices/platform/externdevice/mmc_host/mmc1
   ls /dev/block/mmcblk1*
   cat /proc/partitions | grep mmcblk1
   ```
3. Identify filesystem: `blkid` / `file -s' if available.
4. Montar RO: `mount -t auto -o ro /dev/block/mmcblk1p1 /tmp/sd`
5. List and read 1 known file.
6. `umount /tmp/sd`
7. Remove card; confirm disappearance of `mmcblk1`.
8. Anexar logs em `logs/microsd-otg-YYYYMMDD/`.

## Procedure when there is flash drive OTG

1. Conectar OTG + pendrive.
2. Registrar:
   ```
   ls /sys/devices/platform/mt_usb/musb-hdrc/usb1
   ls /dev/block/sd*
   cat /proc/partitions | grep sd
   dmesg | tail -50
   ```
3. Mount RO, read file, disassemble.
4. Remove and confirm denumberation.

## Success criteria

- Input/removal detection
- Capacidade e FS identificados
- Leitura RO OK
- Umount limpo
- Without destructive writing

## Pendencies

- [ ] MicroSD physical test
- [ ] OTG physical test
- [ ] (Opcional) MTP com storage externo montado
