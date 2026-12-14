# Instruções de build (planejadas)

> Bloqueado até WSL ativo (reboot do Windows) e aparelho reconectado para validação.

## 1. Pós-reboot do host

```powershell
wsl --install -d Ubuntu-24.04
```

No Ubuntu:

```bash
sudo apt update
sudo apt install -y git-core gnupg flex bison build-essential zip curl \
  zlib1g-dev libc6-dev-i386 libncurses5 lib32ncurses-dev x11proto-core-dev \
  libx11-dev lib32z1-dev libgl1-mesa-dev libxml2-utils xsltproc unzip fontconfig \
  python3 openjdk-17-jdk repo
```

## 2. Sync TWRP 12.1

```bash
mkdir -p /mnt/d/TWRP-TokyoPro/android && cd /mnt/d/TWRP-TokyoPro/android
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c -j$(nproc) --fetch-submodules --no-clone-bundle --no-tags
```

## 3. Device tree

Copiar/adaptar este repositório para `device/TCL/TokyoPro` (ou `device/tcl/k62v1_64_bsp` alinhado à referência), com prebuilts header v2.

## 4. Build

```bash
export ALLOW_MISSING_DEPENDENCIES=true
. build/envsetup.sh
lunch twrp_TokyoPro-eng   # nome final a definir nos AndroidProducts
mka -j$(nproc) recoveryimage
```

## 5. Arquivar

Copiar `recovery.img` para `builds/`, calcular SHA-256, registrar em `docs/testing-history.md`.
