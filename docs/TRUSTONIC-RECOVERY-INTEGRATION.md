# Trustonic Integration in TWRP — TokyoPro

**Atualizado:** 2026-12-11  
* ==References====External links==
* Out of scope: ** bypass, brute force, delete keys, format date “to release”

Relacionados: `docs/trustonic-stock-inventory.md`, `docs/LEVEL8-STATUS.md`, `docs/trustonic-fbe-investigation.md`

---

## 1. Por que agora

Before the rest, userdata was without valid FS and degraded logical vendor — decrypt was impossible to validate.
Hoje:

- Stock 'v4FBP-0' bootable
- Trustonic **funcional no Android** (`mobicore`, `tee-1-0`, `teeregistry-1-0`, `gatekeeperd`)
- Userdata **new**(wipe authorized in restor) → FBE keys created by stock stack
- Level 8 already embute subset Trustonic no ramdisk (**disabled services**)

Ideal scenario for minimal integration and real testing * without** invent crypto.

---

## 2. O que o stock faz (amostra viva 2026-12-11)

| Item | Valor observado |
|------|-----------------|
| `ro.crypto.type` | `file` |
| `ro.crypto.state` | `encrypted` |
| `ro.crypto.volume.filenames_mode` | `aes-256-cts` |
| fstab userdata | `f2fs` + `fileencryption=aes-256-xts` |
| `init.svc.mobicore` | running |
| `init.svc.tee-1-0` | running |
| `init.svc.teeregistry-1-0` | running |
| `init.svc.gatekeeperd` | running |
| `ro.hardware.kmsetkey` (TWRP/prop tree) | `trustonic` |
| HAL Keymaster | Trustonic 4.0 on stock vendor (inventory) |

**Note:** fstab stock **not** writes `:aes-256-cts:v2` explicitly; TWRP L6 uses `aes-256-xts:aes-256-cts:v2` based on props runtime. Align carefully on L9 — validate which policy the userdata**actually uses (`fscrypt` dump / TWRP log).

---

## 3. O que o TWRP tem hoje

### Level 6 (instalado)
- Flags FBE BoardConfig + fstab
- Generic TWRP Tree Soft/keymaster
- Nodes kernel: `/dev/mobicore`, `/dev/mobicore-user` (DTB)
- **Sem** `mcDriverDaemon` / HAL Trustonic no ramdisk
- Historical result: `Keymaster View::Using keymaster version ''` → decrypt fails

### Level 8 (not installed)
Empacotado em `recovery/root/vendor/` (~6 MiB):

- `mcDriverDaemon`
- `android.hardware.keymaster@4.0-service.trustonic`
- `android.hardware.gatekeeper@1.0-service`
- `vendor.trustonic.tee@1.0-service` / `teeregistry`
- `libMcClient.so`, `libTEECommon.so`, `kmsetkey.trustonic.so`, `libMcGatekeeper.so`, keymaster4 libs
- `app/mcRegistry/` (subset de TAs presentes no vendor)
- `init.recovery.trustonic.rc` — **todos `disabled`**

OEM `trustonic.rc` list TAs **absent** on this vendor (DRM/fp/etc.) — L8 carries only existing TAs (`020f`, `0512`, ...). See `LEVEL8-STATUS. md`.

---

## 4. Lacunas (stock Android vs recovery)

| Camada | Stock | TWRP L6 | TWRP L8 |
|--------|-------|---------|---------|
| Kernel mobicore nodes | sim | sim | sim |
| mcDriverDaemon | sim | no | sim (off) |
| Keymaster 4.0 Trustonic | sim | no | sim (off) |
| hwservicemanager / HIDL | complete | Partial TWRP | a validar NEEDED |
| `/data` + `/data/vendor/mcRegistry` | sim | encrypted/unavailable date | dirs created in init; limited persistence |
| `/mnt/vendor/persist/mcRegistry` | persist OEM | may not mount | mkdir no init |
| SELinux | enforcing tipicamente | recovery permissive/`u:r:recovery:s0` | services with seclabel recovery |
| keystore / vold / fscrypt userspace | complete | TWRP crypto | depende de HAL up |

Bibliotecas Trustonic **no ramdisk ≠ decrypt**. Falta cadeia: daemon → TEE → Keymaster HAL → TWRP fscrypt.

---

## 5. Minimum isolated architecture (target)

Do not climb “class core” Android whole.

```
[kernel /dev/mobicore*]
        ↑
[mcDriverDaemon + TAs essenciais]
        ↑
[vendor.trustonic.tee / teeregistry]  (se exigido pelo KM)
        ↑
[android.hardware.keymaster@4.0-service.trustonic]
        ↑
[hwservicemanager + Hydra libs already on TWRP]
        ↑
[TWRP decrypt / fscrypt policy alinhada]
```

Gatekeeper: required to verify lockscreen **If** the TWRP flow asks; can become phase 2 if volume decrypt does not depend on it.

### Activation steps (after authorised flash L8/L9)

1. Boot recovery; ADB; **no**self-start.
2. Confirm nodes: `ls -l /dev/mobicore*`.
3. `setprop ctl.start mobicore` → logcat/`dmesg`; processo vivo.
4. Up hwservicemanager if not yet.
5. `setprop ctl.start trustonic_keymaster` (e tee/registry se KM falhar sem eles).
6. Inspecionar `getprop` / logs TWRP `keymaster_ver`.
7. Tentativa **Mount/Decrypt** userdata — se UI pedir format: **cancelar**.
8. To mount: list `/date` (encrypted names vs plaintext according to policy).

Qualquer crash → `ctl.stop` e restore L6.

---

## 6. Compatibilidade kernel

Recovery kernel = prebuild IvanIsOK/`k62v1` (not bit-a-bit stock boot).
Positive evidence: nodes Trustonic already appear in L5/L6.
Residual risk: ioctls/ABI if `mcDriverDaemon` stock expect different driver version — only runtime L8 will say.

Compare DTB stock boot vs prebuild recovery strings (`mobicore` / `trustonic`) before flash (checklist L9-prep).

---

## 7. Alinhamento FBE com stock

| Source | fileencryption |
|-------|----------------|
| Vendor fstab stock | `aes-256-xts` |
| Prop filenames | `aes-256-cts` |
| TWRP fstab atual | `aes-256-xts:aes-256-cts:v2` |

Plano:
1. On Android: collect current userdata `fileencryption` (if tool available) / first-boot logs.
2. No TWRP L9-prep: manter policy 2 **ou** A/B test de flags em builds separados — **sem** wipe.
3. Document which combination mounts the current stock userdata.

---

## 8. Success criteria (decrypt)

| Level | Criteria |
|-------|----------|
| T0 | mobicore sobe sem matar recovery |
| T1 | keymaster ver reports 4.0 / not empty |
| T2 | TWRP does not request format when opening Data |
| T3 | ‘/date’ mounts; FBE coherent listing |
| T4 | Backup package app or `/data/media` (if applicable) works |

Only T3+ allows marking decrypt as ** Confirmed** in the matrix.

---

## 9. What not to do

- `twrp format data` “para testar crypto”
- Iniciar todos os `vendor/etc/init/*.rc` stock
- Flash de `vendor`/`super` para “consertar” TWRP
- Mix Microtrust (`teei daemon`) — HW is Trustonic
- Declare L8 OK just because ZIP/ramdisk contains `.so'

---

## 10. Level 9-prep — runtime (2026-12-11)

Full report:`docs/LEVEL9-HARDWARE-VALIDATION. md`

| Camada | Result |
|--------|-----------|
| Flash recovery | OK |
| Smoke / paridade L6 | OK |
| `mcDriverDaemon` | OK via exec direta; `ctl.start` falha (label `rootfs`) |
| tee / teeregistry HIDL | **Falha** — falta `libhidlmemory.so` |
| keymaster Trustonic | **Falha** — ABI `PureSoftKeymasterContext` / `libkeymaster4.so` |
| gatekeeper | Process goes up; utility for unproven FBE |
| FBE decrypt | **Falha** — `keymaster_ver=''`, fscrypt keys fail |
| RPMB | Erros `open session res 4` com daemon ativo |

## 11. Level 9.1 (build experimental, 2026-12-11)

Report: `docs/LEVEL9.1-STATUS. md · image `LEVEL9.1-exp.img` (`18c21881...f17d`) ** Not flashed**.

| Item | Estado |
|------|--------|
| `libhidlmemory` + memory/allocator HIDL stock | Empacotado; live link OK |
| PureSoft/portable ABI = VNDK-29/stock | Empacotado; KM Trustonic sobe; TA `teeKeyMaster4` |
| SELinux `file_contexts` → `system_file` | No tree; prefer `setprop tokyopro.trustonic.start 1` |
| RPMB | Errors res 4 / -16 (RO only); pending |
| FBE decrypt | Not yet (retest post-flash) |

## 12. Next actions

1. Flash L9.1 with permission (only 'recovery').
2. `setprop tokyopro.trustonic.start 1` → validar `keymaster_ver` / fscrypt.  
3. Investigating RPMB session.
4. Retestar decrypt **sem** wipe.
