# Level 9.13 — Hardware test summary

## Smoke TWRP

| Item | Resultado |
|------|-----------|
| Level | `9.12-exp` |
| ADB | recovery OK |
| Modelo | TECTOY_5029Y |
| GPT/by-name | recovery/persist/super presentes |
| Dynamic partitions | true |
| USB | mtp,adb |

## Persist gate

PASS: available=1, ready=1, SFS4 diag, RO físico, sem dependência 18432.

## Trustonic

| Estágio | Resultado |
|---------|-----------|
| Bootstrap start | PASS |
| Daemon | PASS (processo); depois D em MCP |
| SWd mount | FAIL → corrupted |
| SWd format | FAIL (RO) |
| MCP | res 32/8 + 50s timeout |
| TEE HALTED | **SIM** |
| KM4 usable | **NÃO** (`tee.km=0`) |

## Escrita

Nenhuma partição além de `recovery` gravada nesta sessão.  
Persist/RPMB/userdata/metadata: sem escrita host comprovada (Store hash estável; mount RO).
