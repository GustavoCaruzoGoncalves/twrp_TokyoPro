#!/usr/bin/env bash
# Setup host packages for TokyoPro / TWRP / AOSP builds on Linux Mint 22.x (Ubuntu 24.04).
# Run on Mint only. Does not flash devices or delete Windows/WSL data.
# Usage: bash scripts/setup-mint-build-env.sh
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

# Temporarily ignore broken third-party repos that break apt update
shopt -s nullglob
for f in /etc/apt/sources.list.d/*cursor*; do
  [[ "$f" == *.disabled-tokyopro ]] && continue
  sudo mv "$f" "${f}.disabled-tokyopro" || true
done

sudo apt-get update
sudo apt-get install -y \
  git git-lfs git-email gnupg flex bison gperf build-essential \
  zip unzip curl wget rsync zlib1g-dev libc6-dev-i386 lib32z1-dev \
  libncurses-dev x11proto-core-dev libx11-dev libgl1-mesa-dev \
  libxml2-utils xsltproc fontconfig \
  python3 python3-pip python-is-python3 python3-venv \
  openjdk-8-jdk openjdk-11-jdk openjdk-17-jdk \
  ninja-build cmake meson clang llvm lld ccache \
  adb fastboot libssl-dev bc schedtool imagemagick \
  device-tree-compiler android-sdk-libsparse-utils \
  e2fsprogs f2fs-tools lz4 lzop pngcrush gawk perl \
  qemu-utils pkg-config libguestfs-tools ntfs-3g

sudo apt-get install -y libncurses5 libtinfo5 || echo "NOTE: libncurses5 unavailable on Noble (optional)"

mkdir -p "${HOME}/bin" "${HOME}/android" "${HOME}/firmware" "${HOME}/.ccache" \
  "${HOME}/android/twrp-src" "${HOME}/android/rom" "${HOME}/android/logs" \
  "${HOME}/android/device_dumps"

if [[ ! -x "${HOME}/bin/repo" ]]; then
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "${HOME}/bin/repo"
  chmod a+x "${HOME}/bin/repo"
fi

ENVF="${HOME}/android/env-tokyopro.sh"
cat > "$ENVF" << 'ENV'
# TokyoPro / Mint native Android environment
export TOKYO_HOME="$HOME/android"
export TOKYO_PROJECT="$HOME/android/twrp_TokyoPro"
export TOKYO_FIRMWARE="$HOME/firmware/5029Y-GB7TBRF2_4FBPTYP0"
export TOKYO_TWRP_ROOT="${TOKYO_TWRP_ROOT:-$HOME/android/twrp-src}"
export TOKYO_ROM_ROOT="${TOKYO_ROM_ROOT:-$HOME/android/rom}"
export PATH="$HOME/bin:$PATH"
export USE_CCACHE=1
export CCACHE_DIR="$HOME/.ccache"
export CCACHE_EXEC="$(command -v ccache || true)"
if [[ -x /usr/lib/jvm/java-17-openjdk-amd64/bin/java ]]; then
  export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
elif [[ -x /usr/lib/jvm/java-11-openjdk-amd64/bin/java ]]; then
  export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
fi
[[ -n "${JAVA_HOME:-}" ]] && export PATH="$JAVA_HOME/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
[[ -d "$ANDROID_SDK_ROOT/platform-tools" ]] && export PATH="$ANDROID_SDK_ROOT/platform-tools:$PATH"
ENV

grep -q 'env-tokyopro.sh' "${HOME}/.bashrc" 2>/dev/null || \
  echo '[[ -f "$HOME/android/env-tokyopro.sh" ]] && source "$HOME/android/env-tokyopro.sh"' >> "${HOME}/.bashrc"

sudo update-alternatives --set java /usr/lib/jvm/java-17-openjdk-amd64/bin/java || true
sudo update-alternatives --set javac /usr/lib/jvm/java-17-openjdk-amd64/bin/javac || true

RULES=/etc/udev/rules.d/51-android-mtk.rules
if [[ ! -f "${RULES}" ]]; then
  printf '%s\n' \
    'SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", MODE="0666", GROUP="plugdev"' \
    'SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0666", GROUP="plugdev"' \
    | sudo tee "${RULES}" >/dev/null
  sudo udevadm control --reload-rules || true
fi
sudo usermod -aG plugdev "$USER" || true

echo "OK: Mint build host ready."
echo "Verify: source ~/android/env-tokyopro.sh && repo version && java -version && adb version"
