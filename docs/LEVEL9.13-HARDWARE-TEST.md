# Level 9.13 — Hardware test summary

## Smoke TWRP

| Item | Result |
|------|-----------|
| Level | `9.12-exp` |
| ADB | recovery OK |
| Modelo | TECTOY_5029Y |
| GPT/by-name | recovery/persist/super presentes |
| Dynamic partitions | true |
| USB | mtp,adb |

## Persist gate

PASS: available=1, ready=1, SPS4 diag, physical RO, without dependence 18432.

## Trustonic

| Stage | Result |
|---------|-----------|
| Bootstrap start | PASS |
| Daemon | PASS (processo); depois D em MCP |
| SWd mount | FAIL → corrupted |
| SWd format | FAIL (RO) |
| MCP | res 32/8 + 50s timeout |
| TEE HALTED | **SIM** |
| KM4 usable | ** NO** (`tee.km=0`) |

## Writing

No partition other than 'recovery' saved in this session.
Persist/RPMB/userdata/metadata: no proven host writing (Store hash stable; mount RO).
