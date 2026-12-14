# Level 9.5 — Trustonic Research / MobiCore / TEE

**Date:** 2026-12-11  
**Device:** EYDYTOAQAYLROBWO / TECTOY 5029Y / TokyoPro / CUREF 5029Y-GB7TBRF2
**Recovery instalada:** Level 9.4-exp (`ro.twrp.tokyopro.level=9.4-exp`)  
**Artefato L9.4:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
* * Scope:** diagnosis runtime ** without flash**, without wipe, without RPMB writing, without userdata/metadata change.

## Veredito

The TEE session failure ** does not begin** with `daemon not connected`. The first proven failure is `mcp cmd: open session: res 32` (`MC MCP RET ERR DOWNGRADE NOT AUTHORIZED`) in `rpmb open` ~4.7s after boot, with daemon ** already connected**.

Dominant environmental cause: **`/mnt/vendor/persist` in recovery is tmpfs**, not the partition `persist` (`mmcblk0p22`). Stock requires `mcRegistry/Store 1.tf` and `backup/00000000. Authtokcont' on this path. In L9.4 the daemon operates on a distinct ephemeral Store and `MC AUTH TOKEN PATH` points to an empty backup.

`daemon not connected` is **consequence** of the death of `mcDriverDaemon` (~13s), typically after the oneshot `tokyopro trustonic start` close. With manual restart (script out of init cgroup), daemon remains; nevertheless Keymaster continues with `open session res 4` (`NO MORE SESSIONS`).

## Temporal sequence (boot L9.4 + diagnostic rest)

| t (s) | Quem | Evento |
|------:|------|--------|
| 4.185 | mcDriverDaemon | `admin_open` TGID 404 — canal admin OK |
| **4.707** | **rpmb_open** | **Primeira falha: res 32 DOWNGRADE_NOT_AUTHORIZED** |
| 4.717 | mcDriverDaemon | res 8 INVALID_PARAM |
| 6.894 | rpmb_open | res 4 NO_MORE_SESSIONS; `result(6)` UNKNOWN |
| 8.918 | tee_log | banner teeKeyMaster4 |
| 8.922 | keymaster | res 4 NO_MORE_SESSIONS |
| ~13 | — | daemon desconecta (inferido) |
| 23+ | rpmb_open | `daemon not connected after 10s/20s/30s` |
| 55.568 | mcDriverDaemon | restart manual TGID 606 |
| 55.856 | rpmb_open | `rpmb gp open session mc ret=0` (partial success) |
| 60.439 | keymaster | ainda res 4 com daemon vivo |

Logs: `logs/level9.5-investigation/`, `logs/level9.4-flash-20261211/12-death-km-rpmb.txt`.

## Quem inicia / quem permanece / quem morre primeiro

1. **Primeiro a iniciar (stack Trustonic):** `tokyopro_trustonic_start` (oneshot) → `android.hidl.allocator` → `mcDriverDaemon` → tee → teeregistry → keymaster → gatekeeper.
2. * *After auto boot:** none of these processes remain (except hwservicemanager).
3. **First to fail (TEE logic):**MCP session in `rpmb open` (res 32), **not**the disconnection of daemon.
4. **Primeiro processo a sumir (userspace):** o conjunto iniciado pelo oneshot (daemon incluso) ~13s; a mensagem no kernel aparece depois.
5. * *After adb restore:** processes remain (PPID 1); KM sessions still fail.

## Preservation (this step)

- No written partition (`fastboot flash` / `dd` / wipe / format: **no**).
- No RPMB writing.
- `userdata` / `metadata` intactos.
- Persist inspected only with `mount-o ro` in `/tmp/persist ro*` and **unmounted**.
- Level 9.4 permanece a recovery instalada.
- Artifacts L5–L9.4 not overwritten; no commit/push git.

## Artifacts of this investigation

| Caminho | Content |
|---------|----------|
| `tests/level9.5/` | Scripts de coleta |
| `logs/level9.5-investigation/` | Snapshots, ABI, persist RO, timeline |
| `docs/LEVEL9.5-*.md` | Thematic reports |

## Documentos relacionados

- `LEVEL9.5-TRUSTONIC-ROOT-CAUSE.md`
- `LEVEL9.5-MOBICORE-DRIVER.md`
- `LEVEL9.5-ABI-DEPENDENCIES.md`
- `LEVEL9.5-KEYMASTER-HIDL.md`
- `LEVEL9.5-RPMB.md`
- `LEVEL9.5-NEXT-STEPS.md`
