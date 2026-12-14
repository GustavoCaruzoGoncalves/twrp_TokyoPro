# Plano e registro de testes de hardware — TWRP TokyoPro

**Atualizado:** 2026-12-11  
**EYDYTOAQAYLROBWO · TECOY 5029Y · TokyoPro
**Installed Recovery:** Level 6 (not replace without authorization)  
**Policy: ** Non-destructive testing by default; no wipe/format/flash without explicit order  

## Ambientes de teste

| Ambiente | Uso |
|----------|-----|
| A — TWRP L6 atual | Smoke e storage RO, USB, diag |
| B — Android stock `v4FBP-0` | Crypto/TEE/drivers reference |
| C — Nova recovery (L8/L9) | Only after permission of flash + rollback plan |

## Procedures without changing partitions (Environment A)

### A1. Boot and UI
1. Vol+ + Power → TWRP.
2. Confirm `getprop ro.twrp.version', serial, model.
3. Navegar menus; ajustar brilho.
4. Registrar: OK / falha + `logs/twrp-hw-YYYYMMDD/`.

**Current status:** Confirmed in L5/L6 (historical).

### A2. Block and logic (RO)
```bash
adb shell ls -l /dev/block/by-name /dev/block/mapper
adb shell mount -t ext4 -o ro /dev/block/mapper/system /tmp/sys
# repetir vendor/product/odm; umount
```
**Current status:** Confirmed post-restore stock.

### A3. Metadata / cache / data (sem format)
```bash
adb shell mount -t ext4 -o ro /dev/block/by-name/md_udc /tmp/meta
adb shell mount -t f2fs -o ro /dev/block/by-name/userdata /tmp/data   # pode falhar se FBE
```
**Current status: ** md udc OK; userdata FBE → expect fail until decrypt.

### A4. USB ADB
```bash
adb devices -l
adb shell echo ok
adb push /tmp/tiny /tmp/tiny && adb pull /tmp/tiny
```
**Current status:** Confirmed.

### A5. MicroSD (require card)
Paths: `/devices/platform/externdevice/mmc_host/mmc1`

1. Insert card (FAT/exFAT/ext4 known).
2. `ls /dev/block/mmcblk1*`; `cat /proc/partitions`.
3. Mount RO → list → umound → remove → confirm absence.
4. **No** Format user card in initial tests.

**Current status:** Not tested (no media). Host sysfs confirmed.

### A6. OTG (requer pendrive)
Paths: `/devices/platform/mt_usb/musb-hdrc/usb1`

1. Conectar OTG + pendrive.
2. `ls /dev/block/sd*`; dmesg tail.
3. Mount RO → read file → umound.

**Current status:** Not tested (no media). Host sysfs confirmed.

### A7. MTP
1. In TWRP, switch USB mode to MTP (IU) if available.
2. Observar se host enumera storage (limitado sem `/data`).

**Current status:** Partial (present gadget; limited real transfer).

## Environment B — Android stock (reference)

Already sampled 2026-12-11:
- `mobicore`, `tee-1-0`, `teeregistry-1-0`, `gatekeeperd` **running**
- `ro.crypto.type=file`, `filenames_mode=aes-256-cts`
- fstab vendor: `fileencryption=aes-256-xts` em userdata
- Display 720×1520; touch `fts ts`/`mtk-tpd`; cameras/sensors OK

Usar B para diff de libs/init/props vs ramdisk TWRP (ver `TRUSTONIC-RECOVERY-INTEGRATION.md`).

## Environment C — Flash of new recovery (with permission only)

### Prerequisites
- [ ] Picture in 'builds/experimental/' with a unique name
- [ ] SHA-256 verificado
- [ ] Rollback: L6 img + `fastboot flash recovery <L6>` ** or** dump stock recovery
- [ ] 'recovery2' * No, it'll be touched *
- [ ] Success criteria written below
- Explicit user authorisation

### Success criteria (smoke)
1. Boot Vol+ → TWRP IU < 30 s
2. Touch + brilho OK
3. ADB `device` recovery + serial correto
4. `ro.twrp.version` = tag esperada
5. Mount RO system/vendor OK
6. No userdata/nvram change

### Trustonic Criteria (next phase)
7. `/dev/mobicore*` presentes
8. ‘ctl.start mobicore’ not crasha recovery
9. keymaster_ver ≠ vazio (meta)
10. Tentativa decrypt **sem** pedir format

### Rollback
```bash
# Em LK fastboot (is-userspace: no), serial confirmed:
fastboot -s EYDYTOAQAYLROBWO flash recovery builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img
```

### Riscos
- Medium: libs Trustonic break UI/init
- Bass brick:only `recovery`;`recovery2`stock intact

## Session log

| Data | Ambiente | Teste | Result | Log |
|------|----------|-------|-----------|-----|
| 2026-12-11 | A L5/L6 | Boot/IU/touch/ADB | Confirmed | `logs/twrp-runtime-*`, `level6-runtime-*` |
| 2026-12-11 | A L6 | SD/OTG paths | Host OK; pending media | `docs/microsd-otg-validation.md` |
| 2026-12-11 | B stock | TEE/FBE props | Confirmed | `logs/stock-restore-*/34-android-validation.txt` |
| 2026-12-11 | C L9-prep | Flash recovery + smoke | Confirmed (parity L6) | `logs/level9-flash-20261211/` |
| 2026-12-11 | C L9-prep | Trustonic/FBE | Partial / decrypt fail | `docs/LEVEL9-HARDWARE-VALIDATION.md` |
| — | A/C | SD R/W | Not tested | — |
| — | A/C | OTG R/W | Not tested | — |

## Quick checklist pre-flash (copy)

```
[ ] Hash imagem
[ ] Serial EYDYTOAQAYLROBWO
[ ] LK fastboot mode (not fastbootd)
[ ] Bateria > 40%
[ ] L6 rollback by hand
[ ] recovery2 not selected
[ ] Authorization of user pasted on log
```
