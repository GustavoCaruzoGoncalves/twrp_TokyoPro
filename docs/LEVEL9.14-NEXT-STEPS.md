# Level 9.14 — Next steps

## Operational (already valid)

1. Flash TWRP only in **LK** (`is-userspace: no`).
2. Enter with **`fastboot reboot-recovery`** (hyphen).
3. **Never**boot Android with TWRP only in `recovery` (stock `flash recovery` restors).

## RW test technical block

Auto-start Trustonic in RO occurs ** before the ADB. Remount RW on the race is late.

## Proposal L9.15 (requires code auth + build)

No flash from other partitions; minimum options:

1. * *No** self-initiate Trustonic; only via `setprop tokyopro. trustonic.start=1` after manual RW remount; ** or **
2. Prop `tokyopro.persist.allow rw=1` (only with auth) → mount RW in the gate before bootstrap.

Next: Repeat observation Mounting/Formatting/HALTED/KM4.

## Out of scope until auth

- Gravar `recovery2`  
- Desativar `flash_recovery` no system/vendor  
- Manual RPMB Writing
