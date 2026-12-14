#!/usr/bin/env bash
# Level 9.3 host tests — no device flash.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
OUT="$DIR/out"
mkdir -p "$OUT"
LOG="$OUT/test-results.txt"
{
  echo "=== Level 9.3 host tests $(date -Iseconds) ==="
  echo "--- Python discovery ---"
  python3 "$DIR/test_keymaster_discovery.py"
  echo
  echo "--- C++ sanitize ---"
  g++ -std=c++17 -O2 -o "$OUT/test_sanitize_cmd_path" "$DIR/test_sanitize_cmd_path.cpp"
  "$OUT/test_sanitize_cmd_path"
  echo
  echo "--- Init sequence static checks ---"
  RC="$DIR/../../recovery/root/init.recovery.trustonic.rc"
  SH="$DIR/../../recovery/root/system/bin/tokyopro_trustonic_start.sh"
  python3 - <<PY
from pathlib import Path
rc = Path("$RC").read_text()
sh = Path("$SH").read_text()
errs = []
import re
# init.rc must not chmod optional nodes (L9.2 abort). Comments OK.
if re.search(r"^\s*chmod\s+.*t-base-tui", rc, re.M):
    errs.append("init.rc still chmod's t-base-tui (move to script)")
if re.search(r"^\s*chmod\s+.*mobicore", rc, re.M):
    errs.append("init.rc still chmod's mobicore before start (move to script)")
if "start tokyopro_trustonic_start" not in rc:
    errs.append("missing start tokyopro_trustonic_start")
if "on post-fs" not in rc:
    errs.append("missing on post-fs backup trigger")
fs_idx = rc.find("\non fs\n")
if fs_idx < 0:
    fs_idx = rc.find("on fs\n")
start_idx = rc.find("start tokyopro_trustonic_start", fs_idx if fs_idx >= 0 else 0)
if fs_idx < 0 or start_idx < 0:
    errs.append("on fs / start ordering not found")
for needle in ["already running", "allocator", "mcDriverDaemon", "keymaster@4.0", "gatekeeper"]:
    if needle not in sh:
        errs.append(f"script missing: {needle}")
if "t-base-tui" not in sh:
    errs.append("script should best-effort handle t-base-tui")
if "keymaster_ver=" in sh or "setprop keymaster_ver" in sh:
    errs.append("script must not set keymaster_ver")
if errs:
    for e in errs:
        print("  FAIL ", e)
    raise SystemExit(1)
print("  PASS  init.rc has no fallible device chmod before start")
print("  PASS  on fs + on post-fs start present")
print("  PASS  script idempotent ordered stack, no keymaster_ver force")
print("RESULT: PASS (init static)")
PY
  echo
  echo "ALL HOST TESTS COMPLETE"
} | tee "$LOG"
echo "LOG=$LOG"
