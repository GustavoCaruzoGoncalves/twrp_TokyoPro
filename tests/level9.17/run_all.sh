#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
python3 -m unittest discover -s tests/level9.17 -v
# keep L9.15 deferred invariants
python3 -m unittest discover -s tests/level9.15 -v
