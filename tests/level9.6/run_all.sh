#!/usr/bin/env bash
# Level 9.6 host gates — no flash.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$DIR/../.." && pwd)"
OUT="$DIR/out"
mkdir -p "$OUT" "$ROOT/logs/level9.6-development"
LOG="$OUT/test-results.txt"
{
  echo "=== Level 9.6 host tests $(date -Iseconds) ==="
  python3 "$DIR/audit_level96.py" \
    --tree "$ROOT/recovery/root" \
    --prop "$ROOT/system.prop"
  echo
  echo "--- L9.3 discovery regression ---"
  python3 "$ROOT/tests/level9.3/test_keymaster_discovery.py"
  echo
  echo "HOST_GATES: PASS"
} | tee "$LOG"
cp -f "$LOG" "$ROOT/logs/level9.6-development/host-test-results.txt"
echo "LOG=$LOG"
