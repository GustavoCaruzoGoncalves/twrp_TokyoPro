#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LOG="$ROOT/logs/level9.12"
mkdir -p "$LOG"
{
  echo "=== L9.12 tests $(date -Iseconds) ==="
  python3 "$ROOT/tests/level9.12/test_persist_gate.py"
  python3 "$ROOT/tests/level9.12/audit_level912.py --root" "$ROOT/recovery/root" 2>/dev/null || \
    python3 "$ROOT/tests/level9.12/audit_level912.py" --root "$ROOT/recovery/root"
} | tee "$LOG/01-tests.txt"
echo "OK"
