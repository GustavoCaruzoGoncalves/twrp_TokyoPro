# REFERENCE REPOSITORY ANALYSIS

**Reference:** [IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-](https://github.com/IvanIsOK/Alcatel3L-TokyoPro-5029y-TWRP-)  
**Observed license:** Apache-2.0 (SebaUbuntu generator + Ivan Meštrović)  
**Analysis date:** 2026-12-14 (local shallow clone; no automatic code merge)  
**Our project:** `GustavoCaruzoGoncalves/twrp_TokyoPro` — TECTOY ON TokyoPro 5029Y / TWRP 9.18.x

---

## 1. What the reference project is

A classic SebaUbuntu-generated device tree for `k62v1_64_bsp` / Alcatel 3L 2020 (5029Y), product `omni_k62v1_64_bsp`.

README claims: TWRP 3.7.1 boots; touch, ADB, sideload, wipe, ZIP install, F2FS/EXT4 — **MTP NOT TESTED**.

It does not document FBE/Trustonic/MTP exclusive-open, nor the 9.17–9.18 engineering line.

---

## 2. Technical comparison

| Area | IvanIsOK (reference) | Our project (9.18.x) |
|------|----------------------|----------------------|
| Device path | `device/tcl/k62v1_64_bsp` | `device/TCL/TokyoPro` |
| Platform | `mt6762` | `mt6765` (real board) |
| Assert / model | generic 5029 | TokyoPro, 5029Y, TECTOY_5029Y, k62v1_64_bsp |
| Super size | hardcoded ~9 GiB (TODO) | **4789895168 / main 4787798016** (measured) |
| userdata FS (BoardConfig) | `ext4` | **f2fs** (stock) |
| fstab `/data` | f2fs without crypto flags | f2fs + **`encryptable=footer`** aligned to LIVE vendor |
| persist | implicitly RW mountable | **RO** (`fsflags=ro`) — TokyoPro policy |
| PLATFORM_VERSION | **16.1.0** + 2099 anti-rollback hack | **10** aligned to stock v4FBP-0 (Trustonic-safe) |
| TWRP crypto | not highlighted | TW_INCLUDE_CRYPTO/FBE + honest state machine |
| MTP | NOT TESTED | **PASS HW** (9.17.13 + 9.18.1) exclusive-open |
| Trustonic / KM | absent in public tree | Trustonic stack in ramdisk + RO-TEE policy |
| Sideload | README: works | **PASS** TEST-ONLY (9.18.1); production ROM NOT TESTED |
| Docs / evidence | short README | logs + SHA + session reports |

Kernel cmdline / header v2 / offsets / density 320 / portrait_hdpi: **compatible** (same BSP family).

---

## 3. What the reference already solved

1. Bootimg header v2 + prebuilt kernel/dtb/dtbo pattern.  
2. Broad by-name partition list in fstab.  
3. Public proof that TWRP 3.7.1 **boots** on 5029Y/Alcatel 3L.  
4. Sideload/ZIP/wipe reported working (without our hash/rollback rigor).

---

## 4. What we solved differently (and why)

1. **PLATFORM_VERSION=10** — avoids Keymaster/Trustonic contamination (historical failures with fake OS versions).  
2. **Real super/dynamic sizes** — avoids wrong layout.  
3. **Crypto honesty** — do not treat `/data` mount as decrypted FBE.  
4. **Persist RO** — protects Store/Trustonic.  
5. **MTP exclusive-open** — fixes EBUSY on `f_mtp`.  
6. **Validation with stock rollback + PIN** — safety criterion.  
7. Slim tree (exclude nano/python/bash extras) to fit 32 MiB recovery.

---

## 5. What can be reused (with provenance)

| Item | Suggested future action (not automatic) | Provenance |
|------|----------------------------------------|--------------|
| Confirm bootimg offsets / cmdline | Already aligned; keep IvanIsOK/SebaUbuntu citation | Apache-2.0 |
| Sideload “works on 5029Y” experience | Corroborates our TEST-ONLY; does not replace a ROM ZIP | IvanIsOK README |
| Obscure fstab partition list | Audit one-by-one before exposing in UI | reference fstab |
| `TW_EXTRA_LANGUAGES` | Optional if ramdisk fits | reference BoardConfig |

**Do not copy** `PLATFORM_VERSION := 16.1.0` or the TODO ~9 GiB super size.

---

## 6. What does not apply

- Assuming MTP is OK because everything else works (ref: NOT TESTED; ours: validated).  
- Assuming userdata is ext4.  
- Anti-rollback patch 2099 / platform 16.x on our Trustonic baseline.  
- Same product name (`omni_k62v1_64_bsp` vs `omni_TokyoPro`).

---

## 7. How our work can complement the reference

- MTP exclusive-open + reconnect documentation.  
- Persist RO / FBE NOT SUPPORTED policy with evidence.  
- Image SHA manifest and ADB+`dd` + rollback procedure.  
- Warning: Android 17 GSI NOT SUPPORTED on this vendor.

No assumption of collaboration or authorization from the reference maintainers.

---

## 8. Conclusion

Same device family (5029Y / TokyoPro / MT676x), **different bases and priorities**.  
The reference is a useful early port; our tree is an engineering line focused on Trustonic, honest crypto, and HW validation with rollback.

No functional change was made **only** because of this analysis during Git consolidation — documentation and alignment to the already-validated 9.18.1 version.
EOF

