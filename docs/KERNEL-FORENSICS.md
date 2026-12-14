# Kernel Forensics — TECTOY 5029Y / TokyoPro

**Date:** 2026-12-11  
**Policy:** read only; no flash; no wipe.  
**Build stock analisado:** `v4FBP-0` / CUREF `5029Y-GB7TBRF2`  
**Artefatos:** `artifacts/kernel-forensics/`

---

## Veredito (fato comprovado)

The kernel running on the device **is bit-a-bit the same**embedded in the 'boot.img' stock package `~/firmware/5029Y-GB7TBRF2 4FBPTYP0'.

| Campo | Valor |
|---|---|
| Linux version | **4.9.190+** |
| Release / localversion | `+` (CONFIG_LOCALVERSION vazio) |
| Build # | `#1 SMP PREEMPT` |
| Build date | **Mon Dec 12 10:30:53 CST 2022** |
| Builder | `nobody@android-build` |
| Compiler | **Android clang 9.0.3** (LLVM 9.0.3svn; toolchain `5484270` / r353983c) |
| Arch | **aarch64** / `CONFIG_ARM64=y` |
| Plataforma MTK no config | `CONFIG_MTK_PLATFORM="mt6765"` |
| Path de build no Image | `mediatek/k62v1_64_bsp` |
| Branch MediaTek (prop) | `alps-mp-q0.mp1` |
| Release MediaTek/TCT | `alps-mp-q0.mp1-V1_tct.q0mp1.k61v1.64.bsp_P121` |

### Full banner (`/proc/version` = string in `Image` stock)

```
Linux version 4.9.190+ (nobody@android-build) (Android (5484270 based on r353983c) clang version 9.0.3 (...clang 745b3352...) (...llvm 60cf23e5...) (based on LLVM 9.0.3svn)) #1 SMP PREEMPT Mon Dec 12 10:30:53 CST 2022
```

`uname -a` (live):

```
Linux localhost 4.9.190+ #1 SMP PREEMPT Mon Dec 12 10:30:53 CST 2022 aarch64
```

---

## Live × Stock Comparison

| Evidence | Live | Stock `boot.img' | Result |
|---|---|---|---|
| Banner `Linux version 4.9.190+ … Dec 12 10:30:53 CST 2022` | `/proc/version` | embutido em `Image` | **MATCH** |
| clang 9.0.3 / 5484270 | sim | sim | **MATCH** |
| SHA-256 `boot.img` | — | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` | baseline |
| SHA-256 kernel blob (gzip+DTB) | — | `32a8e9052e67bc7853aeff916da7cf8aa01328719612a6bc57aca12e9ce1e205` | baseline |
| SHA-256 `Image` descomprimida | — | `3601e3970b59c771c2a39a17ce5bdc34c523f57b7ff146243579abaa4203353d` | baseline |
| Fingerprint boot | `…/v4FBP-0:user/release-keys` | header os_version 10.0.0 / patch 2022-12 | coerente |

**Conclusion: ** There is no “recovery kernel” or alternative kernel running; restored stock uses the kernel of the analyzed FOTA/firmware package.

---

## Boot image stock

Source: `~/firmware/5029Y-GB7TBRF2 4FBPTYP0/boot.img`
Extraction: `artifacts/kernel-forensics/stock-boot/`

| Campo header v2 | Valor |
|---|---|
| page_size | 2048 |
| kernel_addr | 0x40080000 |
| ramdisk_addr | 0x51b00000 |
| tags_addr / dtb_addr | 0x47880000 |
| kernel_size | 9800629 |
| ramdisk_size | 795241 |
| dtb_size | 104406 |
| os_version | 10.0.0 |
| os_patch_level | 2022-12 |
| cmdline | `bootopt=64S3,32N2,64N2 buildvariant=user` |
| recovery_dtbo | 0 |

Formato do kernel blob: **Image.gz + DTB anexado** (gzip com trailer `d00dfeed`, tamanho DTB 104342) **e** tabela Android DT (`d7b7ab1e`, big-endian) no campo `dtb` do header v2.

---

## `/proc/config.gz` (IKCONFIG)

- `CONFIG IKCONFIG=y` + `CONFIG IKCONFIG PROC=y` → full config available.
- Copy: `artifacts/kernel-forensics/live/config` (~126 KiB).
- Title: `Linux/arm64 4.9.190 Kernel Configuration`.

### Critical Android interfaces

| Option | Estado | Nota |
|---|---|---|
| `CONFIG_ANDROID_BINDER_IPC` | y | devices: `binder,hwbinder,vndbinder` |
| `CONFIG_ANDROID_BINDERFS` | **ausente** | just classic nodes `/dev/binder* ` |
| `CONFIG_ASHMEM` | y | `/dev/ashmem` presente |
| `CONFIG_NAMESPACES` | ** No | user/pid/net ns desligados |
| `CONFIG_CGROUP_PIDS` | ** No | cgroups parciais |
| `CONFIG_CGROUPS` | y | + SCHEDTUNE, BPF, CPUACCT |
| `CONFIG_SECCOMP` / `FILTER` | y | |
| `CONFIG_RANDOMIZE_BASE` | y | KASLR |
| `CONFIG_CC_STACKPROTECTOR_STRONG` | y | |
| `CONFIG_SECURITY_SELINUX` | y | bootparam=1 |
| `CONFIG_FS_ENCRYPTION` | y | + EXT4/F2FS encryption |
| `CONFIG_F2FS_FS` | y | |
| `CONFIG_EXT4_FS` | y | |
| `CONFIG_FUSE_FS` | y | |
| `CONFIG_DM_VERITY` | y | FEC on; `DM_VERITY_AVB` off |
| `CONFIG_MODULES` | y | unload on |

### Hardware / owner in config

| Componente | Evidence |
|---|---|
| GPU | **PowerVR RGX** — `CONFIG_MTK_GPU_VERSION="rgx doma m1.9ED4940716"`; Mali midgard **off** |
| TEE | **Trustonic** 'CONFIG TRUSTONIC TEE SUPPORT=y` version `"410"` |
| PMIC | MT6357 |
| Display | `CONFIG_MTK_FB`, LCM, AAL, PQ |
| Camera ISP | `CONFIG_MTK_CAMERA_ISP`, imgsensor, DPE, FD |
| Connectivity | Connsys; WLAN gen4m (module) |
| DTBO | `CONFIG_MTK_DTBO_FEATURE=y` |
| A/B | ‘CONFIG MTK AB OTA UPDATER’ **off** (not A/B) |

Userspace GPU confirmed: `libIMGegl.so`, `libPVROCL.so`, `libPVRScopeServices.so`, `libmpvr.so`; `ro.hardware. egl=mtk`.

---

## Loaded modules (`/proc/modules`)

| Module | Tamanho (aprox.) | Function |
|---|---:|---|
| `wmt_drv` | 1.2 MiB | Connsys / WMT (base BT/Wi‑Fi/GPS/FM) |
| `wlan_drv_gen4m` | ~1.9 MiB | Wi‑Fi gen4m |
| `wmt_chrdev_wifi` | 28 KiB | chardev Wi‑Fi |
| `bt_drv` | 28 KiB | Bluetooth |
| `gps_drv` | 60 KiB | GPS |
| `fmradio_drv` | 184 KiB | FM |
| `fpsgo` | 792 KiB | FPSGO (perf/sched MTK) |

Too many drivers (display, touch, CCCI modem, Trustonic, PowerVR, etc.) are **build-in** on `Image`, not as `.ko` listed.

---

## Device tree

### Boot DTB (header v2)

- Tabela ADT big-endian, 1 entrada, payload 104342 bytes (= trailer do Image.gz).
- Compatible SoC: `mediatek,MT6765` and nodes `mediatek,mt6765-*` (pinctrl, USB20, sdcard, gpufreq, consy, etc.).
- Chosen cmdline no DTB inclui `androidboot.hardware=mt6765`.

### DTBO stock

- SHA-256 file: `ce6740d3b08f9598710c82345808d57229cc5f5f9d4bcc91cd22cdee39a5810`
- ADT BE: 1 overlay, size 51550, page 2048.
- Extracted: `artifacts/kernel-forensics/stock-boot/dtbo entry0. dtb`

### Runtime

- `/sys/firmware/devicetree/base` populado (SoC MT6765).
- `ro.hardware` / boot: `mt6762` (common board name in the family); effective platform **MT6765**.

---

## Kernel security (observed)

**Presente:** SELinux, seccomp-filter, KASLR, stack-protector strong, PAN/UAO, hardened usercopy, dm-verity (+FEC), FBE/fscrypt paths (EXT4/F2FS).

**Absent/limited vs kernels Modern Android: ** Binderfs, namesspaces, cgroup pids, various GKI (CFI/BTI/MTE N/A) matchings.

**Note:** Monthly security patch on userspace (`ro.build.version. security patch=2022-12-05`) **No** implies complete LTS of 4.9.190; `+` indicates OEM tree with local patches, not necessarily tip of current stable line 4.9.

---

## Sources consulted

1. Live device via `adb` (serial `EYDYTOAQAYLROBWO`), Android 10 stock `v4FBP-0`.
2. `~/firmware/5029Y-GB7TBRF2 4FBPTYP0/boot.img` + `dtbo.img`.
3. `artifacts/kernel-forensics/summary.json`.

## Hypothesis (unproven)

- The TCT suffix `k61v1.64. bsp` no `ro.mediatek. version.release` vs path `k62v1 64 bsp` suggests **reuse of branch BSP TCT** with product k62 — common on ALPS platforms; does not prove incompatibility.
- Exact build defconfig (`* defconfig`) is not in binary; only the effective `.config` via IKCONFIG.
