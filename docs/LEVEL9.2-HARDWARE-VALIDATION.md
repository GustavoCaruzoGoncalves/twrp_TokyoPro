# Level 9.2 — hardware validation (TokyoPro)

**Date:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**CUREF / modelo:** `5029Y-GB7TBRF2` / `TECTOY_5029Y` / `TokyoPro`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
**SHA-256:** `6975c5cffd9f955461807d12303cc33079a374f8789d63d38a88e6e560c676d1`  
**Logs:** `logs/level9.2-flash-20261211/`

## Scope executed

| Authorized | Feito |
|------------|-------|
| Flash only `recovery' | sim |
| Reboot recovery + smoke | sim |
| VINTF / Trustonic / KM (non-destructive) | sim |
| Diagnostic FBE (without wipe) | sim |
| RPMB read only | sim |
| Rollback L9-prep | **Not necessary** (boot OK) |

* *Not executed:**wipe/format/erase, flash from other partitions, RPMB writing, `TW FORCE KEYMASTER VER'.

---

## Phase 1 — pre-checks

| Check | Result |
|-------|-----------|
| Modelo / product | `TECTOY_5029Y` / `TokyoPro` |
| Serial | `EYDYTOAQAYLROBWO` |
| Bootloader | `unlocked: yes` |
| Fastboot | LK (`is-userspace: no`) — not fastbootd |
| Artefato existe | 32 MiB (`33554432`) |
| SHA-256 L9.2 | **match** `6975c5cf…76d1` |
| Backup L9-prep | presente |
| SHA-256 L9-prep | **match** `5531b619…d65f` |
| Destination | exclusivamente `recovery` |

Source: `01-precheck.txt`, `02-lk-identity. txt`.

---

## Phase 2 — Installation

```
fastboot -s EYDYTOAQAYLROBWO flash recovery …/twrp-TokyoPro-LEVEL9.2-exp.img
Sending 'recovery' (32768 KB)  OKAY [  1.304s]
Writing 'recovery'             OKAY [  0.431s]
Finished. Total time: 1.739s
EXIT:0
```

Source: `03-flash-recovery.txt`. Next `reboot recovery` → ADB `recovery` (`04-reboot-recovery.txt`).

---

## Fase 3 — smoke

| Item | Result |
|------|-----------|
| Version | `3.7.1_12-TokyoPro-level9.2-exp` |
| Level prop | `ro.twrp.tokyopro.level=9.2-exp` |
| Touch | `fts_ts` (Focaltech) + `mtk-tpd` |
| ADB / USB | `mtp,adb` |
| Brilho | `lcd-backlight` = 125 |
| Mapper | `system/vendor/product/odm` (dm-0…3) |
| Fstab | base L6 / L9-prep (metadata=`md_udc`, FBE xts:cts:v2) |
| Severe regression vs L9-prep | ** No** (IU up; detected partitions) |

`fb0/virtual_size` reportou `736,3040` (altura ≈ 2× painel; alinhado a double-buffer). Sem wipe/format.

Source: `05-smoke.txt`, `14-service-logs-smoke. txt`.

---

## Fase 4 — VINTF (prioridade)

### Artefato / ramdisk (OK)

No recovery (ramdisk `/vendor`):

- `manifest/android.hardware.keymaster@4.0.xml` — `IKeymasterDevice/default`, version **4.0**
- `manifest.xml` enxuto (KM + GK + TEE + teeregistry)
- Fragmentos GK / Trustonic presentes

Parse **host** from the XML pulled from the device → `keymaster ver=4.0`.

### Runtime TWRP (FALHA)

`recovery.log`:

```
Keymaster_Ver::Unable to find vendor manifest…
Keymaster_Ver::Using keymaster version '' for decryption
```

Prop: `keymaster_ver=[]`  
Ausentes no log: `Separate manifest doesn't exist`, `Looking for 'android.hardware.keymaster'`, `Found version`.

### Cause root (evidence)

`Get_Service_From_Manifest` faz:

```cpp
Exec_Cmd("find … -name *android.hardware.keymaster*", filename, false);
// filename inclui '\n' (fgets / popen — sem trim)
if (Path_Exists(filename)) { /* parse */ }
```

Prova host: `os.path.exists(path)` True; `os.path.exists(path+"\n")` **False**.

With the L9.2 fragment present, `find` returns path+`\n` → `Path Exists` fails → **not** falls into fallback `manifest.xml` → empty version.
Ironia: o fragmento dedicado dispara o bug; sem trim, a descoberta runtime falha apesar do VINTF correto.

** No** if forced `keymaster ver'. Criterion “TWRP discovers and effectively uses KM 4.0” → **not fulfilled** in this flash.

Sources: `06-vintf.txt`, `08-vintf-debug.txt`, `11-vintf-content.txt`, `recovery. log`, code `twrp-functions.cpp` (`Exec Cmd` / `Get Service From Manifest`).

---

## Fase 5 — Trustonic / Keymaster

### Auto-start (`on fs`)

`init.recovery.trustonic.rc` define `on fs` → `start tokyopro_trustonic_start` e trigger `tokyopro.trustonic.start=1`.  
No boot: **No process Trustonic/KM beyond `hwservicemanager`. 'setprop' also did not materialize 'init.svc.'. Hypothesis: RC recovery trigger `on fs` did not work in time / start of oneshot did not engage.

### Start manual (script direto, sem duplicar)

`/system/bin/tokyopro_trustonic_start.sh` → todos OK:

| Service | PID (exemplo) | Estado |
|---------|---------------|--------|
| `android.hidl.allocator@1.0-service` | 684 | up |
| `mcDriverDaemon` | 689 | up |
| `vendor.trustonic.tee@1.0-service` | 700 | up |
| `vendor.trustonic.teeregistry@1.0-service` | 706 | up |
| `android.hardware.keymaster@4.0-service.trustonic` | 713 | up; fd `/dev/hwbinder` |
| `android.hardware.gatekeeper@1.0-service` | 720 | up |

### Operation HAL

- Services logs stdout at `/tmp/tokyopro-*.log` → **empty**
- `lshal` **ausente** no recovery
- dmesg: banner `teeKeyMaster4` / `Keymaster TA version 0400.0000` / API 4  
- Em seguida (PID KM): `mcp_cmd: open session: res 4` (ERROR -16)
- * *No** useful record proof on hwservicemanager or successful HAL call

Processo ativo ≠ HAL operacional.

Sources: `07-trustonic.txt`, `09-manual-trustonic.txt`, `10-hal-ops.txt`, `13-hal-crypto-detail.txt`, `17-init-trustonic-rc.txt`.

---

## Phase 6 — FBE (diagnosis only)

| Item | Result |
|------|-----------|
| `ro.crypto.state` | `encrypted` |
| `ro.crypto.type` | `file` |
| filenames_mode | `aes-256-cts` |
| `/data` | mounted f2fs; names**cifred ** visible |
| `fscrypt_initialize_systemwide_keys` | **fail ×3** (`recovery.log`) |
| metadata (`md_udc`) | ** Not mounted at the time of collection |
| Destructive actions | **nenhuma** |

First useful failure in post-boot string: 'keymaster see' empty → KM stack not ready in decrypt → `fscrypt initiate systemwide keys' fail. Even with a stack started manually afterwards, no destructive decrypt was performed or FBE was counted.

Source: `12-fbe-rpmb.txt`, `recovery.log`.

---

## Fase 7 — RPMB (RO)

| Item | Result |
|------|-----------|
| Nodes | `/dev/block/mmcblk0rpmb`, `/dev/rpmb0`, `/dev/mobicore`, `/dev/mobicore-user` |
| Threads | `[rpmb_open]` (D), `[mmcqd/0rpmb]` |
| Erro persistente | `open session res 4` / `result(6)` (dezenas de retries) |
| Also | `res 32` (primeiro), `res 8` via `mcDriverDaemon` |
| Writing / provisioning | ** No |

VINTF did not resolve RPMB. Parity with previous stock vs recovery diagnosis maintained: stock has KM OK + functional RPMB path; recovery remains blocked in open session.

Source: `12-fbe-rpmb.txt`, `09-manual-trustonic.txt`.

---

## Phase 8 — rollback

Not applied. L9.2 initializes; smoke without preventive regression. Image L9-prep and hash `5531b619...d65f` remains valid for future rollback.

---

## Main criterion

| Criteria | Estado |
|----------|--------|
| Effective discovery KM 4.0 without forced version | **FALHA** (bug trim/`Path_Exists` no `find`) |
| HAL registrada e operacional | **FALHA** (open session `res 4`) |
| FBE decrypt | **FALHA** (fscrypt fail; independente) |
| Smoke/recovery-only installation | **OK** |

## Recommendation Level 9.3

1. **Trim** of the result of `Exec Cmd` in `Get Service From Manifest` (or `find-print0` + reading without `\n`) — unlocks `keymaster ver=4.0` for real.
2. Image workaround (if not patch TWRP): remove loose fragment and leave only `manifest.xml` (find empty → fallback path without newline).
3. Guarantee start Trustonic**before**from `Process Keymaster Version` / decrypt (init import timing or explicit call in recovery early).
4. RPMB: separate track (timing daemon vs `rpmb open`, paths auth token, comparison GUD stock) — without writing.
