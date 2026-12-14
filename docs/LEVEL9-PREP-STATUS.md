# TWRP Level 9-prep — status

* ==References====External links==
**Espelho datado:** `builds/mint-repro/twrp-TokyoPro-20261211-172219-level9-prep.img`  
**SHA-256:** `5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f`  
**Tamanho:** 33 554 432 (32 MiB)  
* ==References====External links==
**Flash:** Authorized and executed 2026-12-11** (recovery only)
**Recovery on the apparatus:** Level 9-prep (`5531b619...d65f`)
**Validation:**`docs/LEVEL9-HARDWARE-VALIDATION. md`

## Objective

Experimental Recovery that**preserves the proven Level 6 stability** and packages Level 8's Trustonic payload**in **opt-in** mode, prepared for TEE/Keymaster tests**after flash authorization.

## Build validations (host)

| Check | Result |
|-------|-----------|
| Tamanho 32 MiB | OK |
| Header v2 / magic ANDROID! | OK |
| Kernel = prebuilt (`e0d40b7c…`) | OK |
| DTB/DTBO presentes no bootimg | OK (`dtb_size=104406`, `recovery_dtbo_size=51614`) |
| Ramdisk gzip + cpio | OK |
| `mcDriverDaemon` no ramdisk | OK |
| Keymaster/gatekeeper/tee/teeregistry bins | OK |
| `init.recovery.trustonic.rc` com 5× `disabled` | OK |
| fstab: `md_udc`, FBE flags L6, SD/OTG paths L6 | OK |
| `ro.twrp.tokyopro.level=9-prep` | OK |
| Levels 5–8 SHA inalterados | OK |

## Diff vs Level 6 (comportamento)

| Item | Level 6 | Level 9-prep |
|------|---------|--------------|
| Kernel / DTB / DTBO | prebuilt | **igual** |
| UI / tema / brilho / offsets | portrait_hdpi, Y=54 | **igual** |
| ADB / USB init MTK | configfs + exclude default USB init | **igual** |
| fstab mount lines | L6 | ** Equal** (only updated reviews vs stock) |
| FBE BoardConfig flags | CRYPTO_FBE + policy 2 | **iguais** |
| MicroSD / OTG sysfs paths | externdevice/mmc1*, mt_usb* | **iguais** |
| Trustonic vendor/ | ausente | ** Present, disabled services** |
| Version string | `…-level6-exp` | `…-level9-prep` |

## Diff vs Level 8

| Item | Level 8 | Level 9-prep |
|------|---------|--------------|
| Trustonic payload | seletivo disabled | **mesmo modelo** |
| fstab comments | legado GSI/vendor quebrado | **alinhado stock v4FBP-0** |
| Identification | level8-exp | level9-prep + prop `ro.twrp.tokyopro.level` |
| Validation device | nunca | still**pending** (without flash) |

## fstab × stock comparison `v4FBP-0`

Stock source: `/seller/etc/fstab.mt6765` (ADB 2026-12-11).

| Assembly | Stock | TWRP L9-prep |
|----------|-------|--------------|
| `/metadata` | `by-name/md_udc` ext4 | **igual** |
| `/data` | f2fs `fileencryption=aes-256-xts` | f2fs `aes-256-xts:aes-256-cts:v2` (**L6**; filenames via prop `aes-256-cts`) |
| system/vendor/product/odm | logical | **igual** |
| MicroSD | `externdevice*` vold | ‘externdevice/mmc host/mmc1*’ (validated L6 path) |
| OTG | (vold USB) | `mt_usb/musb-hdrc*` |

Decision: **not** change the string FBE L6 in this prep — changes only with evidence of decrypt.

## Trustonic Inventory (no ramdisk)

### Init services (`init.recovery.trust.rc`) — all 'disabled'

| Service name | Binary |
|--------------|---------|
| `mobicore` | `/vendor/bin/mcDriverDaemon` (+ TAs `-r` subset) |
| `trustonic_keymaster` | `/vendor/bin/hw/android.hardware.keymaster@4.0-service.trustonic` |
| `trustonic_gatekeeper` | `/vendor/bin/hw/android.hardware.gatekeeper@1.0-service` |
| `trustonic_tee` | `/vendor/bin/hw/vendor.trustonic.tee@1.0-service` |
| `trustonic_teeregistry` | `/vendor/bin/hw/vendor.trustonic.teeregistry@1.0-service` |

Also packaged (not self-start dedicated in this rc):
`vendor.mediatek.hardware.keymaster_attestation@1.1-service`, `kmsetkey_ca`.

### Vendor libraries (selection)

- `libMcClient.so`, `libTEECommon.so`
- `libkeymaster4.so` / support
- `kmsetkey.trustonic.so`, `libMcGatekeeper.so`
- `vendor.trustonic.tee@1.0.so`, `teeregistry@1.0.so`, `tee.tui@1.0.so`
- `app/mcRegistry/` — TAs presentes no stock (subset; sem widevine/fp extras ausentes)

### Dependencies NEEDED (summary)

- **mcDriverDaemon:**bionic/`liblog`/`libc++` → expected from the ramdisk TWRP.
- **keymaster Trustonic:** `android.hardware.keymaster@4.0.so` + HIDL/`libhidlbase` + `libMcClient` + `libkeymaster4` (the latter **SHIPPED** on the vendor).
- ** tee/teeregistry:** HIDL memory/allocator +binder — must come from the TWRP system; ** to be confirmed in runtime**.

Presence of blobs **** functional decrypt.

## Startup sequence TEE/Keymaster (authorized post-flash)

```text
1. Boot Vol+ → confirm IU L9 (no regression vs L6)
2. adb shell ls -l /dev/mobicore /dev/mobicore-user
3. adb shell setprop ctl.start mobicore
4. adb shell setprop ctl.start trustonic_tee
5. adb shell setprop ctl.start trustonic_teeregistry
6. adb shell setprop ctl.start trustonic_keymaster
7. (opcional) setprop ctl.start trustonic_gatekeeper
8. Verificar logs / keymaster_ver; tentar Mount Data SEM aceitar format
```

If UI/ADB regress: immediate rollback to L6.

## Test instructions (when authorised)

View checklist in `docs/TWRP-HARDWARE-TESTS.md' Environment C + above sequence.
**No**wipe/format userdata in these tests.

## Rollback

```bash
# LK fastboot (is-userspace: no), serial EYDYTOAQAYLROBWO confirmed:
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-20261211-131523-level6-exp.img
# SHA L6: 7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f
# DO NOT flash recovery2
```

Alternativa: milestone L5 `358e80f1…d2f18`.

## Pendencies (post-validation device)

- [x] Flash L9-prep + smoke paridade L6
- [x] mcDriverDaemon sobe (exec direta; ctl.start bloqueado SELinux)
- [ ] Keymaster HAL Trustonic (ABI + libs)
- [ ] libhidlmemory / tee HIDL
- [ ] FBE decrypt (keymaster_ver ainda vazio)
- [ ] SELinux file_contexts para ctl.start
- [ ] RPMB session errors
- [ ] MicroSD / OTG with physical media
