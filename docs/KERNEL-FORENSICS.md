# Kernel Forensics — TECTOY 5029Y / TokyoPro

**Data:** 2026-12-11  
**Política:** somente leitura; nenhum flash; nenhum wipe.  
**Build stock analisado:** `v4FBP-0` / CUREF `5029Y-GB7TBRF2`  
**Artefatos:** `artifacts/kernel-forensics/`

---

## Veredito (fato comprovado)

O kernel em execução no aparelho **é bit-a-bit o mesmo** embutido no `boot.img` do pacote stock `~/firmware/5029Y-GB7TBRF2_4FBPTYP0`.

| Campo | Valor |
|---|---|
| Linux version | **4.9.190+** |
| Release / localversion | `+` (CONFIG_LOCALVERSION vazio) |
| Build # | `#1 SMP PREEMPT` |
| Data de compilação | **Mon Dec 12 10:30:53 CST 2022** |
| Builder | `nobody@android-build` |
| Compiler | **Android clang 9.0.3** (LLVM 9.0.3svn; toolchain `5484270` / r353983c) |
| Arch | **aarch64** / `CONFIG_ARM64=y` |
| Plataforma MTK no config | `CONFIG_MTK_PLATFORM="mt6765"` |
| Path de build no Image | `mediatek/k62v1_64_bsp` |
| Branch MediaTek (prop) | `alps-mp-q0.mp1` |
| Release MediaTek/TCT | `alps-mp-q0.mp1-V1_tct.q0mp1.k61v1.64.bsp_P121` |

### Banner completo (`/proc/version` = string no `Image` stock)

```
Linux version 4.9.190+ (nobody@android-build) (Android (5484270 based on r353983c) clang version 9.0.3 (...clang 745b3352...) (...llvm 60cf23e5...) (based on LLVM 9.0.3svn)) #1 SMP PREEMPT Mon Dec 12 10:30:53 CST 2022
```

`uname -a` (live):

```
Linux localhost 4.9.190+ #1 SMP PREEMPT Mon Dec 12 10:30:53 CST 2022 aarch64
```

---

## Comparação live × stock

| Evidência | Live | Stock `boot.img` | Resultado |
|---|---|---|---|
| Banner `Linux version 4.9.190+ … Dec 12 10:30:53 CST 2022` | `/proc/version` | embutido em `Image` | **MATCH** |
| clang 9.0.3 / 5484270 | sim | sim | **MATCH** |
| SHA-256 `boot.img` | — | `4cf3807ad62cfa832fa4ed359bd06579707d6b729ef0b748b9c767b227e1e5d8` | baseline |
| SHA-256 kernel blob (gzip+DTB) | — | `32a8e9052e67bc7853aeff916da7cf8aa01328719612a6bc57aca12e9ce1e205` | baseline |
| SHA-256 `Image` descomprimida | — | `3601e3970b59c771c2a39a17ce5bdc34c523f57b7ff146243579abaa4203353d` | baseline |
| Fingerprint boot | `…/v4FBP-0:user/release-keys` | header os_version 10.0.0 / patch 2022-12 | coerente |

**Conclusão:** não há “kernel de recovery” ou kernel alternativo em execução; o stock restaurado usa o kernel do pacote FOTA/firmware analisado.

---

## Boot image stock

Fonte: `~/firmware/5029Y-GB7TBRF2_4FBPTYP0/boot.img`  
Extração: `artifacts/kernel-forensics/stock-boot/`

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

- `CONFIG_IKCONFIG=y` + `CONFIG_IKCONFIG_PROC=y` → config completa disponível.
- Cópia: `artifacts/kernel-forensics/live/config` (~126 KiB).
- Título: `Linux/arm64 4.9.190 Kernel Configuration`.

### Interfaces Android críticas

| Opção | Estado | Nota |
|---|---|---|
| `CONFIG_ANDROID_BINDER_IPC` | y | devices: `binder,hwbinder,vndbinder` |
| `CONFIG_ANDROID_BINDERFS` | **ausente** | só nós clássicos `/dev/binder*` |
| `CONFIG_ASHMEM` | y | `/dev/ashmem` presente |
| `CONFIG_NAMESPACES` | **não** | user/pid/net ns desligados |
| `CONFIG_CGROUP_PIDS` | **não** | cgroups parciais |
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

### Hardware / proprietário no config

| Componente | Evidência |
|---|---|
| GPU | **PowerVR RGX** — `CONFIG_MTK_GPU_VERSION="rgx doma m1.9ED4940716"`; Mali midgard **off** |
| TEE | **Trustonic** `CONFIG_TRUSTONIC_TEE_SUPPORT=y` versão `"410"` |
| PMIC | MT6357 |
| Display | `CONFIG_MTK_FB`, LCM, AAL, PQ |
| Camera ISP | `CONFIG_MTK_CAMERA_ISP`, imgsensor, DPE, FD |
| Connectivity | Connsys; WLAN gen4m (módulo) |
| DTBO | `CONFIG_MTK_DTBO_FEATURE=y` |
| A/B | `CONFIG_MTK_AB_OTA_UPDATER` **off** (não A/B) |

Userspace GPU confirmado: `libIMGegl.so`, `libPVROCL.so`, `libPVRScopeServices.so`, `libmpvr.so`; `ro.hardware.egl=mtk`.

---

## Módulos carregados (`/proc/modules`)

| Módulo | Tamanho (aprox.) | Função |
|---|---:|---|
| `wmt_drv` | 1.2 MiB | Connsys / WMT (base BT/Wi‑Fi/GPS/FM) |
| `wlan_drv_gen4m` | ~1.9 MiB | Wi‑Fi gen4m |
| `wmt_chrdev_wifi` | 28 KiB | chardev Wi‑Fi |
| `bt_drv` | 28 KiB | Bluetooth |
| `gps_drv` | 60 KiB | GPS |
| `fmradio_drv` | 184 KiB | FM |
| `fpsgo` | 792 KiB | FPSGO (perf/sched MTK) |

Demais drivers (display, touch, modem CCCI, Trustonic, PowerVR, etc.) estão **built-in** no `Image`, não como `.ko` listados.

---

## Device tree

### Boot DTB (header v2)

- Tabela ADT big-endian, 1 entrada, payload 104342 bytes (= trailer do Image.gz).
- Compatible SoC: `mediatek,MT6765` e nós `mediatek,mt6765-*` (pinctrl, USB20, sdcard, gpufreq, consys, etc.).
- Chosen cmdline no DTB inclui `androidboot.hardware=mt6765`.

### DTBO stock

- SHA-256 arquivo: `ce6740d3b08f9598710c82345808dd57229cc5f5f9d4bcc91cd22cdee39a5810`
- ADT BE: 1 overlay, size 51550, page 2048.
- Extraído: `artifacts/kernel-forensics/stock-boot/dtbo_entry0.dtb`

### Runtime

- `/sys/firmware/devicetree/base` populado (SoC MT6765).
- `ro.hardware` / boot: `mt6762` (nome de board comum na família); plataforma efetiva **MT6765**.

---

## Segurança do kernel (observado)

**Presente:** SELinux, seccomp-filter, KASLR, stack-protector strong, PAN/UAO, hardened usercopy, dm-verity (+FEC), FBE/fscrypt paths (EXT4/F2FS).

**Ausente / limitado vs kernels Android modernos:** binderfs, namespaces, cgroup pids, vários hardenings GKI (CFI/BTI/MTE N/A nesta geração).

**Nota:** patch de segurança mensal no userspace (`ro.build.version.security_patch=2022-12-05`) **não** implica LTS completo do 4.9.190; o `+` indica árvore OEM com patches locais, não necessariamente tip da linha 4.9 estável atual.

---

## Fontes consultadas

1. Aparelho live via `adb` (serial `EYDYTOAQAYLROBWO`), Android 10 stock `v4FBP-0`.
2. `~/firmware/5029Y-GB7TBRF2_4FBPTYP0/boot.img` + `dtbo.img`.
3. `artifacts/kernel-forensics/summary.json`.

## Hipóteses (não comprovadas)

- O sufixo TCT `k61v1.64.bsp` no `ro.mediatek.version.release` vs path `k62v1_64_bsp` sugere **reuso de branch BSP TCT** com produto k62 — comum em plataformas ALPS; não prova incompatibilidade.
- Defconfig exato de build (`*_defconfig`) não está no binário; apenas o `.config` efetivo via IKCONFIG.
