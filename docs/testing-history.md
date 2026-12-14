# Test history

## 2026-12-11 — Auditoria inicial

### Ambiente

- Host Windows 10 LTSC auditado (ver `build-environment.md`).
- ADB/Fastboot 37.0.3 OK.

### Fastbootd device

- Detectado: `EYDYTOAQAYLROBWO` product `TokyoPro`, unlocked, userspace fastboot.
- `getvar all` salvo em `logs/fastboot-getvar-all-20261211-113554.txt`.
- Mapped critical partitions; recovery not exposed in fastbootd.
- fastboot match boot failed.

### Downloaded artifacts (not flashed)

| Artefato | SHA-256 | Action |
|---|---|---|
| `artifacts/ref_IvanIsOK_twrp371_recovery.img` | eced7064c26f76c999ecb68b005e9611e4c891ff301bae5e13738827bb3dce31 | analysis only |
| `artifacts/ref_IvanIsOK_dt/` | clone git android-12.1 | reference |

### Incidente

- `fastboot rebound' accidental → device disappeared from the USB list ADB/fastboot.
- No 'erase`/`format`/`flash`/`lock` was executed.

### Next tests (blocked to reconnect)

1. Appear in fastboot (preferably **bootloader**, not only fastbootd).
2. Test 'fastboot boots/ref IvanIsOK twrp371 recovery.img' (temporary).
3. If temporary boot OK → validate ADB/touch/display (Levels 5–6).
4. Only then plan permanent recovery flash with previous backup.

## 2026-12-11 — Temporary level 5

- Mode: **LK fastboot** (is-userspace: no, product k62v1 64 bsp)
- Imagem: rtifacts/ref_IvanIsOK_twrp371_recovery.img
- SHA-256: ECED7064C26F76C999ECB68B005E9611E4C891FF301BAE5E13738827BB3DCE31
- Command: astboot -s EYDYTOAQAYLROBWO boot <img>
- Host result: Sending 'boot.img' (32768 KB) OKAY + Booting OKAY (~1.8s)
- Post-boot: device disabled from adb/fastboot ~45s; no serial TokyoPro in adb
- Depois: voltou a **fastboot** LK
- Conclusion: bootloader accepts download/boot, but recovery **does not remain** (panic/fallback or incomplete astboot boot in this LK)
- astboot fetch ainda sem suporte no LK
- No permanent flash executed


## 2026-12-11 — Temporary boot post failure analysis

- Confirmed: `Booting OKAY` != TWRP started (without ADB/UI).
- IvanIsOK ramdisk: `k62v1_64_bsp`, TWRP 12.1 (16.1.0), platform mt6765, build eng.ivan.20260127.
- AVB footer present; partition decryptor `recovery`; avbtool 1.2.0 test-keys.
- Stock dump GitHub `boot.img` equal offsets; kernel/DTB/cmdline/os version different.
- Main hypothesis: `fastboot boot` + AVB/roll recovery, or incomplete temporary boot support in LK.
- Sync TWRP 12.1 migrated to `/home/twrp/android` (ext4) after symlink failure in /mnt/d.
- Checklist pre-flash: `docs/pre-flash-checklist.md`. Diagnosis: `docs/boot-failure-diagnosis.md`.


## 2026-12-11 — Own build + temporary boot

- Artefato: `builds/twrp-TokyoPro-20261211-122451-unofficial.img` (32 MiB)
- SHA-256: `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18`
- Header v2 OK; kernel=IvanIsOK prebuilt; ramdisk ~19.5 MiB
- fastboot boot: Sending/booting OKAY (LK); runtime without TWRP (even IvanIsOK standard)

## 2026-12-11 — Only reading of the physical apparatus

- Method: mtkclient in WSL2 + usbipd (BROM `0e8d:0003`) + kamakiri MT6765
- Output: `artifacts/device dump 20261211-124527/` + mirror `D:\TWRP-TokyoPro\backups\TokyoPro 20261211-124527\`
- `recovery` SHA-256: `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` (32 MiB)
- ‘recovery2’ identical to ‘recovery’
- Also: boot, boot2, vbmeta*, dtbo — size = LK partition-size
- Installation authorization: `docs/permanent-install-authorization. md`

## 2026-12-11 — Permanent Flash 'recovery' (authorized)

- Pre-checks: LK (`is-userspace: no`), product `k62v1 64 bsp`, serial `EYDYTOAQAYLROBWO`
- Imagem: `builds/twrp-TokyoPro-20261211-122451-unofficial.img` SHA `358e80f1…d2f18` / 32 MiB
- Backup stock intacto: `b3d2457f…61e6` (repo + mirror D:)
- Comando: `fastboot -s EYDYTOAQAYLROBWO flash recovery <img>`
- Result: **Sending OKAY / Writing 'recovery' OKAY**(1,730s, exit 0)
- Only 'recovery`; recovered2/vbmeta/boot* untouched
- `fastboot reboot` OKAY; poll 90s **sem** ADB TWRP; retorno ao LK ~55s
- Automatic post-fastboot reboot poll without ADB; ** Correct entry = Vol+ + Power** (user confirmed)
- Restore not executed; backup preserved
- Log: `logs/flash-result-*.md`

## 2026-12-11 — LEVEL 5 CONFIRMED (TWRP running)

- Input: **Vol++Power** after permanent flash
- ADB: `EYDYTOAQAYLROBWO` estado `recovery`
- `product:omni_TokyoPro` · `model:TECTOY_5029Y` · `device:TokyoPro`
- `ro.twrp.version` = **`3.7.1_12-TokyoPro-bringup`**
- Build: `omni_TokyoPro-eng … eng.root.20261211.120902 test-keys`
- Marco: `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img`  
  SHA-256: `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18`
- Logs runtime: `logs/twrp-runtime-20261211/` (`getprop-full.txt`, `recovery.log`, `dmesg.txt`, …)
- Boot conclusion: fastboot boot in this LK; **Flash `recovery` + Vol+/Power = valid path**

### Diagnosis runtime (Level 6 — partial)

| Area | Status | Evidence |
|---|---|---|
| Display | OK | fbdev 720×1520, RGBA8888, `/dev/graphics/fb0` + DRM |
| Touch | OK | `fts ts` (event3) + `mtk-tpd` (event4); navigable UI (`Set page`) |
| USB/ADB | OK | `sys.usb.config=adb`, gadget CONFIGURED, `ffs.adb` |
| MTP | Partial | Functions `mtp.gs0` + `mass storage.0` present; storage MTP IDs in log; **without ‘/date’ mounted** → Limited useful MTP |
| Partitions by-name | OK | Full GPT: recovery/recovery2/boot/boot2/super/userdata/metadata/... |
| Logical (super) | Visible | mapper: `system` dm-1, `vendor` dm-2, `odm` dm-0; mount system/vendor falha (Invalid argument / Permission denied) |
| `/data` | **Falha** | f2fs in `mmcblk0p50`; ‘Unable to mount’/data’; ‘unable to find crypto footer’; Probable FBE |
| `/cache` | Falha | ext4 `mmcblk0p49`; Invalid argument |
| `/metadata` fstab | Suspeito | fstab points `/metadata` → `md udc` (p16); partition `metadata` is p17 |
| Criptografia | Bloqueio N6 | `ro.crypto.volume.filenames_mode=aes-256-cts`; keymaster version vazio no log; decrypt CLI → signal 6 / failed |
| MicroSD / OTG | Paths errados | fstab `/devices/platform/externdevice*` e `mt_usb*` → “Error opening '/devices/platform/'” |

### Not executed (preservation)

- Wipe / format data / repair / additional flash / recovery change installed

### Next (Level 6→7)

1. Corrigir fstab metadata (`metadata` vs `md_udc`) e flags FBE (`TW_INCLUDE_CRYPTO`, fileencryption).
2. Habilitar decrypt FBE / keymaster sem formatar.
3. Montar `/data` e validar backup/restore + MTP com storage real.
4. Ajustar paths MicroSD/OTG.
5. New build only after stable diagnosis — **do not overwrite Mark Level 5 without backup of the current image**.

## 2026-12-11 — Level 6 research + experimental build (without flash)

### Descobertas (probe ADB em TWRP Level 5)

- **'/metadata' correct = `md udc` (p16)**: ext4 mountable; IvanIsOK identical. **`metadata` (p17)** without FS (zeros) — do not use.
- **`/cache`**: without superblock (zeros); mount failure; does not block external storage.
- **FBE**: `filenames mode=aes-256-cts`; raw `userdata` via TWRP reads zeros (boot OK); TEE Trustonic `/dev/mobicore*`; keymaster version empty; missing stack vendor for legitimate decrypt (N7).
- **MicroSD**: real host `/devices/platform/externdevice/mmc host/mmc1` (no card → without mmcblk1).
- **OTG**: `/devices/platform/mt_usb/musb-hdrc/usb1`.
- Doc: `docs/level6-fbe-storage-investigation.md`

### Experimental build (not flashed)

- `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img`
- Ver `builds/experimental/LEVEL6-EXP-NOTES.txt` + `.sha256`
- Marco Level 5 **intact**: `…LEVEL5-CONFIRMED.img` SHA `358e80f1…d2f18`
- Recovery installed **not changed**

### Still pending to close Level 6/7

- Test SD with card inserted + OTG with pendrive (new path)
- Integrar blobs Trustonic/keymaster do vendor stock para decrypt FBE
- MTP with ‘/date’ mounted after decrypt

## 2026-12-11 — Flash + runtime Level 6 experimental

### Pre-checks
- Imagem `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img` SHA `7f5be058…ee7f` OK (32 MiB)
- Marco Level 5 SHA `358e80f1…d2f18` OK
- Backup stock `b3d2457f…61e6` OK (repo + mirror D:)
- Restore available: Level 5 milestone ** or** stock dump

### Flash
- LK (`is-userspace: no`) · only `recovery`
- `Sending/Writing recovery OKAY` (exit 0)
- Entrada: Vol+ + Power → ADB `3.7.1_12-TokyoPro-level6-exp`

### Runtime
| Item | Result |
|---|---|
| FBE flags | **Reconhecidas**: `aes-256-xts` + `aes-256-cts:v2` |
| `/metadata` | **Mounta**(`md udc`); content only lost+found |
| MicroSD path | OK (no path error); host mmc1 active; **No card** → 0 MB/no mmcblk1 |
| USB-OTG path | OK; **no device** → 0 MB |
| MTP | IDs 65537–65539 on log; USB config activates only `adb`; no storage mounted |
| `/data` | Not yet mount (keymaster ver empty) |
| Level 5 file | **not changed** |

Logs: `logs/level6-runtime-20261211/`  
Trustonic/FBE research: `docs/trustonic-fbe-research.md`

### Restore (if necessary)
```
fastboot flash recovery builds\milestones\twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img
```
ou stock:
```
fastboot flash recovery artifacts\device_dump_20261211-124527\recovery.img
```



## 2026-12-11 — Vendor recovery + userdata + Trustonic (post-Level 6)

### Critical findings (RO)
- ‘system’ (dm-1): **GSI Android 13** Phh/ponces (`tdgsi arm64 ab`), not stock.
- `odm` (dm-0): stub stock TECTOY_5029Y / TokyoPro / TCL, `QP1A.190711.020` `v4FBP-0`.
- ‘seller’ (dm-2): ** does not mount**; 0–64 MiB zeros; remaining Trustonic from ~64 MiB.
- Dump vendor: `artifacts/vendor_recovery_20261211/dumps/vendor_mapper.img`
  SHA-256 `ef08bd72b6ac6158913b6e56dabaf0caff5b8536db5d686234f711dacf2c4ae3`
- Userdata: amostras 0/1/4/64 GiB MD5 = zeros (`b6d81b36…`); sem magia F2FS @1024.
- `/metadata` (md udc): mount; only `lost+found`.
- TEE nodes: `/dev/mobicore`, `mobicore-user`, `rpmb0` (sem teei/Microtrust).
- MicroSD/OTG: sysfs OK; no physical media → without mmcblk1/sd*.

### Docs novos
- `docs/vendor-recovery-investigation.md`
- `docs/trustonic-fbe-investigation.md`
- `docs/userdata-filesystem-diagnosis.md`
- `docs/microsd-otg-validation.md`
- `docs/custom-rom-feasibility.md`
- `docs/linux-mint-migration.md`

### Level 7 experimental
- Build OK: `builds/experimental/twrp-TokyoPro-20261211-134124-level7-exp.img`
- SHA-256: `578be3c5073c610d359ad7e0d1919226c65eec692154edfb2010809e95cc41f2`
- Content: diag RO + FBE Level 6 flags; **without** Trustonic blobs still
- Level 5/6** preserved** (revalidated hashes)
- **Not flashed** — wait for explicit authorization
- Prep: `docs/level7-experimental-prep.md`

### Public Firmware (applicant)
- Alcatel 5029Y / TCL `QP1A.190711.020` (romdevelopers / AFH) — baixar e validar antes de usar blobs.


## 2026-12-11 — Firmware stock FOTA TECTOY (CUREF exato)

- CUREF apparatus: `5029Y-GB7TBRF2` → FOTA tv `4FBPTYP0` / `v4FBP-0` / fw id `675015`
- Ferramenta: tcl-fw 4.5.2 (servidor TCL oficial)
- Downloaded (priority): vendor, odm, boot, recovery, dtbo, tee, lk, preloader, vbmeta*, scatter
- 'recovery. img` SHA = device stock dump (`b3d2457f...61e6`)
- Vendor stock raw casa com dump device a partir de 64 MiB; 0–64 MiB no device zerados
- Complete Trustonic inventory + export in `artifacts/firmware stock search 2026121/trust export/`
- Docs: `firmware-stock-recovery.md`, `trustonic-stock-inventory.md`
- Pull large (system/product/oem) em andamento em `D:\TWRP-TokyoPro\firmware_stock\...`
- **No flash**

## 2026-12-11 — Fases 1–6 (auditoria → Level 8 → planos; sem flash)

### Fase 1
- Manifesto: `artifacts/PHASE1_MANIFEST_SHA256.txt`
- Integridade: `docs/FIRMWARE-INTEGRITY.md`
- L5/L6/L7 hashes revalidados; dumps e FOTA D: priorizados

### Level 8 experimental (not installed)
- `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img`
- SHA-256: `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af`
- Selective Trustonic in ramdisk; TEE/keymaster/gatekeeper services**disabled**by default
- Status: `docs/LEVEL8-STATUS.md`

### Plans (no operation on the apparatus)
- `docs/STOCK-RESTORE-PLAN.md`
- `docs/linux-mint-migration.md` (+ `scripts/setup-mint-build-env.sh`)
- `docs/CUSTOM-ROM-ROADMAP.md`

### Git
- Branch `develop/twrp-bringup`; working tree dirty; ** no auto commit/push

### Blocked until explicit authorization
- Flash Level 8
- Stock Restoration (any partition)
- Wipe/format userdata/metadata

