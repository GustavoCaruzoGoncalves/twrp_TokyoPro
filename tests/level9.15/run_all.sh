#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LOG="$ROOT/logs/level9.15"
mkdir -p "$LOG"
{
  echo "=== L9.15 tests $(date -Iseconds) ==="
  python3 "$ROOT/tests/level9.15/test_persist_rw_gate.py" -v
  python3 "$ROOT/tests/level9.15/test_deferred_init.py" -v
  python3 "$ROOT/tests/level9.15/audit_level915.py" --root "$ROOT/recovery/root"
} | tee "$LOG/01-tests.txt"
echo "OK"
