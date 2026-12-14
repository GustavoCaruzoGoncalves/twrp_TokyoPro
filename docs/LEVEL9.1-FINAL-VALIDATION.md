# Level 9.1 — Final technical validation (pre-installation)

**Date:** 2026-12-11 (~17:45 America/Sao_Paulo)  
** Scope:** artifact audit + evidence of overlay runtime + stock v4FBP-0 (RO)
**Flash / wipe / format / RPMB write:** **not executed**
**Recovery installed on the device:** continues Level 9-prep (`5531b619...d65f`)
**Logs:** `logs/level9.1-final-validation-20261211/` · overlay `logs/level9.1-prep-20261211/` · FBE L9 `logs/level9-flash-20261211/11-fbe-attempt.txt`

---

## Verdict (installation decision)

**L9.1 corrects Trustonic linker/ABI block and is superior to L9-prep for bring-up TEE/KM.**
* *Not yet unlocks FBE:**The first failure of the TWRP stream is `keymaster ver=''`` by **the absence of VINTF Keymaster in the mounted ramdisk/winder**, before any useful cryptographic operation. In parallel, the TEE/RPMB session fails with `mcp cmd ... res 4` / ERROR -16 after the Keymaster TA load.

* *Recommendation:
- * * Do not replace L9-prep as recovery “final”** just for decrypt.
- **Authorize flash L9.1** only if the objective is to validate HALs/opt-in in the official ramdisk (smoke L6 + `tokyopro.trustonic.start`).
- **Level 9.2** must be the candidate to replace L9-prep for FBE (VINTF/`keymaster ver` + retest RPMB).

---

## 1. Auditoria do artefato

| Check | Result |
|-------|-----------|
| Path | `builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img` |
| SHA-256 recalculado | `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d` |
| SHA esperado | **Match** |
| Tamanho | 33 554 432 (32 MiB) |
| Formato | Android bootimg, page 2048, cmdline MTK eng |
| Version runtime (string) | `3.7.1_12-TokyoPro-level9.1-exp` |
| Prop | `ro.twrp.tokyopro.level=9.1-exp` |
| Kernel SHA-256 | `e0d40b7c...ad9f` — **identical** to Level 9-prep |
| Ramdisk SHA | L9.1 `e0ba82e2…c4cf` ≠ L9 `04441da0…43aa` (esperado) |

### Levels 5–9 preserved

| Level | SHA-256 |
|-------|---------|
| 5 | `358e80f1bbf8a214df0f78c68c6890188266e666827e074122dd799cdd3d2f18` |
| 6 | `7f5be0583df8e27aa53a56770ba09991f39351eac2d904c2f751a0a42707ee7f` |
| 7 | `578be3c5073c610d359ad7e0d1919226c65eec692154edfb2010809e95cc41f2` |
| 8 | `56f58bc918e3708a5fc3265f6b65ea89783f7ae14d6afa94e156abfb726f34af` |
| 9-prep | `5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f` |
| 9.1-exp | `18c21881b122cf75eae7c60ca340adf80d2c57fb6b9de2af00b65e5d8bacf17d` |

### Diff ramdisk vs Level 9-prep

**Adicionados (11):**  
`libhidlmemory.so`, `android.hidl.memory@1.0(.token)`, `android.hidl.allocator@1.0`, `hw/android.hidl.memory@1.0-impl`, `libhidlallocatorutils`, `android.hidl.allocator@1.0-service`, `tokyopro_trustonic_start.sh`, `vendor/lib64/{libpuresoftkeymasterdevice,libkeymaster_portable,libkeymaster_messages}.so`

**Removed:** None

**Alterados (relevantes):** `init.recovery.trustonic.rc`, `file_contexts.bin` / `vendor_file_contexts`, `prop.default`, `system/lib64` PureSoft/portable/messages (ABI stock), `recovery`/`twrp` (version string)

### HIDL

Todos presentes no ramdisk L9.1; NEEDED resolvem contra libs TWRP existentes (`libhidlbase`, `libhidltransport`, `libhwbinder`). SHA `libhidlmemory` = stock `c9f10a8a…3097`.

### Keymaster ABI

| Lib | Critical Symbol | Estado |
|-----|-----------------|--------|
| `vendor/lib64/libkeymaster4.so` (stock) | **U** `PureSoftKeymasterContextC1Ev` | Inalterado vs L9 |
| L9 `system/.../libpuresoft…` | Only actor `(KmVersion, level)` | **Incompatible** |
| L9.1 `…/libpuresoft…` (VNDK-29) | **T** `PureSoftKeymasterContextC1Ev` | **Compatible** |
| L9.1 `libkeymaster_portable` | **T** `AndroidKeymaster(Context*, ulong)` | **Compatible** |

### Init / permissions / SELinux

- Trustonic + `hidl memory l91` + starter: **disabled**, `seclabel u:r:recovery:s0`
- Opt-in: `setprop tokyopro.trustonic.start 1` → `tokyopro_trustonic_start.sh`
- Bins mode `755'
- `file contexts` no image: paths Trustonic → `u:object r:system file:s0` (not `rootfs`; OEM types `mobicode exec` avoided)
- `ctl.start` can still fail without type transition — script is the supported path

### Lacuna VINTF (critical for TWRP decrypt)

Ramdisk L9.1 `vendor/etc/vintf/manifest/` contains **only** `android.hardware.health@2.1.xml`.
**No** there is fragment/`manifest.xml` with `android.hardware.keymaster@4.0`.

Stock `v4FBP-0` declara explicitamente:

```xml
<hal format="hidl">
  <name>android.hardware.keymaster</name>
  <transport>hwbinder</transport>
  <version>4.0</version>
  <interface><name>IKeymasterDevice</name><instance>default</instance></interface>
  <fqname>@4.0::IKeymasterDevice/default</fqname>
</hal>
```

(also gatekeeper 1.0, `vendor. trustonic.tee` /`teeregistry`)

---

## 2. Trustonic Validation (overlay runtime + stock)

Source: overlay libs L9.1 on ramdisk L9-prep (`logs/level9. 1-prep-2026121/`), **no duplicate services beyond the single sequence; Android stock for interface reference.

| Service | Processo | Linker | Evidence beyond PID | Estado |
|---------|----------|--------|------------------------|--------|
| Allocator (`android.hidl.allocator@1.0`) | Sobe | OK | `binder_ioctl`; stock: `init.svc.hidl_memory=running`, `lshal` `IAllocator/ashmem` | **HIDL dependency function**(recovery: hwservice record not audited with `lshal` — missing binary) |
| Mobicore | Sobe | OK | TAs no dmesg; futex wait | **Partial / OK daemon** |
| Trustonic TEE | Sobe | OK (after hydlmemory) | `binder_ioctl`; stock `ITee/default` | * * OK process; HAL recovery not confirmed via lshal** |
| TEE Registry | Sobe | OK | idem; stock `ITeeRegistry/default` | **OK process; unconfirmed HAL recovery** |
| Keymaster Trustonic | Sobe | OK (after ABI) | dmesg **`teeKeyMaster4-package-4.0.2`**, API 4; em seguida **RPMB res 4**; stock `IKeymasterDevice/default` + processo KM | **TA load OK; TEE/RPMB operation failed; TWRP does not consume HAL (`keymaster ver` empty)** |
| Gatekeeper | Sobe | OK | `binder_ioctl`; stock `IGatekeeper/default` + `gatekeeperd` | **OK process; paper on FBE unproven volume** |

* *Trustonic conclusion:** integration **packing/link/TA** is functional in L9.1. Integration ** Point the tip with TWRP crypto + RPMB** ** No.

---

## 3. Diagnosis FBE — First Failure

Fluxo TWRP (`partitionmanager.cpp` → `Process_Keymaster_Version`):

1. Reads version of `android.hardware. keymaster` via **VINTF in `/windor`**
2. Se vazio → prop `keymaster_ver`  
3. Se vazio → tenta manifest do **ramdisk**  
4. Log: `Using keymaster version '' for decryption`  
5. `fscrypt_initialize_systemwide_keys returned fail` (×3)  
6. UI decrypt; `ro.crypto.state=encrypted`; nomes FBE cifrados em `/data/system`

Evidence L9 (`11-fbe-attempt.txt`):

```
I:Separate manifest doesn't exist for 'android.hardware.keymaster'
I:Keymaster_Ver::Unable to find vendor manifest on the device, and no default value set. Checking the ramdisk manifest
I:Keymaster_Ver::Using keymaster version '' for decryption
fscrypt_initialize_systemwide_keys returned fail
```

**First failed operation (root cause on the TWRP path):**
discovery of the Keymaster version / service selection (`keymaster ver` remains empty) by **manifest VINTF absent** in the recovery vendor and in the ramdisk — **not** is still the so-called fscrypt itself.

**Bloqueio seguinte (mesmo com HAL up via overlay):**  
after load of the Keymaster TA, `mcp cmd: open session: res 4` / ERROR -16 (RPMB/TEE session) — prevents KM operations that depend on safe session.

** No** there was bypass, format, wipe or key regeneration.

Userdata: FS f2fs can mount “busy/mounted”, but user content remains **cifred** (lists with FBE names).

---

## 4. RPMB Diagnosis (read only)

| Item | Achado |
|------|--------|
| ♪ We ♪ | `/dev/block/mmcblk0rpmb`, `/dev/rpmb0` (recovery e stock) |
| Stock labels | `rpmb_block_device` / `teei_rpmb_device` |
| Writing / provisioning | ** Not accomplished** |
| Sintoma | `Trustonic TEE: ERROR -16 mcp_cmd: open session: res 4` |
| Contexto kernel | thread `rpmb_open`; `rpmb_gp_open_session … mc_open_session failed, result(6)` |
| Timing | It also occurs before** daemon (waits “daemon not connected”); **after** KM TA load (res 4 in keymaster process) |
| Interpretation | MobiCore/RPMB Session ** No** correctly establishes in recovery; distinct from Android stock where KM HAL is up (`lshal` + Trustonic process) |

Hypothesis for L9.2 (RO): timing daemon vs `rpmb open`, permissions/context of `/dev/rpmb0`, paths `mcRegistry`/`persist`, difference of policy — **without** written in RPMB.

---

## 5. Differences vs Level 9-prep

| Aspecto | L9-prep | L9.1-exp |
|---------|---------|----------|
| Kernel | prebuilt `e0d40b7c…` | **igual** |
| HIDL memory/allocator | absent → tee/teeregistry do not link | **presente** |
| PureSoft / portable ABI | TWRP soft (ctor novo) | **stock VNDK-29** |
| KM Trustonic | do not link | linka; TA carrega (overlay) |
| Start Trustonic | ‘ctl.start’ fragile | + `tokyopro.trustonic.start` |
| VINTF keymaster | ausente | **ainda ausente** |
| `keymaster_ver` / FBE | falha | **ainda falha** (mesma 1ª causa) |
| RPMB res 4 | sim | Yes (overlay evidence) |
| Paridade UI L6 | mantida | expected (no change fstab/IU) |

---

## 6. Level Pendings 9.2

1. **Minimum VINTF**in ramdisk: fragment `android.hardware.keymaster@4.0` (+ gatekeeper/trustonic if needed) ** 'keymaster ver=4.0` / 'TW FORCE KEYMASTER VER' aligned to the stock.
2. Ensure that TWRP **start** the KM Trustonic service**before** from `fscrypt initiate systemwide keys` (order boot vs opt-in).
3. Confirm hwservice (`IKeymasterDevice/default`) record in recovery (bring 'lshal` or probe Binder).
4. Diagnosis RPMB RO (`res 4` / result 6) vs stock.
5. Retest FBE **no wipe** after 1–4.
6. MicroSD/OTG with media.
7. SELinux: type_transition opcional se quiser `ctl.start` nativo.

---

## 7. Procedure if allowed to flash L9.1 (not executed)

```bash
# Pre-checks + recovery only, LK fastboot:
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9.1-exp.img
# Rollback:
fastboot -s EYDYTOAQAYLROBWO flash recovery \
  builds/experimental/twrp-TokyoPro-LEVEL9-prep.img
# SHA L9: 5531b6198501fde257bc7dee8b2a3ea8652799c7a0b40a1ef359f66cc9b8d65f
```

Post-boot: smoke L6 → `setprop tokyopro. trustonic.start 1` → inspect `keymaster ver` / recovery.log / dmesg RPMB → Mount Data ** without** accept format.

---

## Executive summary

| Pergunta | Resposta |
|----------|----------|
| Integrity artifact? | **Yes** (SHA/size/version/kernel) |
| Trustonic “funcional”? | **Partial:**link+daemon+TA yes; HAL consumed by TWRP + RPMB**no** |
| FBE desbloqueado? | ** No** — 1st failure: VINTF/`keymaster ver='` → fscrypt keys fail |
| Substituir L9-prep agora? | * ==References====External links== Prefer **L9.2** for definitive replacement |
