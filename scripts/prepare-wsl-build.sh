#!/usr/bin/env bash
# Prepara device tree no tree TWRP 12.1 (WSL ext4) e inicia lunch/build quando sync OK.
set -euo pipefail
ANDROID_ROOT="${ANDROID_ROOT:-/home/twrp/android}"
DT_SRC="/mnt/c/Users/Administrator/Documents/twrp_TokyoPro"
DT_DST="$ANDROID_ROOT/device/TCL/TokyoPro"

if [[ ! -f "$ANDROID_ROOT/build/envsetup.sh" ]]; then
  echo "Tree incompleta em $ANDROID_ROOT — aguarde repo sync" >&2
  exit 1
fi

mkdir -p "$ANDROID_ROOT/device/TCL"
rm -rf "$DT_DST"
mkdir -p "$DT_DST"
rsync -a \
  --exclude '.git' \
  --exclude 'artifacts' \
  --exclude 'tools/mtkclient' \
  --exclude 'builds' \
  --exclude 'logs' \
  --exclude 'docs' \
  "$DT_SRC/" "$DT_DST/"

# Scripts de diagnóstico devem ser executáveis no ramdisk
chmod 0755 "$DT_DST/recovery/root/system/bin/tokyopro_diag.sh" 2>/dev/null || true

# Garantir lunch name
grep -q omni_TokyoPro "$DT_DST/AndroidProducts.mk"


echo "Device tree em $DT_DST"
echo "Próximo:"
echo "  cd $ANDROID_ROOT"
echo "  export ALLOW_MISSING_DEPENDENCIES=true"
echo "  source build/envsetup.sh"
echo "  lunch omni_TokyoPro-eng"
echo "  mka -j\$(nproc) recoveryimage"
