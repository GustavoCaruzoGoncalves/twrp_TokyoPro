# Level 9.15 — Next steps (flash = separate auth)

## This step does NOT flash

The recovery on the device continues **L9.12**. Image L9.15 is only experimental in the host.

## Hardware testing procedure (after flash authorization)

Attention: Android stock restores recovery via `init.svc.flash recovery`.
** No** boot Android stock between TWRP flash and boot.

1. With Android stock still accessible: `adb reboot bootloader`
2. Confirm LK fastboot (`is-userspace: no`) and serial
3. `fastboot flash recovery builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img`
4. Readback / SHA of recovery partition
5. **`fastboot reboot-recovery`**(hyphen; works on this LK)
6. ** No** use 'fastboot rebound'
7. ** No** `fastboot reboot' for Android

### Smoke esperado

- `ro.twrp.tokyopro.level=9.15-exp`
- `tokyopro.persist.rw=1` **antes**/junto do bootstrap (log `tokyopro_ctl`)
- `tokyopro.tee.bootstrap_authorized=1`
- `init.svc.mobicore=running` sem format fail por RO
- Sem HALTED precoce por persist RO
- `tee.swd` /`tee.km` only 1 with real evidence

## Candidatos L9.16+

- Hardware Runtime SWD/KM Validation
- Observe if Secure World completes Mounting/format with RW from the beginning
- Never restore Store from host without explicit auth
