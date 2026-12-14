# FEATURE-MATRIX — TokyoPro TWRP Full Dev

* * Validated base:**9.17.13 (`MTP-FULL-PASS`, PIN post-rollback PASS)
** New line:** `9.18.0-FULL-DEV` (offline; ** without authorised flash)
**Date:** 2026-12-14

Legenda:
- **PASS** — proven in hardware (or offline with strong and marked evidence).
- **PARTIAL** — code/infra exists; incomplete or inconsistent validation with live firmware.
- **NOT SUPPORTED** — incompatible / purposely switched off / not applicable to the current state.
- **HW?** Column: validated on hardware in this generation (9.17.x)?

---

## Interface and operation

| Funcionalidade | Estado | HW? | Implementation | Dependencies | Limitations | Offline | Riscos | Next action |
|---|---|---|---|---|---|---|---|---|
| GUI | PASS | Sim | TWRP 12.1 theme portrait_hdpi | framebuffer | — | visual pack | baixo | regression in each build |
| Touch | PASS | Sim | mtk-tpd + fts_ts | kernel input | — | getevent logs | baixo | regression |
| Navigation | PASS | Sim | pages main/main2 | GUI | — | — | baixo | — |
| Android Restart | PARTIAL | Partial | reboot action | LK | Stock cycle OK post-rollback | — | medium | teste dedicado 9.18 |
| Restart recovery | PARTIAL | Partial | reboot recovery | — | usado em testes | — | baixo | documentar |
| Bootloader | PARTIAL | Not in this series. | reboot bootloader | LK | fastboot boot not**supported | — | medium | fastboot flash only if authorized |
| Desligar | PARTIAL | No, no, no. | power off | — | not exercised 9.17.13 | — | baixo | smoke HW futuro |
| Logs | PASS | Sim | `/tmp/recovery.log` | — | — | pull | baixo | — |
| Terminal | NOT SUPPORTED | — | `TW_EXCLUDE_BASH/NANO/PYTHON` | — | deleted from DT | — | — | decidir se reativar em 9.18 |
| ADB | PASS | Sim | ffs.adb + adbd | USB gadget | — | — | baixo | manter |
| MTP | PASS | Sim | f_mtp + exclusive-open fix 9.17.13 | `/dev/mtp_usb` | reconnect settle agressivo | sims | baixo | polish reconnect loop |

## Armazenamento

| Funcionalidade | Estado | HW? | Implementation | Dependencies | Limitations | Offline | Riscos | Next action |
|---|---|---|---|---|---|---|---|---|
| Assembly /date | PASS* | Sim* | f2fs userdata | fstab | == sync, corrected by elderman == @elder man | — | alto se FBE real | align crypto detection |
| Desmontagem | PARTIAL | No, no, no. | TWRP std | — | — | — | medium | teste |
| Detect partitions | PASS | Sim | GPT by-name | — | dynamic super OK | — | baixo | — |
| Available space | PASS | Sim | Size/Used no log | — | — | — | baixo | — |
| FS ext4 | PASS | Sim | system/vendor/persist… | — | — | — | baixo | — |
| FS f2fs | PASS | Sim | userdata | kernel f2fs | — | — | medium | — |
| Backup | PARTIAL | Not 9.17.13 | TWRP backup engine | space | crypto flags enganosas | — | alto | plano 9.18 + HW |
| Restore | PARTIAL | No, no, no. | TWRP restore | valid backup | risco imagem errada | — | alto | selective validation |
| Integridade backup | PARTIAL | No, no, no. | digests TWRP | — | — | — | medium | habilitar checks |
| Access files | PASS | Sim | file manager + MTP | mountable date | sem FBE | — | — | — |
| microSD | PARTIAL | No, no, no. | externdevice fstab | card | slot exists; not tested 9.17. 13 | — | baixo | HW test with card |
| Persist | PASS RO | Sim | fstab `fsflags=ro` | RO policy | Forbidden RW | — | critical if RW | keep RO until auth |

## Maintainer

| Funcionalidade | Estado | HW? | Implementation | Dependencies | Limitations | Offline | Riscos | Next action |
|---|---|---|---|---|---|---|---|---|
| ZIP install | PARTIAL | No, no, no. | updater-script engine | ZIP | not validated TokyoPro | unpack tests | alto | offline + HW controlado |
| Image flash (img) | PARTIAL | No, no, no. | dd helpers | partition size | recovery already validated via adb+dd host | size/hash checks | alto | UI flash only with gates |
| ADB sideload | PARTIAL | No, no, no. | adbd sideload | USB | not tested | — | medium | teste HW |
| Wipe controlado | NOT SUPPORTED* | — | GUI presente | — | * prohibited at this stage; do not validate | — | critical | only with explicit auth |
| Format Data | NOT SUPPORTED* | — | GUI presente | — | *Forbidden; would destroy PIN/SP | — | critical | bloqueado |
| FS repair | PARTIAL | No, no, no. | e2fsck/fsck.f2fs | tools | not exercised | — | alto | safe criteria |
| Reboot modes | PARTIAL | Partial | actions | LK | ver acima | — | medium | matriz de ciclos |

## Encryption / authentication

| Funcionalidade | Estado | HW? | Implementation | Dependencies | Limitations | Offline | Riscos | Next action |
|---|---|---|---|---|---|---|---|---|
| Real FBE detection | PARTIAL | Yes (useful failure) | fstab TWRP `fileencryption=…` | diverge do vendor live | reporta encrypted sem o ser | comparar fstab | alto | real props/FS detection |
| Pedido PIN/senha crypto | NOT SUPPORTED (hoje) | Yes (absence) | pages decrypt_* no tema | `TW IS ENCRYPTED` + not decrypted | **not shown**: unencrypted date + `Is Decrypted` | log analysis | — | ver FBE reports |
| Unlock CE/DE | NOT SUPPORTED | — | stub `tokyopro_fbe_unlock` recusa | KM/GK/vold/Trustonic | session RO | — | critical | only after real FBE + auth |
| FDE | NOT SUPPORTED | — | — | fstab footer legado | live `encryptable=footer` sem crypto ativa | — | — | N/A |
| Trustonic TEE em recovery | PARTIAL | History L9 | HALs + Magisk module in OS | RPMB/Store | `tee.swd=0`; unlock FBE stub | — | critical | do not improvise |
| Lockscreen PIN (Android) | PASS | Sim | GK+SP+KM | Android OS | **≠** FBE | — | — | do not confuse |

## USB

| Funcionalidade | Estado | HW? | Notas |
|---|---|---|---|
| MTP | PASS | Sim | 9.17.13 FULL |
| ADB + MTP | PASS | Sim | `mtp,adb` |
| Reconnection | PASS / PARTIAL polish | Sim | funciona; loop settle a melhorar |
| 'fastboot boot' | NOT SUPPORTED | Sim (falha conhecida) | LK sem suporte |

---

## Status summary

| PASS (HW) | PARTIAL | NOT SUPPORTED / bloqueado |
|---|---|---|
| GUI, Touch, Logs, ADB, MTP, partitions, f2fs/ext4 mount, Persist RO, PIN Android (OS) | Backup/Restore/ZIP/Sideload/reboot modes/SD, FBE detect mismatch, Trustonic-in-recovery | Deleted terminal tools, Format/Wipe (policy), FBE unlock, FDE, fastboot boot, crypto password display (not applicable to unencrypted baseline) |
