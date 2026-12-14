# Histórico de testes

## 2026-12-11 — Auditoria inicial

### Ambiente

- Host Windows 10 LTSC auditado (ver `build-environment.md`).
- ADB/Fastboot 37.0.3 OK.

### Dispositivo (fastbootd)

- Detectado: `EYDYTOAQAYLROBWO` product `TokyoPro`, unlocked, userspace fastboot.
- `getvar all` salvo em `logs/fastboot-getvar-all-20261211-113554.txt`.
- Partições críticas mapeadas; recovery não exposta em fastbootd.
- `fastboot fetch boot` falhou (sem suporte).

### Artefatos baixados (não flashados)

| Artefato | SHA-256 | Ação |
|---|---|---|
| `artifacts/ref_IvanIsOK_twrp371_recovery.img` | eced7064c26f76c999ecb68b005e9611e4c891ff301bae5e13738827bb3dce31 | apenas análise |
| `artifacts/ref_IvanIsOK_dt/` | clone git android-12.1 | referência |

### Incidente

- `fastboot reboot recovery` acidental → aparelho sumiu da enumeração USB ADB/fastboot.
- Nenhum `erase`/`format`/`flash`/`lock` foi executado.

### Próximos testes (bloqueados até reconexão)

1. Reaparecer em fastboot (preferencialmente **bootloader**, não só fastbootd).
2. Testar `fastboot boot artifacts/ref_IvanIsOK_twrp371_recovery.img` (temporário).
3. Se boot temporário OK → validar ADB/touch/display (Níveis 5–6).
4. Só então planejar flash permanente de recovery com backup prévio.

## 2026-12-11 — Tentativa Nível 5 (boot temporário)

- Modo: **LK fastboot** (is-userspace: no, product k62v1_64_bsp)
- Imagem: rtifacts/ref_IvanIsOK_twrp371_recovery.img
- SHA-256: ECED7064C26F76C999ECB68B005E9611E4C891FF301BAE5E13738827BB3DCE31
- Comando: astboot -s EYDYTOAQAYLROBWO boot <img>
- Resultado host: Sending 'boot.img' (32768 KB) OKAY + Booting OKAY (~1.8s)
- Pós-boot: aparelho sumiu de adb/fastboot ~45s; sem serial TokyoPro em adb
- Depois: voltou a **fastboot** LK
- Conclusão: bootloader aceita download/boot, mas a recovery **não permanece** (panic/fallback ou astboot boot incompleto neste LK)
- astboot fetch ainda sem suporte no LK
- Nenhum flash permanente executado


## 2026-12-11 — Análise pós-falha do boot temporário

- Confirmado: `Booting OKAY` != TWRP iniciado (sem ADB/UI).
- IvanIsOK ramdisk: `k62v1_64_bsp`, TWRP 12.1 (16.1.0), platform mt6765, build eng.ivan.20260127.
- AVB footer presente; descriptor de partição `recovery`; avbtool 1.2.0 test-keys.
- Stock dump GitHub `boot.img` offsets iguais; kernel/DTB/cmdline/os_version diferentes.
- Hipótese principal: `fastboot boot` + AVB/role recovery, ou suporte incompleto de boot temporário no LK.
- Sync TWRP 12.1 migrado para `/home/twrp/android` (ext4) após falha de symlink em /mnt/d.
- Checklist pré-flash: `docs/pre-flash-checklist.md`. Diagnóstico: `docs/boot-failure-diagnosis.md`.


## 2026-12-11 — Build própria + boot temporário

- Artefato: `builds/twrp-TokyoPro-20261211-122451-unofficial.img` (32 MiB)
- SHA-256: `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18`
- Header v2 OK; kernel=IvanIsOK prebuilt; ramdisk ~19.5 MiB
- `fastboot boot`: Sending/Booting OKAY (LK); runtime sem TWRP (mesmo padrão IvanIsOK)

## 2026-12-11 — Dump somente-leitura do aparelho físico

- Método: mtkclient em WSL2 + usbipd (BROM `0e8d:0003`) + kamakiri MT6765
- Saída: `artifacts/device_dump_20261211-124527/` + espelho `D:\TWRP-TokyoPro\backups\TokyoPro_20261211-124527\`
- `recovery` SHA-256: `b3d2457f0b01732243a9c419678df977428ebbedc11b1adf68bc81855a6361e6` (32 MiB)
- `recovery2` idêntico a `recovery`
- Também: boot, boot2, vbmeta*, dtbo — tamanhos = `partition-size` do LK
- Autorização de instalação: `docs/permanent-install-authorization.md`

## 2026-12-11 — Flash permanente `recovery` (autorizado)

- Pré-checks: LK (`is-userspace: no`), product `k62v1_64_bsp`, serial `EYDYTOAQAYLROBWO`
- Imagem: `builds/twrp-TokyoPro-20261211-122451-unofficial.img` SHA `358e80f1…d2f18` / 32 MiB
- Backup stock intacto: `b3d2457f…61e6` (repo + mirror D:)
- Comando: `fastboot -s EYDYTOAQAYLROBWO flash recovery <img>`
- Resultado: **Sending OKAY / Writing 'recovery' OKAY** (1.730s, exit 0)
- Somente `recovery`; recovery2/vbmeta/boot* intocados
- `fastboot reboot` OKAY; poll 90s **sem** ADB TWRP; retorno ao LK ~55s
- Poll automático pós-`fastboot reboot` sem ADB; **entrada correta = Vol+ + Power** (confirmado pelo usuário)
- Restore não executado; backup preservado
- Log: `logs/flash-result-*.md`

## 2026-12-11 — NÍVEL 5 CONFIRMADO (TWRP em execução)

- Entrada: **Vol+ + Power** após flash permanente
- ADB: `EYDYTOAQAYLROBWO` estado `recovery`
- `product:omni_TokyoPro` · `model:TECTOY_5029Y` · `device:TokyoPro`
- `ro.twrp.version` = **`3.7.1_12-TokyoPro-bringup`**
- Build: `omni_TokyoPro-eng … eng.root.20261211.120902 test-keys`
- Marco: `builds/milestones/twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img`  
  SHA-256: `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18`
- Logs runtime: `logs/twrp-runtime-20261211/` (`getprop-full.txt`, `recovery.log`, `dmesg.txt`, …)
- Conclusão boot: `fastboot boot` insuficiente neste LK; **flash `recovery` + Vol+/Power = caminho válido**

### Diagnóstico runtime (Nível 6 — parcial)

| Área | Status | Evidência |
|---|---|---|
| Display | OK | fbdev 720×1520, RGBA8888, `/dev/graphics/fb0` + DRM |
| Touch | OK | `fts_ts` (event3) + `mtk-tpd` (event4); UI navegável (`Set page`) |
| USB/ADB | OK | `sys.usb.config=adb`, gadget CONFIGURED, `ffs.adb` |
| MTP | Parcial | Funções `mtp.gs0` + `mass_storage.0` presentes; storage MTP IDs no log; **sem `/data` montado** → MTP útil limitado |
| Partições by-name | OK | GPT completa: recovery/recovery2/boot/boot2/super/userdata/metadata/… |
| Logical (super) | Visível | mapper: `system` dm-1, `vendor` dm-2, `odm` dm-0; mount system/vendor falha (Invalid argument / Permission denied) |
| `/data` | **Falha** | f2fs em `mmcblk0p50`; `Unable to mount '/data'`; “unable to find crypto footer”; FBE provável |
| `/cache` | Falha | ext4 `mmcblk0p49`; Invalid argument |
| `/metadata` fstab | Suspeito | fstab aponta `/metadata` → `md_udc` (p16); partição `metadata` é p17 |
| Criptografia | Bloqueio N6 | `ro.crypto.volume.filenames_mode=aes-256-cts`; keymaster version vazio no log; decrypt CLI → signal 6 / failed |
| MicroSD / OTG | Paths errados | fstab `/devices/platform/externdevice*` e `mt_usb*` → “Error opening '/devices/platform/'” |

### Não executado (preservação)

- Wipe / format data / repair / flash adicional / alteração da recovery instalada

### Próximo (Nível 6→7)

1. Corrigir fstab metadata (`metadata` vs `md_udc`) e flags FBE (`TW_INCLUDE_CRYPTO`, fileencryption).
2. Habilitar decrypt FBE / keymaster sem formatar.
3. Montar `/data` e validar backup/restore + MTP com storage real.
4. Ajustar paths MicroSD/OTG.
5. Nova build só após diagnóstico estável — **não sobrescrever o marco Level 5 sem backup da imagem atual**.

## 2026-12-11 — Nível 6 investigação + build experimental (sem flash)

### Descobertas (probe ADB em TWRP Level 5)

- **`/metadata` correto = `md_udc` (p16)**: ext4 montável; IvanIsOK idêntico. **`metadata` (p17)** sem FS (zeros) — não usar.
- **`/cache`**: sem superblock (zeros); montagem falha; não bloqueia storage externo.
- **FBE**: `filenames_mode=aes-256-cts`; raw `userdata` via TWRP lê zeros (boot OK); TEE Trustonic `/dev/mobicore*`; keymaster version vazio; falta stack vendor para decrypt legítimo (N7).
- **MicroSD**: host real `/devices/platform/externdevice/mmc_host/mmc1` (sem cartão → sem mmcblk1).
- **OTG**: `/devices/platform/mt_usb/musb-hdrc/usb1`.
- Doc: `docs/level6-fbe-storage-investigation.md`

### Build experimental (NÃO flashada)

- `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img`
- Ver `builds/experimental/LEVEL6-EXP-NOTES.txt` + `.sha256`
- Marco Level 5 **intact**: `…LEVEL5-CONFIRMED.img` SHA `358e80f1…d2f18`
- Recovery instalada **não alterada**

### Ainda pendente para fechar Nível 6/7

- Testar SD com cartão inserido + OTG com pendrive (paths novos)
- Integrar blobs Trustonic/keymaster do vendor stock para decrypt FBE
- MTP com `/data` montado após decrypt

## 2026-12-11 — Flash + runtime Level 6 experimental

### Pré-checks
- Imagem `builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img` SHA `7f5be058…ee7f` OK (32 MiB)
- Marco Level 5 SHA `358e80f1…d2f18` OK
- Backup stock `b3d2457f…61e6` OK (repo + mirror D:)
- Restore disponível: Level 5 milestone **ou** stock dump

### Flash
- LK (`is-userspace: no`) · só `recovery`
- `Sending/Writing recovery OKAY` (exit 0)
- Entrada: Vol+ + Power → ADB `3.7.1_12-TokyoPro-level6-exp`

### Runtime
| Item | Resultado |
|---|---|
| FBE flags | **Reconhecidas**: `aes-256-xts` + `aes-256-cts:v2` |
| `/metadata` | **Monta** (`md_udc`); conteúdo só lost+found |
| MicroSD path | OK (sem erro de path); host mmc1 ativo; **sem cartão** → 0 MB / sem mmcblk1 |
| USB-OTG path | OK; **sem dispositivo** → 0 MB |
| MTP | IDs 65537–65539 no log; config USB ativa só `adb`; sem storage montado |
| `/data` | Ainda não monta (keymaster_ver vazio) |
| Level 5 arquivo | **não alterado** |

Logs: `logs/level6-runtime-20261211/`  
Trustonic/FBE research: `docs/trustonic-fbe-research.md`

### Restore (se necessário)
```
fastboot flash recovery builds\milestones\twrp-TokyoPro-20261211-122451-LEVEL5-CONFIRMED.img
```
ou stock:
```
fastboot flash recovery artifacts\device_dump_20261211-124527\recovery.img
```



## 2026-12-11 — Vendor recovery + userdata + Trustonic (pós-Level 6)

### Achados críticos (RO)
- `system` (dm-1): **GSI Android 13** Phh/ponces (`tdgsi_arm64_ab`), não stock.
- `odm` (dm-0): stub stock TECTOY_5029Y / TokyoPro / TCL, `QP1A.190711.020` `v4FBP-0`.
- `vendor` (dm-2): **não monta**; 0–64 MiB zeros; remanescentes Trustonic a partir de ~64 MiB.
- Dump vendor: `artifacts/vendor_recovery_20261211/dumps/vendor_mapper.img`
  SHA-256 `ef08bd72b6ac6158913b6e56dabaf0caff5b8536db5d686234f711dacf2c4ae3`
- Userdata: amostras 0/1/4/64 GiB MD5 = zeros (`b6d81b36…`); sem magia F2FS @1024.
- `/metadata` (md_udc): monta; só `lost+found`.
- TEE nodes: `/dev/mobicore`, `mobicore-user`, `rpmb0` (sem teei/Microtrust).
- MicroSD/OTG: sysfs OK; sem mídia física → sem mmcblk1/sd*.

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
- Conteúdo: diag RO + flags FBE Level 6; **sem** blobs Trustonic ainda
- Level 5/6 **preservadas** (hashes revalidados)
- **Não flashada** — aguardar autorização explícita
- Prep: `docs/level7-experimental-prep.md`

### Firmware público (candidato)
- Alcatel 5029Y / TCL `QP1A.190711.020` (romdevelopers / AFH) — baixar e validar antes de usar blobs.


## 2026-12-11 — Firmware stock FOTA TECTOY (CUREF exato)

- CUREF aparelho: `5029Y-GB7TBRF2` → FOTA tv `4FBPTYP0` / `v4FBP-0` / fw_id `675015`
- Ferramenta: tcl-fw 4.5.2 (servidor TCL oficial)
- Baixado (prioridade): vendor, odm, boot, recovery, dtbo, tee, lk, preloader, vbmeta*, scatter
- `recovery.img` SHA = dump stock do aparelho (`b3d2457f…61e6`)
- Vendor stock raw casa com dump device a partir de 64 MiB; 0–64 MiB no device zerados
- Trustonic completo inventariado + export em `artifacts/firmware_stock_search_20261211/trustonic_export/`
- Docs: `firmware-stock-recovery.md`, `trustonic-stock-inventory.md`
- Pull large (system/product/oem) em andamento em `D:\TWRP-TokyoPro\firmware_stock\...`
- **Nenhum flash**

## 2026-12-11 — Fases 1–6 (auditoria → Level 8 → planos; sem flash)

### Fase 1
- Manifesto: `artifacts/PHASE1_MANIFEST_SHA256.txt`
- Integridade: `docs/FIRMWARE-INTEGRITY.md`
- L5/L6/L7 hashes revalidados; dumps e FOTA D: priorizados

### Level 8 experimental (não instalado)
- `builds/experimental/twrp-TokyoPro-20261211-140152-level8-exp.img`
- SHA-256: `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af`
- Trustonic seletivo no ramdisk; serviços TEE/keymaster/gatekeeper **disabled** por padrão
- Status: `docs/LEVEL8-STATUS.md`

### Planos (sem operação no aparelho)
- `docs/STOCK-RESTORE-PLAN.md`
- `docs/linux-mint-migration.md` (+ `scripts/setup-mint-build-env.sh`)
- `docs/CUSTOM-ROM-ROADMAP.md`

### Git
- Branch `develop/twrp-bringup`; working tree dirty; **sem** commit/push automático

### Bloqueado até autorização explícita
- Flash Level 8
- Restauração stock (qualquer partição)
- Wipe/format userdata/metadata

