# Roadmap TWRP definitivo — TokyoPro (TECTOY ON)

**Date:** 2026-12-11  
**Phase:**finalisation — **L9-prep installed**; OK smoke; FBE/Trustonic HAL pending
**Recovery instalada:** Level 9-prep (`5531b619…d65f`)  
**Android:** stock `v4FBP-0` bootable
* *Validation device:**`docs/LEVEL9-HARDWARE-VALIDATION. md`
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9-prep.img`  

Brother documents:
- `docs/TWRP-FEATURE-MATRIX.md`
- `docs/TWRP-HARDWARE-TESTS.md`
- `docs/TRUSTONIC-RECOVERY-INTEGRATION.md`

---

## 1. Short tree audit

| Item | Estado atual (device tree Mint) |
|------|----------------------------------|
| Product | `omni_TokyoPro` / brand TECTOY / model `TECTOY_5029Y` |
| Platform | `mt6765`, bootloader name `MT6762`, arch arm64+arm |
| Kernel | **prebuilt** IvanIsOK/`k62v1` (`prebuilt/kernel`) header v2 |
| DTB / DTBO | `prebuilt/dtb.img`, `prebuilt/dtbo.img` |
| Super | dynamic; 'system vendor product odm' list; not A/B |
| fstab | logics + `md udc` as `/metadata`; FBE flags; real SD/OTG path |
| Crypto flags | `TW_INCLUDE_CRYPTO{,_FBE}`, `FBE_METADATA_DECRYPT`, `TW_USE_FSCRYPT_POLICY=2` |
| USB | `TW_EXCLUDE_DEFAULT_USB_INIT`; init MTK usb/configfs |
| Trustonic | `recovery/root/vendor/` (~6,1 MiB, 54 arquivos) + `init.recovery.trustonic.rc` (**disabled**) |
| Version string | 'TW DEVICE VERSION := TokyoPro-level8-exp' (tree already in L8 state) |
| Exclusions | nano/bash/python/TWRP app/SuperSU off; toolbox on |

Kernel/DTB ** do not change between Levels 5–8 — the differences are ramdisk/flags/fstab/blobs.

---

## 2. Comparativo Levels 5–8

| Criteria | L5 | L6 | L7 | L8 |
|----------|----|----|----|----|
| Artefato | milestone | experimental **instalado** | experimental | experimental |
| Boot UI/touch/ADB | ** Confirmed** | ** Confirmed** | Not tested on device | Not tested on device |
| fstab FBE + SD/OTG paths | Partial/legacy | **OK** | = L6 + comments | = L7 |
| Flags BoardConfig FBE | minimum | **OK** | = L6 | = L6 |
| Diag `tokyopro_diag.sh` | no | no | sim | sim |
| Blobs Trustonic stock | no | no | no | **empacotados, disabled** |
| Decrypt userdata | failed (without stack + bad date) | failed (Flags OK, without TEE HAL) | n/a | ** Unproven** |
| Risk of regression IU | baixo (baseline) | low (in production) | baixo | medium (HIDL libs) |
| Papel | emergency rollback | **recovery operacional atual** | ponte diag | candidata crypto |

### Choice of the basis for the definitive version

* * Do not choose L8 just because he is the youngest. **

| Papel | Escolha | Motivo |
|-------|---------|--------|
| Baseline de estabilidade comprovada | **Level 6** | Unique beyond L5 with hardware validated runtime; fstab/SD/OTG/FBE correct flags |
| Emergency Rollback | **Level 5** | Milestone frozen, hash stable |
| Trustonic payload | **Level 8 (seletiva)** | Single stock packaged; not yet ** validated in device |
| Level 7 | Absorvido | Diag + docs; no structural gain beyond L6 |

* *Technical strategy:**building the series **Level 9 / stable-candidate** as:

> **Level 6 (proven behavior) + payload Trustonic Level 8 (minimum, opt-in) + post-stock-restore alignment**

That is: the current *device tree* (already L8) is the starting code, but the *promotion criteria* is “not regress L6” and only then “enable real crypt”.

---

## 3. Technical strategy (before major changes)

### Principles

1. **Confiabilidade > features.** Nada entra no “final” sem estado na matriz.
2. **Compatibilidade com stock `v4FBP-0`.** Fingerprint, FBE, Trustonic e dynamic partitions reais.
3. ** Legitimate decrypt** via Keymaster/TEE — no bypass.
4. **L6 remains installed** until explicit flash authorization.
5. Previous artifacts**untouched**; each build with version/data/SHA/changelog.

### Fases

#### Phase A — Documentation and alignment DT
- ~~Matriz + planos de teste~~
- ~~fstab comments vs stock v4FBP-0~~
- ~ ~TEE/Keymaster stock inventory~

#### Fase B — Build Mint “L9-prep” **sem flash**
- ~~Compilado 2026-12-11~~ — `twrp-TokyoPro-LEVEL9-prep.img` / SHA `5531b619…d65f`
- Kernel prebuild identical; Trustonic disabled; L5–L8 preserved
- Report: 'docs/LEVEL9-PREP-STATUS. md`

#### Phase C — Validation L9-prep *(made 2026-12-11)*
1. ~~Flash recovery L9-prep~~ OK  
2. ~~Smoke paridade L6~~ OK  
3. ~~TEE daemon opt-in~~ partial (`mcDriverDaemon` OK; HALs fail)
4. ~~FBE decrypt without wipe~ ** Failed** (Keymaster)
5. Rollback L6: **not necessary**

#### Fase D — Level 9.1 *(build pronta, sem flash)*
- SHA `18c21881...f17d` — validation: `docs/LEVEL9.1-Final-VALIDATION. md`

#### Fase D2 — Level 9.2 *(build pronta, sem flash)*
- Artefato: `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
  SHA `6975c5cf…76d1` — `docs/LEVEL9.2-STATUS.md`
- VINTF KM 4.0 + interfaces init + start `on fs` (without `keymaster ver` forced)
- Next: authorized flash → confirm discovery + HAL + RPMB RO + fscrypt

#### Fase E — Congelar “TWRP Final / stable”
- Matrix: decrypt + critical backup in ** Confirmed**
- Milestone em `builds/milestones/`

---

## 4. Priorities (user order)

1. Reliability (do not regress L6)
2. Compatibilidade stock `v4FBP-0`
3. Legitimate FBE decrypt (Trustonic)
4. Backup / restore
5. ADB / MTP
6. MicroSD / OTG
7. ZIP / imagens / GSI-aware
8. Custom ROM Preparation (fastbootd, dynamic, conscious AVB)

---

## 5. What to do now

- Flash of L7/L8/L9 without authorization
- Wipe / format / erase userdata
- Aggressive auto-start of all Android services on recovery
- Descartar L5–L8
- Declarar MicroSD/OTG/decrypt como OK sem teste real

---

## 6. Next concrete step

**Waits for explicit flash authorization** from L9-prep.

Meanwhile: MicroSD/OTG with media (in L6) and diff HIDL runtime can advance without changing recovery.

---

## 7. Riscos

| Risco | Mitigation |
|-------|-----------|
| UI return when pulling Trustonic libs | Services disabled; L6-parity smoke before start |
| HIDL/framework missing no ramdisk | Compare NEEDED ELF vs libs TWRP; minimal packaging |
| FBE policy mismatch stock vs TWRP | Validate against userdata**new**post-restore (stock keys) |
| BCB `boot-fastboot` / recovery loop | Already documented in restore; care for ‘reboot fastboot’ |
| Estouro 32 MiB | maintain exclusions; Selective Trustonic |
