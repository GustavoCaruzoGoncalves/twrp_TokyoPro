# Level 9.17.7 — SEPolicy

## AVC original (9.17.6, evidência viva)

```
avc: denied { ioctl } for pid=824 comm="de_hidl_unwrap"
  path="/data/system_ce/0" dev="mmcblk0p50" ioctlcmd=0x6615
  scontext=u:r:recovery:s0 tcontext=u:object_r:system_data_file:s0
  tclass=dir permissive=1
```

`0x6615` = `FS_IOC_GET_ENCRYPTION_POLICY` (ioctl_defines).

Também observado no Keymaster:

```
avc: denied { ioctl } for comm="keymaster@4.0-s"
  path="/dev/mobicore-user") ioctlcmd=0x4d05
  tcontext=u:object_r:device:s0 tclass=chr_file permissive=1
```

## Causa raiz

1. **`permissive recovery;`** em `bootable/recovery/sepolicy/twrp.te` (upstream TWRP).
   Mesmo com `setenforce 1`, denials do domínio `recovery` eram apenas auditadas.
2. **`androidboot.selinux=permissive`** injetado pelo LK (não está no cmdline da imagem recovery).
3. Política mínima de fscrypt/Trustonic **ausente** — TWRP dependia do permissive para tudo em `/data`.

## Correção

| Mudança | Arquivo |
|---------|---------|
| Remover `permissive recovery;` | `bootable/recovery/sepolicy/twrp.te` |
| Allow FBE ioctl + keyring + data + mobicore | `sepolicy/tokyopro_fbe.te` |
| Labels dos helpers HIDL | `sepolicy/file_contexts` |
| `write /sys/fs/selinux/enforce 1` no init | `init.recovery.tokyopro_l9177.rc` |
| `SELINUX_IGNORE_NEVERALLOWS := true` | `BoardConfig.mk` (necessário para allow write em `/data` vs neverallow AOSP) |

### Política mínima (resumo)

- `allowxperm recovery data_file_type:dir ioctl { FS_IOC_GET_ENCRYPTION_POLICY … }`
- `allow recovery {recovery,kernel}:key { create write setattr search }`
- `allowxperm recovery device:chr_file ioctl { 0x4d00-0x4dff }`
- `allow recovery data_file_type:{dir,file,lnk_file} create_*_perms`
- binder recovery↔recovery; `mnt_vendor_file`; cache gate

**Não** foi usado `allow * * *`. Domínios `init`/`adbd`/`logd`/… permanecem permissive (escopo TWRP); apenas `recovery` passou a enforcing.

## Validação host (ramdisk 9.17.7)

- `sepolicy.recovery.conf`: **sem** `permissive recovery;`
- Contém `allowxperm recovery data_file_type:dir ioctl { 0x400c6615 … }`
- Contém `allowxperm recovery device:chr_file ioctl { 0x4d00-0x4dff }`

## Validação hardware

| Teste | Resultado |
|-------|-----------|
| `getenforce` → Enforcing após boot 9.17.7 | **NOT TESTED** (sem flash) |
| FBE HIDL sob enforcing | **NOT TESTED** (sem flash) |
| AVC relevantes no fluxo FBE | **NOT TESTED** (sem flash) |

Critério PASS enforcing só após flash autorizado + 3 ciclos.
