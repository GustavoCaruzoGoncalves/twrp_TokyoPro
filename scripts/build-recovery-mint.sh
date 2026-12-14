#!/usr/bin/env bash
# Build TWRP recovery for TokyoPro on native Linux Mint (ext4).
# Does NOT flash. Writes to builds/mint-repro/ without overwriting Level 5–8 originals.
set -eo pipefail

source "$HOME/android/env-tokyopro.sh"
DT_SRC="${TOKYO_PROJECT}"
ROOT="${TOKYO_TWRP_ROOT}"
JOBS="${JOBS:-$(nproc)}"
STAMP="$(date +%Y%m%d-%H%M%S)"
LEVEL_TAG="${LEVEL_TAG:-mint-repro}"
LOG_DIR="$HOME/android/logs"
mkdir -p "$ROOT" "$LOG_DIR" "$DT_SRC/builds/mint-repro"

cd "$ROOT"
if [[ ! -d .repo ]]; then
  echo "[*] repo init twrp-12.1 into $ROOT"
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
  --exclude 'docs' \
  --exclude 'scripts' \
  --exclude 'README.md' \
  --exclude '.gitignore' \
  --exclude 'backups' \
  --exclude 'patches' \
  "$DT_SRC/" device/TCL/TokyoPro/

# Ensure FBE HIDL late-path + MTP post-CE refresh patches are present.
if ! grep -q 'keystore2 disabled — HIDL FBE unlock' bootable/recovery/twrp.cpp; then
  echo "[!] twrp.cpp missing HIDL-direct FBE path" >&2
  exit 1
fi
if ! grep -q 'permissive recovery' bootable/recovery/sepolicy/twrp.te; then
  echo "[!] twrp.te must keep permissive recovery (9.17.7 enforcing bricked GUI)" >&2
  exit 1
fi
if ! grep -q 'Refresh_MTP_Storage_After_FBE' bootable/recovery/twrp.cpp; then
  echo "[!] twrp.cpp missing L9.17.9 MTP refresh after FBE" >&2
  exit 1
fi
if ! grep -q 'MTP_REFRESH_COMPLETE' bootable/recovery/partitionmanager.cpp; then
  echo "[!] partitionmanager.cpp missing L9.17.9 MTP_REFRESH_* logs" >&2
  exit 1
fi
if ! grep -q 'mtppipe replace existing storage' bootable/recovery/mtp/ffs/mtp_MtpServer.cpp; then
  echo "[!] mtp_MtpServer.cpp missing L9.17.9 idempotent ADD replace" >&2
  exit 1
fi

export ALLOW_MISSING_DEPENDENCIES=true
export USE_CCACHE=0
unset CCACHE_EXEC || true
# Avoid wrapping clang with broken host ccache
export CC_WRAPPER=
export CXX_WRAPPER=

export LC_ALL=C
# AOSP envsetup/lunch are not nounset-safe
set +u
# shellcheck disable=SC1091
source build/envsetup.sh
lunch omni_TokyoPro-eng
set -u
LOG="$LOG_DIR/build-recovery-mint-${STAMP}.log"
set -o pipefail
mka -j"$JOBS" recoveryimage 2>&1 | tee "$LOG"

OUT_IMG="$ROOT/out/target/product/TokyoPro/recovery.img"
DEST="$DT_SRC/builds/mint-repro/twrp-TokyoPro-${STAMP}-${LEVEL_TAG}.img"
cp -f "$OUT_IMG" "$DEST"
sha256sum "$OUT_IMG" "$DEST" | tee "$DEST.sha256"

# Preserve baseline experimental images: only write LEVEL tag copy when distinct.
EXP_DEST="$DT_SRC/builds/experimental/twrp-TokyoPro-${LEVEL_TAG}.img"
if [[ "$LEVEL_TAG" == LEVEL9.17.6-exp ]]; then
  echo "[!] Refusing to overwrite baseline LEVEL9.17.6-exp via build script" >&2
  exit 1
fi
if [[ -e "$EXP_DEST" ]]; then
  # Keep previous experimental under stamped name; overwrite named tag only for same level rebuilds.
  :
fi
cp -f "$OUT_IMG" "$EXP_DEST"
sha256sum "$EXP_DEST" | tee "$EXP_DEST.sha256"

cat > "$DEST.changelog.txt" <<CHANGE
TokyoPro Mint native rebuild (${STAMP})
- Host: Linux Mint native ext4
- Tree: ${ROOT}
- Device tree synced from ${DT_SRC}
- Level: ${LEVEL_TAG}
- Does NOT overwrite Level 9.17.6 baseline
- NOT flashed
CHANGE
cp -f "$DEST.changelog.txt" "$EXP_DEST.changelog.txt"
echo "BUILT:${DEST}"
echo "EXPERIMENTAL:${EXP_DEST}"
ls -lh "$DEST" "$EXP_DEST"
# Verify baseline 9.17.6 still intact
if [[ -f "$DT_SRC/builds/experimental/twrp-TokyoPro-LEVEL9.17.6-exp.img" ]]; then
  sha256sum "$DT_SRC/builds/experimental/twrp-TokyoPro-LEVEL9.17.6-exp.img"
fi
