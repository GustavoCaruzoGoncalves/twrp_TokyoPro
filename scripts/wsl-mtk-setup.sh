#!/usr/bin/env bash
set -euo pipefail
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3-pip python3-usb python3-serial libusb-1.0-0 usbutils python3-pycryptodome python3-setuptools 2>/dev/null || true
python3 -c 'import usb.core, serial; print("imports_ok")'
lsusb | head -n 20 || true
# Ensure mtkclient deps
pip3 install --user -q pyusb pyserial pycryptodome colorama 2>/dev/null || pip3 install --break-system-packages -q pyusb pyserial pycryptodome colorama
echo SETUP_OK
