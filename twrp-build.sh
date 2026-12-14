#!/usr/bin/env bash
# Build TWRP for TokyoPro on native Linux (preferred) or legacy WSL paths.
set -eo pipefail

ROOT="${TWRP_ROOT:-${TOKYO_TWRP_ROOT:-$HOME/android/twrp-src}}"
DT_SRC="$(cd "$(dirname "$0")" && pwd)"
JOBS="$(nproc)"

mkdir -p "$ROOT"
cd "$ROOT"

if [[ ! -d .repo ]]; then
  repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
  repo sync -c -j"$JOBS" --fetch-submodules --no-clone-bundle --no-tags
fi

mkdir -p device/TCL
rsync -a --delete \
  --exclude '.git' \
  --exclude 'artifacts' \
  --exclude 'tools/mtkclient' \
  --exclude 'builds' \
  --exclude 'logs' \
  "$DT_SRC/" device/TCL/TokyoPro/

export ALLOW_MISSING_DEPENDENCIES=true
# shellcheck disable=SC1091
source build/envsetup.sh
lunch omni_TokyoPro-eng
mka -j"$JOBS" recoveryimage

OUT_IMG="$ROOT/out/target/product/TokyoPro/recovery.img"
STAMP="$(date +%Y%m%d-%H%M%S)"
DEST_DIR="$DT_SRC/builds/mint-repro"
mkdir -p "$DEST_DIR"
DEST="$DEST_DIR/twrp-TokyoPro-$STAMP-unofficial.img"
cp -f "$OUT_IMG" "$DEST"
sha256sum "$DEST" | tee "$DEST.sha256"
echo "Built: $DEST"
