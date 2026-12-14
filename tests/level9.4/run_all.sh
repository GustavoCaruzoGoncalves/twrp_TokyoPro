#!/usr/bin/env bash
# Level 9.4 host gates — no device flash.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$DIR/../.." && pwd)"
OUT="$DIR/out"
mkdir -p "$OUT"
LOG="$OUT/test-results.txt"
{
  echo "=== Level 9.4 host tests $(date -Iseconds) ==="
  echo "--- tree audit ---"
  python3 "$DIR/audit_ramdisk_rc.py" \
    --tree "$ROOT/recovery/root" \
    --prop "$ROOT/system.prop"
  echo
  echo "--- L9.3 discovery regression (still) ---"
  if [[ -x "$ROOT/tests/level9.3/run_all.sh" ]]; then
    # only python discovery + sanitize; skip if broken shebang
    python3 "$ROOT/tests/level9.3/test_keymaster_discovery.py"
  fi
  echo
  echo "ALL PRE-BUILD GATES COMPLETE"
} | tee "$LOG"
echo "LOG=$LOG"
