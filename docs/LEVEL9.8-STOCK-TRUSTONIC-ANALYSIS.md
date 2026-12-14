# Level 9.8 — Trustonic no Android stock

**Firmware:** `TECTOY/TECTOY_5029Y/TokyoPro:10/QP1A.190711.020/v4FBP-0:user/release-keys`  
**Serial:** EYDYTOAQAYLROBWO  
** Mode:** Android 10 normal (`sys.boot completed=1`)
**Note:**build `user` — without `adb root`; persist/`mcRegistry` inaccessible to shell.

## Trustonic opera de verdade?

**Yes**, with evidence beyond `ps`:

| Evidence | Result |
|-----------|-----------|
| `init.svc.mobicore` / `tee-1-0` / `teeregistry-1-0` | running |
| Processos system | mcDriverDaemon, KM4 Trustonic, tee, teeregistry, GK |
| `lshal` | `android.hardware.keymaster@4.0::IKeymasterDevice/default` registado |
| `lshal` | `vendor.trustonic.tee@1.0::ITee/default`, teeregistry |
| vold | **Using Kinibi Keymaster4 from Trustonic for encryption** (`TRUSTED_ENVIRONMENT`) |

Conclusion: TEE + HAL Keymaster usable session for FBE in stock.

## Persist stock

```
/dev/block/mmcblk0p22 on /mnt/vendor/persist type ext4 (rw,seclabel,nosuid,nodev,noatime,...)
```

TWRP L9.6 contrast: same partition/dot, but **`ro`**.

## Daemon cmdline (stock)

`--P1 /mnt/vendor/persist/mcRegistry` + **-r** lista completa do `trustonic.rc` stock (inclui 0514, 020b, 030c, 0706, widevine, 0609, 9073…).  
TWRP L9.6 uses different subset (0715/0717 instead of several stock).

## Limitation

No root: no hash live from `Store 1. tf` in stock; attempt to recover stock (without ADB) aborted RO reading. Reference hashes continue the RO inspection in TWRP L9.5/9.6.
