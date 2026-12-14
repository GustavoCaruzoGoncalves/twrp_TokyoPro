# Hardware validation — TWRP Level 9-prep

**Date:** 2026-12-11 (~17:26–17:30 America/Sao_Paulo)  
**Serial:** `EYDYTOAQAYLROBWO` · TECTOY_5029Y · TokyoPro  
**Imagem:** `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img`  
**SHA-256:** `5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f`  
**Logs:** `logs/level9-flash-20261211/`  

## 1. Installation result

| Item | Result |
|------|-----------|
| Pre-checks (serial, hash, size 32 MiB, L6 backup) | OK |
| Mode | LK fastboot (`is-userspace: no`, `unlocked: yes`) |
| Comando | `fastboot -s EYDYTOAQAYLROBWO flash recovery …LEVEL9-prep.img` |
| Fastboot | Sending OKAY / Writing OKAY (1.718 s, exit 0) |
| Partitions played | **Recovery only ** |
| ‘recovery’ post-flash SHA | `5531b619…d65f` (= artefato) |
| `recovery2` | `b3d2457f…61e6` stock — **intacto** |
| Wipe/format/userdata | **not executed** |

## 2. Smoke test

| Teste | Result |
|-------|-----------|
| Boot recovery | OK (`fastboot reboot recovery`) |
| `ro.twrp.version` | `3.7.1_12-TokyoPro-level9-prep` |
| `ro.twrp.tokyopro.level` | `9-prep` |
| Serial / model / device | EYDYTOAQAYLROBWO / TECTOY_5029Y / TokyoPro |
| fb0 + brilho | OK (`/dev/graphics/fb0`, brightness 125) |
| Touch | OK (`fts_ts`, `mtk-tpd`) |
| ADB | OK (`recovery`) |
| USB | `mtp,adb` + functions ffs/mtp/mass storage |
| Mapper system/vendor/product/odm | Presentes; mount RO **OK** (stock v4FBP-0) |
| metadata `md_udc` | Mount RO OK |
| fstab L6 paths / FBE flags | Preserved |
| Bateria | 79% Charging |

## 3. Paridade com Level 6

* *No preventative regression.**UI/ADB/touch/logical assemblies/fstab/SD-OTG equivalent or better (USB already in `mtp,adb`).
Level 9 remains installed (rollback L6** not required).

## 4. Trustonic Services

| Service | ctl.start | Direct execution | Estado |
|---------|-----------|-----------------|--------|
| `mobicore` (`mcDriverDaemon`) | **Bloqueado** (SELinux label `rootfs`, sem domain transition) | **OK** — processo S; TEE carrega TAs (dmesg) | Parcialmente funcional |
| `trustonic_tee` | Bloqueado | **Falha linker:** `libhidlmemory.so` not found | Non-functional |
| `trustonic_teeregistry` | Bloqueado | **Falha linker:** `libhidlmemory.so` not found | Non-functional |
| `trustonic_keymaster` | Bloqueado | ** Failure to linker/ABI:** missing 'PureSoftKeymasterContext' symbol (`libkeymaster4. Stock vs soft KM TWRP) | Non-functional |
| `trustonic_gatekeeper` | Bloqueado | Process **initiated**(`binder ioctl`); HAL record not confirmed via `lshal` | Partial / uncertain |

**Kernel:** threads `tee_log` / `tee_scheduler` / `tee_irq_bh` ativos; `/dev/mobicore*` presentes.  
* *RPMB:** `mcp cmd: open session: res 4` / ERROR -16 repeated after daemon — investigate in the next Level (may impact KM).

**hwservicemanager:** running.

## 5. Keymaster

- Manifest vendor keymaster: not found → `keymaster ver=''``
- HAL Trustonic does not rise (ABI/`libkeymaster4`)
- `fscrypt_initialize_systemwide_keys returned fail` (×3)

## 6. Descriptografia FBE

| Esperado | Result |
|----------|-----------|
| keymaster_ver preenchido | ** No** (`'``) |
| fscrypt systemwide keys | * ♪ Missed ♪ |
| `ro.crypto.state` | permanece `encrypted` |
| `twrp mount /data` | Reported “Mounted” (FS f2fs accessible) but ** without** FBE key decrypt |
| Access to encrypted user data | **Not validated / not achieved** |
| Format/wipe | ** No** |

Conclusion: ** Legitimate FBE decrypt not yet functional.** Root cause: incomplete Keymaster Trustonic stack in recovery (libs + SELinux init + possible RPMB).

## 7. MicroSD / OTG

| Item | Result |
|------|-----------|
| Host mmc1 sysfs | Presente |
| `mmcblk1` | Absent — **no card** |
| Host usb1 sysfs | Presente |
| `sd*` | Ausente — **sem pendrive** |
| R/W Media | ** Not tested** (depending on physical media) |

## 8. Problems and To-dos

1. SELinux: bins vendor no ramdisk como `u:object_r:rootfs:s0` → `ctl.start` recusado mesmo permissive.  
2. Falta `libhidlmemory.so` (e possivelmente mais HIDL) no ramdisk.  
3. Incompatibilidade `libkeymaster4.so` stock ↔ soft keymaster TWRP (`PureSoftKeymasterContext`).  
4. RPMB session errors com daemon ativo.  
5. `/date/vendor/mcRegistry` inaccessible without decrypt (`Required key not available`) — use persist tmp OK for testing.
6. MicroSD/OTG with physical media.
7. Packaging policy SELinux / `file contexts` for services Trustonic on the next build.

## 9. Near Recommendation Level (L9.1 / L10)

Priorizar **Keymaster funcional no recovery**, nesta ordem:

1. Incluir `libhidlmemory.so` (+ deps HIDL missing) no ramdisk.  
2. Solve ABI keymaster: align `libkeymaster4*.so`/do not mix PureSoft with Trustonic, or use just coherent stock stack.
3. Fix SELinux labels (`file contexts` + recovery domain) to work.
4. Diagnosticar RPMB/open session res 4.  
5. Retestar FBE **sem wipe**.  
6. Keep L9-prep as recovery installed if stable; or document L9.1 experimental without overwriting this artifact.

**No** advance backup features/ZIP over `/date` to T3 decrypt (see Trustonic doc).
