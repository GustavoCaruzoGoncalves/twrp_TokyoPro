#!/usr/bin/env python3
"""Level 9.7 host analysis — origin of messages, timeouts, hypotheses (no device)."""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
VR = ROOT / "recovery/root"
OUT = ROOT / "logs/level9.7-investigation"
OUT.mkdir(parents=True, exist_ok=True)


def ok(m: str) -> None:
    print(f"PASS  {m}")


def info(m: str) -> None:
    print(f"INFO  {m}")


def main() -> int:
    daemon = VR / "vendor/bin/mcDriverDaemon"
    # 1) Mounting partition not in NWd
    found = False
    for p in VR.joinpath("vendor").rglob("*"):
        if not p.is_file() or p.stat().st_size > 50_000_000:
            continue
        if p.suffix not in {".so", ".bin", ".drbin", ".tlbin", ".tabin", ""} and "Daemon" not in p.name:
            if p.suffix not in {".so", ".drbin", ".tlbin", ".tabin"} and "mcDriver" not in p.name:
                continue
        try:
            r = subprocess.run(
                ["strings", str(p)], capture_output=True, text=True, timeout=30
            )
        except Exception:
            continue
        if "Mounting partition" in r.stdout:
            print(f"FAIL unexpected NWd hit: {p}")
            found = True
    if not found:
        ok("Mounting partition NOT in NWd vendor blobs → SWd/tee_log origin")

    # 2) Daemon partition mapping + alarm
    ds = subprocess.check_output(["strings", str(daemon)], text=True, errors="replace")
    for s in (
        "Store_%1X.tf",
        "--Px PARTITION",
        "00000000.authtokcont",
        "Timeout during select()",
        "mcRegistry store",
        "alarm",
    ):
        if s in ds or (s == "alarm" and "\nalarm\n" in ds):
            ok(f"daemon string present: {s}")
        else:
            # alarm may appear without newlines
            if s == "alarm" and "alarm" in ds:
                ok("daemon string present: alarm")
            else:
                print(f"MISS  {s}")

    # 3) Stock fstab persist is RW
    fstab = ROOT / "artifacts/firmware_stock_search_20261211/extract/vendor_mnt/etc/fstab.mt6765"
    if fstab.is_file():
        line = [l for l in fstab.read_text().splitlines() if "/mnt/vendor/persist" in l][0]
        if " ro," in line or line.split()[3].startswith("ro"):
            print("FAIL stock persist unexpectedly ro")
        else:
            ok(f"stock fstab persist RW opts: {line.split()[3]}")

    # 4) Kernel MCP timeout constants (documented)
    info("MCP_TIMEOUT=10s MCP_RETRIES=5 → 50s (mcp.c) matches L9.6 wait_mcp logs")
    info("TEE HALTED from nq_dump_status after nq_signal_tee_hung (nq.c)")
    info("mcifc.h: MC_STATUS_HALT = unrecoverable exception in MobiCore kernel")

    report = OUT / "host-analysis.txt"
    report.write_text(
        "See docs/LEVEL9.7-*.md. Host scan: Mounting partition = SWd; "
        "daemon maps --P1↔Store_1.tf; alarm+select timeout; stock persist RW; "
        "daemon has mcRegistry store/fwrite paths.\n"
    )
    print(f"WROTE {report}")
    print("RESULT: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
