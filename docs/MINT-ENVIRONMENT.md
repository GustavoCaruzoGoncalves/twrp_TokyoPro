# Ambiente Linux Mint — TokyoPro

**Data da auditoria:** 2026-12-11  
**Host:** `gustavo-MS-7C95`  
**Papel:** ambiente principal de desenvolvimento (substitui WSL2/Windows).

## Sistema

| Item | Valor |
|------|--------|
| Distro | Linux Mint 22.3 (Zena) |
| Ubuntu base | 24.04 LTS (Noble) |
| Kernel | 6.14.0-37-generic |
| Arch | x86_64 |
| CPU | AMD Ryzen 7 5700X (8C/16T) |
| RAM | 31 GiB (+ 2 GiB swap) |
| Root FS | `/dev/sdd2` **ext4** — 457 GiB (≈410 GiB livres após setup) |

## Discos mapeados (não formatados)

| Dispositivo | Label / UUID | Tipo | Montagem típica | Conteúdo relevante |
|-------------|--------------|------|-----------------|--------------------|
| `/dev/sdd2` | (Mint root) | ext4 | `/` | Workspace nativo |
| `/dev/sda3` | UUID `409A993C9A993000` | NTFS | Windows C: | Repo antigo + WSL `ext4.vhdx` |
| `/dev/nvme0n1p1` | `SSD NVME` | NTFS | `/media/gustavo/SSD NVME` | Antigo `D:\TWRP-TokyoPro` (firmware) |
| `/dev/sdc1` | `SSD` | NTFS | `/media/gustavo/SSD` | Games / sem projeto |
| `/dev/sdb1` | `HD 2TB` | NTFS | `/media/gustavo/HDD` | Arquivo frio |

> Nota: o volume C: pode ficar ocupado pelo Cursor se o workspace ainda apontar para o caminho NTFS antigo. Reabrir o projeto em `~/android/twrp_TokyoPro`.

## Caminhos definitivos (Mint)

| Recurso | Path |
|---------|------|
| Projeto Git / device tree TWRP | `~/android/twrp_TokyoPro` |
| Árvore de build TWRP (`repo`) | `~/android/twrp-src` |
| Workspace Custom ROM | `~/android/rom` |
| Firmware FOTA stock | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0` |
| Dumps do aparelho | `~/android/device_dumps` |
| Logs de host | `~/android/logs` |
| Env shell | `~/android/env-tokyopro.sh` |
| `repo` | `~/bin/repo` |

## Aceleração / capacidade de build

- AVX/AVX2, AES, VAES disponíveis.
- 16 threads — adequado para `mka -j$(nproc)`.
- 31 GiB RAM — confortável para TWRP; AOSP full recomenda ≥32 GiB (ok).
- Espaço ext4: planejar ≥200 GiB livres antes de sync Lineage/AOSP completo.
- `/dev/kvm` / virtualização: CPU flags SVM presentes (útil para emuladores; não necessário para recovery).

## Dependências instaladas (apt, 2026-12-11)

Ver log: `~/android/logs/tool-versions.txt`

| Ferramenta | Versão observada |
|------------|------------------|
| Git | 2.43.0 + Git LFS 3.4.1 |
| OpenJDK | 8 / 11 / **17** (default 17) |
| Python | 3.12.3 (`python` → python3) |
| GCC/G++ | 13.3.0 |
| Clang/LLVM/LLD | 18.1.3 |
| Make | 4.3 |
| Ninja | 1.11.1 |
| CMake | 3.28.3 |
| Meson | 1.3.2 |
| DTC | 1.7.0 |
| ADB / Fastboot | platform-tools 34.0.4 (pacote Ubuntu) |
| simg2img / img2simg | android-sdk-libsparse-utils |
| ccache | 4.9.1 |
| qemu-utils + libguestfs | para VHDX/imagens |
| f2fs-tools, e2fsprogs | sim |

`libncurses5` clássico pode estar indisponível no Noble; `libncurses-dev` está instalado. Se um tree antigo exigir `.so.5`, documentar workaround pontual.

## Variáveis de ambiente

```bash
source ~/android/env-tokyopro.sh
```

Principais: `TOKYO_PROJECT`, `TOKYO_TWRP_ROOT`, `TOKYO_FIRMWARE`, `JAVA_HOME`, `USE_CCACHE`, `ANDROID_SDK_ROOT`.

## Scripts

| Script | Função |
|--------|--------|
| `scripts/setup-mint-build-env.sh` | Reinstala pacotes + env em Mint novo |
| `scripts/build-recovery-mint.sh` | Build TWRP → `builds/mint-repro/` |
| `scripts/validate-firmware-mint.sh` | SHA-256 do firmware |
| `twrp-build.sh` | Entrada curta (paths Mint) |

## USB / MediaTek

Udev: `/etc/udev/rules.d/51-android-mtk.rules` (`0e8d`, `18d1`).  
Usuário no grupo `plugdev`.

## Política

- Builds **somente** em ext4 (`~/android/...`).
- NTFS/Windows/WSL = arquivo frio; **não apagar**.
- Sem flash sem autorização explícita.
