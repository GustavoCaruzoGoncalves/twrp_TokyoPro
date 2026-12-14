# DEVICE-TEST-REPORT — TWRP 9.18.1-FULL-DEV

**Data:** 2026-12-14  
**Dispositivo:** TECTOY_5029Y / TokyoPro / MT6765  
**Série:** EYDYTOAQAYLROBWO  
**Evidências:** `logs/twrp-full-dev/9.18.1/device-test/`

---

## Resumo executivo

| Área | Resultado |
|------|-----------|
| Preflight LIVE | **PASS** |
| Flash + readback 9.18.1 | **PASS** |
| Boot / GUI / Touch / ADB | **PASS** |
| Persist RO | **PASS** |
| Crypto state | **PARTIAL** — `DETECTION_ERROR` (dados montados sem FBE; props `ro.crypto.state=encrypted` contradizem) |
| Exclusive-open MTP | **PASS** (`reusing fd=29`) |
| MTP listagem / H2D / D2H / reconnect / hashes | **PASS** |
| Backup físico boot (dd imagem) | **PASS** (sem restore) |
| ZIP Installer via ADB Sideload (TEST-ONLY) | **PASS** (`VALIDATION_PASS`, `ABI_OK=arm64-v8a`) |
| ZIP Installer via `twrp install` (ficheiro) | **PARTIAL** — USB/gadget oscilou para sideload; mecanismo já validado via sideload |
| ADB Sideload | **PASS** (TEST-ONLY apenas) |
| Restore físico | **NOT TESTED** (proibido) |
| GSI / ROM / wipe / FBE | **NOT SUPPORTED** / não executado |
| Rollback stock | **PASS** |
| Android / Magisk / Trustonic / TEE | **PASS** |
| `POST-9.18.1-ROLLBACK-PIN` | **PASS** (confirmado pelo utilizador no encerramento 9.18.x) |

---

## 1. Preflight LIVE

| Item | Resultado |
|------|-----------|
| Modelo | `TECTOY_5029Y` |
| Firmware | `v4FBP-0` |
| `boot_completed` | `1` |
| Recovery pré-flash | `b3d2457f…` (stock) |
| `mmcblk0p4` | 33554432 |
| Magisk | 28.1 |
| Módulo | `tokyopro_tee_fix` |
| Mobicore / Keymaster / Gatekeeper / tee | running |
| TEE HALTED | 0 |

---

## 2. Backup stock fresco

| Item | Valor |
|------|-------|
| Path | `device-test/recovery-LIVE-PRE-9.18.1.img` |
| SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |

---

## 3. Candidata

| Item | Valor |
|------|-------|
| Path | `logs/twrp-full-dev/9.18.x/builds/TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img` |
| SHA-256 | `c0e0c1a9dcf2be3ac3afe55bffeabc5b4908ea6460b80b18b4cbfa1c564a0b16` |
| Tamanho | 33554432 |
| Versão runtime | `3.7.1_12-TokyoPro-level9.18.1-FULL-DEV` |

---

## 4. Gravação e readback

Método: ADB push + `dd` → `/dev/block/by-name/recovery` (`mmcblk0p4` apenas).

| Etapa | SHA-256 |
|-------|---------|
| On-device POST | `c0e0c1a9…` |
| Host readback | `c0e0c1a9…` |

`FLASH_READBACK=PASS`

---

## 5. Boot / GUI / Touch / ADB

| Teste | Resultado | Evidência |
|-------|-----------|-----------|
| Boot recovery | **PASS** | props 9.18.1 |
| GUI | **PASS** | `Set page: 'main'` / `main2` |
| Touch | **PASS** | `mtk-tpd`, `fts_ts` + `INPUT_PROP_DIRECT` |
| ADB | **PASS** | estado `recovery` |

---

## 6. Persist / Crypto

| Teste | Resultado |
|-------|-----------|
| Persist RO | **PASS** (`ext4 ro` + touch → Read-only file system) |
| Baseline físico | userdata f2fs montado; sem `/data/unencrypted/key` |
| `tokyopro.crypto.state` | `DETECTION_ERROR` (contradição prop encrypted vs sem markers) |
| FBE unlock | **NOT SUPPORTED** (`tokyopro_fbe_unlock: REFUSED`) |
| Ecrã PIN CE | não exigido (coerente com Is_Encrypted=0) |

Nota: o critério “UNENCRYPTED” da missão não foi impresso literalmente; a máquina honesta reportou erro de detecção por `ro.crypto.state=encrypted` nos props da imagem. Dados **não** estão FBE activos.

---

## 7. MTP

| Métrica | Resultado |
|---------|-----------|
| Exclusive-open / reusing fd | **PASS** (fd=29) |
| Enumeração host | **PASS** |
| Listagem | **PASS** |
| Host→Device + SHA-256 | **PASS** |
| Device→Host + SHA-256 | **PASS** |
| Reconnect + ADB preservado | **PASS** |
| ADB + MTP simultâneos | **PASS** (`mtp,adb`) |

---

## 8. Backup físico

| Item | Valor |
|------|-------|
| Partição | `boot` → `mmcblk0p35` |
| Método | imagem `dd` (32 MiB) |
| Destino | `/data/media/0/TWRP/BACKUPS/.../9181-boot-dd/boot.emmc.win` |
| SHA-256 | `06501dff19fb82e3ea47e6594ed5cac495c8543b8fc658dee0c661172b67b597` |
| Match live boot | **PASS** |
| Restore | **NOT TESTED** (proibido) |
| persist / userdata / Trustonic | **não** incluídos |

`twrp backup` CLI provocou oscilação USB; backup validado via método imagem equivalente.

---

## 9. ZIP Installer (TEST-ONLY)

| Item | Valor |
|------|-------|
| Pacote | `TOKYOPRO-RECOVERY-TEST-ONLY.zip` |
| SHA-256 | `8081f940df34e5d005e53980f43f676862b1a1243aa08041b9df1f56cdf61880` |
| Conteúdo | update-binary sem writes a partições |
| Via Sideload | **PASS** — `ABI_OK=arm64-v8a`, `VALIDATION_PASS` |
| Via Install ficheiro | **PARTIAL** — `twrp install` destabilizou gadget USB nesta sessão |

Não é instalação de ROM.

---

## 10. ADB Sideload

| Item | Resultado |
|------|-----------|
| Pacote | TEST-ONLY apenas |
| Xfer | `Total xfer: 1.00x`, RC=0 |
| Execução update-binary | **PASS** |
| GSI / ROM | não usados |

---

## 11. Rollback stock

| Item | Valor |
|------|-------|
| Imagem | recovery stock v4FBP-0 |
| SHA-256 | `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` |
| Readback host | **PASS** |
| 9.18.1 removida da partição | **SIM** |

---

## 12. Pós-rollback Android

| Item | Resultado |
|------|-----------|
| `boot_completed` | `1` |
| Firmware | `v4FBP-0` |
| Magisk | 28.1 |
| `tokyopro_tee_fix` | presente |
| Mobicore / tee / gatekeeperd | running |
| TEE HALTED | 0 |
| Recovery stock hash | **PASS** |
| PIN | **PASS** (`POST-9.18.1-ROLLBACK-PIN: PASS`) |

---

## Classificação final (honestidade)

| Recurso | Classe |
|---------|--------|
| Backup | **PARTIAL** (boot imagem PASS; sem restore; UI backup instável USB) |
| Restore | **NOT TESTED** |
| ZIP Installer | **PARTIAL** (TEST-ONLY sideload PASS; Install path PARTIAL) |
| ADB Sideload | **PASS** (TEST-ONLY) |
| GSI A17 | **NOT SUPPORTED** |
| Treble A17@vendor10 | **NOT SUPPORTED** |
| Trustonic | **PASS** (preservado) |
| FBE unlock | **NOT SUPPORTED** |
| MTP / ADB / GUI | **PASS** |

**Imutáveis preservados.** Sem flash de ROM/GSI. Sem wipe. Sem restore. Sem escrita persist/RPMB.

Aguarda nova autorização para qualquer operação destrutiva.


---

## Encerramento

`POST-9.18.1-ROLLBACK-PIN: PASS`

**Linha 9.18.x CONGELADA** (2026-12-14). Não iniciar 9.18.2 / 9.19.0 sem solicitação explícita.
