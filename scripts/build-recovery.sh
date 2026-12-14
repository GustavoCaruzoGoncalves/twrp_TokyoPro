#!/usr/bin/env bash
set -eo pipefail
cd /home/twrp/android
export ALLOW_MISSING_DEPENDENCIES=true
export LC_ALL=C
export TOP=/home/twrp/android
ln -sf /usr/bin/python3 /usr/local/bin/python 2>/dev/null || ln -sf /usr/bin/python3 /usr/bin/python || true

# Refresh device tree from Windows workspace
bash /mnt/c/Users/Administrator/Documents/twrp_TokyoPro/scripts/prepare-wsl-build.sh

# shellcheck disable=SC1091
source build/envsetup.sh
lunch omni_TokyoPro-eng
echo "TARGET_PRODUCT=$TARGET_PRODUCT TW_THEME=$(get_build_var TW_THEME)"
LOG="/mnt/d/TWRP-TokyoPro/logs/build-recovery-$(date +%Y%m%d-%H%M%S).log"
set -o pipefail
mka -j"$(nproc)" recoveryimage 2>&1 | tee "$LOG"
echo BUILD_EXIT:$?
OUT_IMG=out/target/product/TokyoPro/recovery.img
if [[ -f "$OUT_IMG" ]]; then
  STAMP=$(date +%Y%m%d-%H%M%S)
  DEST_DIR="/mnt/c/Users/Administrator/Documents/twrp_TokyoPro/builds/experimental"
  mkdir -p "$DEST_DIR"
  DEST="$DEST_DIR/twrp-TokyoPro-${STAMP}-level8-exp.img"
  # Nunca sobrescrever milestones Level 5/6/7
  cp -f "$OUT_IMG" "$DEST"
  sha256sum "$OUT_IMG" "$DEST" | tee "$DEST.sha256"
  cat > "$DEST.changelog.txt" <<EOF
TokyoPro Level 8 experimental (${STAMP})
- Trustonic stock v4FBP-0 seletivo em recovery/root/vendor/
- mcDriverDaemon + keymaster 4.0 + gatekeeper + tee/teeregistry (disabled by default)
- mcRegistry TAs presentes no vendor stock (subset; ver LEVEL8-STATUS)
- Flags FBE preservadas; diag Level 7 mantido
- NÃO flashar sem autorização explícita
EOF
  echo "BUILT:$DEST"
fi

