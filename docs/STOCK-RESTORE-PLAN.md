# Stock restoration plan — TECTOY ON

**Status:****EXECUTED** in 2026-12-11 — Android stock `v4FBP-0` bootable.  
**Report:**`docs/STOCK-RESTORE-EXECUTION. md`  
**Pacote Mint:** `~/firmware/5029Y-GB7TBRF2_4FBPTYP0`  
**Scatter:** `MT6765_Android_scatter.txt` / `K4FBP0P0CX00.sca`  
**Platform:** MT6765 / `k62v1 64 bsp` / dynamic / **no A/B**

## Ferramentas candidatas

| Ferramenta | Uso | Nota |
|---|---|---|
| mtkclient (Mint) | Selective writing | Preferable; dumps already made with it |
| fastboot / fastbootd | Partitions displayed by LK | Logical via fastbootd when in userspace |
| SP Flash Tool + scatter | Download mode | **Evitar Format All / Firmware Upgrade** |
| Mobile Upgrade S / Gotu2 | OEM assistida | Menos controle |

## Physics vs logic

- Physical partitions in the scatter: `preloader`, `lk`/`lk2`, `boot`/`boot2`, `recovery`/`recovery2`, `dtbo`, `tee*`, `vbmeta*`, `super` (+ header), modem/`md1img`, SCP/SSPM/SPMFW firmware, etc.
- Logics (dynamic / super): `system`, `vendor`, `product`, `odm`, (`oem` according to TCL layout).
- **No** assume that all `.img` of the package should go via SPFT “Download only” without mapping the method.

### Favorite strategy (when authorised)

1. Preferir **fastbootd** para logicals (`system`/`vendor`/`product`/`odm`/`oem`) **ou** montar `super.img` com `lpunpack`/`lpmake` a partir das sparse + `superheader`.
2. Critical physics of OS: 'boot', 'dtbo', 'vbmeta', 'tee', 'md1img' (+ coprocessors if necessary).
3. Keep TWRP (L5/L6) in `recovery` until validation Android stock boot.

## Restore (when authorised)

| Partition | File | Motivo |
|---|---|---|
| vendor | `vendor.img` | FS/HALs/Trustonic |
| system | `system.img` | Remover GSI; voltar A10 stock |
| odm / product / oem | imgs FOTA | Treble stock alinhado |
| boot (+ boot2 if policy) | 'boot.img' | Kernel/ramdisk stock |
| dtbo | `dtbo.img` | Overlay DT |
| vbmeta* | `vbmeta*.img` | AVB consistent with the set |
| tee | `tee.img` | Trustonic firmware |
| md1img (+ scp/sspm/spmfw) | imgs | Modem / firmwares MTK |

## DO NOT touch (conservative strategy — **confirmed**)

| Partition | Motivo |
|---|---|
| nvram / nvdata / nvcfg | IMEI, calibration |
| userdata | User Data |
| metadata / md_udc | FBE metadata |
| preloader / lk / lk2 | BootROM/LK — Bootloader only |
| recovery2 | Emergency |
| efuse / simlock / proinfo / frp / protect* / persist / tctpersist | Risco permanente / OEM |

**Format All: prohibited.**

## AVB / VBMeta

- Unlocked bootloader does not eliminate the need for a set `vbmeta*` aligned to flashed images.
- Partial flash without coherent vbmeta → boot fail / orange state.

## Super / dynamic

- Package brings logical sparse ** and**`superheader. ig` — typical TCL/MTK.
- Before writing: decide ** method A** (logical fastbootd) vs ** method B** (super reassembled).
- Validar tamanhos LP (vendor sparse vs extents no device).

## Conservative sequence (after authorisation only)

1. Final RO backup (mtkclient): GPT, boot*, recovery*, vbmeta*, dtbo, super/logics, nvram*, persist*, methadata.
2. Manter TWRP funcional.
3. Escrever logicals stock: vendor → odm → system → product → (oem).
4. Write boot + dtbo + tee + vbmeta*.
5. **No** userdata/metadata/nvram/preloader/LK/recovery2.
6. Reboot system; se falhar → TWRP/fastboot restore.
7. Only then decide to recover stock vs keep TWRP.

## Compatibilidade das imagens

- Recovery FOTA SHA = dump device → stock recovery intact (not required to record now).
- Vendor/ODM/system/product do FOTA = baseline Trustonic + VINTF A10.
- Userdata stub in package **not** should be used to “restorate data”.

## Authorisation/execution

Selective restoration + userdata wipe/`md udc`/cache authorized and executed in 2026-12-11.  
Detalhes, hashes, comandos e testes: `docs/STOCK-RESTORE-EXECUTION.md`.
