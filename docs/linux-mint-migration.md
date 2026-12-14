# Migração para Linux Mint 22.x (Ubuntu 24.04 base)

**Documento canônico pedido:** `LINUX-MINT-MIGRATION.md` (neste FS case-insensitive: `linux-mint-migration.md`).  
**Objetivo:** Custom ROM / TWRP em ext4 nativo, sem depender de WSL2 nem NTFS para árvores de build.  
**Regra:** **não** apagar WSL2 nem `D:\TWRP-TokyoPro` até validação completa no Mint.

## Fontes a migrar

| Origem | Conteúdo | Destino sugerido Mint |
|---|---|---|
| `C:\Users\Administrator\Documents\twrp_TokyoPro` | Git, docs, scripts, builds L5–L8 | `~/android/twrp_TokyoPro` |
| `\\wsl$\Ubuntu\home\twrp\android` | Árvore TWRP/`out/` | `~/android/` (ext4; preferir re-sync) |
| `D:\TWRP-TokyoPro\firmware_stock\` | FOTA ~5 GiB | `~/firmware/5029Y-GB7TBRF2_4FBPTYP0/` |
| `D:\TWRP-TokyoPro\backups\` | dumps device | `~/android/device_dumps/` + keep D: cold |

## Inventário de ambiente

### Obrigatório

| Item | Mint 22 / Ubuntu 24.04 |
|---|---|
| Git ≥ 2.x | `apt install git` |
| repo | `~/bin/repo` (Google) |
| OpenJDK 17 (A14+) / 11 (A11–13) | conforme target |
| Python 3 | `python3` + pip / venv |
| Make, Ninja, bison, flex, gperf | `build-essential`, `ninja-build` |
| Clang/LLVM | host básico; AOSP usa prebuilts |
| ADB / Fastboot | platform-tools |
| ccache | opcional |

### MediaTek / imagens

| Ferramenta | Uso |
|---|---|
| mtkclient | dump/flash seletivo |
| simg2img / img2simg | sparse |
| lpunpack / lpmake | dynamic partitions |
| avbtool | vbmeta |
| readelf / llvm-readobj | ELF |
| SP Flash Tool Linux | opcional (scatter) |

### Projeto

- Branch: `develop/twrp-bringup` @ `ff6a904` (+ working tree dirty)
- Scripts: `scripts/build-recovery.sh` — adaptar `TOP`/`OUT` WSL → nativo
- Device: `device/tectoy/TokyoPro/`
- Hashes: ver `docs/FIRMWARE-INTEGRITY.md`

## Script base

`scripts/setup-mint-build-env.sh` (criar no Mint se ainda não existir):

```bash
#!/usr/bin/env bash
set -euo pipefail
sudo apt update
sudo apt install -y \
  git-core gnupg flex bison build-essential zip curl \
  zlib1g-dev libc6-dev-i386 libncurses5 libncurses5-dev \
  x11proto-core-dev libx11-dev lib32z1-dev libgl1-mesa-dev \
  libxml2-utils xsltproc unzip fontconfig python3 python3-pip \
  openjdk-17-jdk ninja-build ccache rsync adb fastboot \
  libssl-dev bc schedtool imagemagick
mkdir -p "$HOME/bin"
curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
chmod a+x "$HOME/bin/repo"
grep -q 'HOME/bin' ~/.bashrc || echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
grep -q USE_CCACHE ~/.bashrc || {
  echo 'export USE_CCACHE=1'
  echo 'export CCACHE_DIR="$HOME/.ccache"'
} >> ~/.bashrc
# udev MediaTek
echo 'SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", MODE="0666", GROUP="plugdev"' | \
  sudo tee /etc/udev/rules.d/51-android-mtk.rules
sudo udevadm control --reload-rules
```

## Checklist

1. Disco Mint ≥ 200 GiB livres (ideal 400 GiB+ SSD ext4).  
2. `git status` no Windows; copiar árvore **com** `.git` (rsync/`git clone --mirror` + fetch).  
3. rsync firmware D: → Mint; conferir manifesto SHA-256.  
4. `repo sync` TWRP no Mint (não confiar em `out/` vindo de NTFS/WSL).  
5. Smoke: rebuild Level 5 / Level 8; hashes documentados.  
6. Validar adb/fastboot/mtkclient USB nativo.  
7. Manter WSL + D: como arquivo frio (**não apagar**).

## Não fazer

- Apagar WSL/Windows.  
- Migrar `out/` gigante via NTFS.  
- Depender de `/mnt/c` ou `/mnt/d` para builds.

## Critério de sucesso

- Build recovery no Mint com hash documentado.  
- Firmware SHA alinhado a `FIRMWARE-INTEGRITY.md`.  
- `git rev-parse HEAD` coerente com o histórico preservado.
