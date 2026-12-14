# Level 9.15 — Deferred start

## Sequence

```
TWRP boot
 → on fs / on post-fs
 → tokyopro_tee_controller (oneshot, idempotente)
 → resolve /dev/block/by-name/persist → mmcblk0p22
 → umunt tmpfs/RO/wrong if necessary
 → mount ext4 RW @ /mnt/vendor/persist
 → prova /proc/mounts + mountinfo + touch probe
 → Store_1.tf + authtokcont (tamanho/magic SFS4 diag)
 → setprop bootstrap_authorized=1 (+ persist.rw/ready/…)
 → start hidl_memory → mobicore → tee → teeregistry → KM → GK
 → tee.daemon=1 se mobicore running; tee.swd=0; tee.km=0
```

## Controlador

**Script:** `recovery/root/system/bin/tokyopro_tee_controller.sh`  
**Service:** `tokyopro tee controller` (disabled + oneshot; started only by `on fs`/`on post-fs`)

### Impotence

- Se `tokyopro.trustonic.bootstrapped=1` **e** `bootstrap_authorized=1` → exit 0
- Se `tokyopro.ctl.busy=1` → exit 0 (reentrada)
- Services already running are not re-started

### What DOES NOT

- Does not use ‘sleep’ long as synchronisation of TEE readinss
- Not dependent on ADB / manual intervention
- No format persist / no `mcRegistry store` / does not write RPMB
- Does not change `-r' or daemon arguments
- Do not declare `tee.swd` /`tee.km` without Runtime evidence

## Ordem stock-like

Allocator HIDL → `mcDriverDaemon -r` → tee@1.1 → teeregistry → keymaster@4.0 → gatekeeper@1.0

Short poll of `init.svc.*` (0,1s × 50) just to observe state of service — not “magic wait” of Secure World.
