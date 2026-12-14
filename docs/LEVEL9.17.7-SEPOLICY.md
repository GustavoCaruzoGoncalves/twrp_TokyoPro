# Level 9.17.7 — SEPolicy

## Original stroke (9.17.6, living evidence)

```
avc: denied { ioctl } for pid=824 comm="de_hidl_unwrap"
  path="/data/system_ce/0" dev="mmcblk0p50" ioctlcmd=0x6615
  scontext=u:r:recovery:s0 tcontext=u:object_r:system_data_file:s0
  tclass=dir permissive=1
```

`0x6615` = `FS_IOC_GET_ENCRYPTION_POLICY` (ioctl_defines).

Also observed in Keymaster:

```
avc: denied { ioctl } for comm="keymaster@4.0-s"
  path="/dev/mobicore-user") ioctlcmd=0x4d05
  tcontext=u:object_r:device:s0 tclass=chr_file permissive=1
```

## Causa raiz

1. **`permissive recovery;`** em `bootable/recovery/sepolicy/twrp.te` (upstream TWRP).
   Even with ‘setenforce 1’, denials of the ‘recovery’ domain were only audited.
2. **`androidboot.selinux=permissive`** injected by LK (is not in the cmdline of the recovery image).
3. Minimum fscrypt/Trustonic policy**absent** — TWRP depended on permissive for everything in `/date`.

## Correction

| Change | File |
|---------|---------|
| Remover `permissive recovery;` | `bootable/recovery/sepolicy/twrp.te` |
| Allow FBE ioctl + keyring + data + mobicore | `sepolicy/tokyopro_fbe.te` |
| Labels dos helpers HIDL | `sepolicy/file_contexts` |
| `write /sys/fs/selinux/enforce 1` no init | `init.recovery.tokyopro_l9177.rc` |
| `SELINUX_IGNORE_NEVERALLOWS := true` | `BoardConfig.mk' (required to allow writing in `/data` vs neverallow AOSP) |

### Minimum policy (summary)

- `allowxperm recovery data_file_type:dir ioctl { FS_IOC_GET_ENCRYPTION_POLICY … }`
- `allow recovery {recovery,kernel}:key { create write setattr search }`
- `allowxperm recovery device:chr_file ioctl { 0x4d00-0x4dff }`
- `allow recovery data_file_type:{dir,file,lnk_file} create_*_perms`
- binder recovery↔recovery; `mnt_vendor_file`; cache gate

**No** was used `allow***`. Domains `init`/`adbd`/`logd`/... remain permissive (TWRP scope); only `recovery` passed to hanging.

## Host validation (ramdisk 9.17.7)

- `sepolicy.recovery.conf`: **sem** `permissive recovery;`
- Contains `allowxperm recovery data file type:dir ioctl {0x400c6615 ... }`
- Contains `allowxperm recovery device:chr file ioctl {0x4d0-0x4dff }`

## Hardware Validation

| Teste | Result |
|-------|-----------|
| `getenforce` → Hanging after boot 9.17.7 | **NOT TESTED** (sem flash) |
| FBE HIDL sob enforcing | **NOT TESTED** (sem flash) |
| AVC relevantes no fluxo FBE | **NOT TESTED** (sem flash) |

PASS hanging criterion only after authorised flash + 3 cycles.
