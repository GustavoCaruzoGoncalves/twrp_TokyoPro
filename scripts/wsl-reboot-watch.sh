#!/usr/bin/env bash
set -euo pipefail
fastboot -s EYDYTOAQAYLROBWO reboot || true
echo reboot_sent
for i in $(seq 1 40); do
  echo "t=$i"
  lsusb -d 0e8d: || true
  if lsusb -d 0e8d:0003 >/dev/null 2>&1 || lsusb -d 0e8d:2000 >/dev/null 2>&1; then
    echo BROM_OR_PL_SEEN
  fi
  sleep 0.25
done
