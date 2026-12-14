# Level 9.6 — Test results

## Host (required)

```
bash tests/level9.6/run_all.sh
```

Result: **PASS** (`tests/level9.6/out/test-results.txt`, `logs/level9.6-development/host-test-results.txt`)

Coverage: CRLF/BOM, import mt6762→trustonic, mount RO policy, no tmpfs fallback, bootstrap via `start`, non-oneshot services, gate persist.ready, VINTF KM, discovery L9.3, level 9.6-exp.

## Imagem

```
python3 tests/level9.6/audit_level96.py --image builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img
```

**PASS** — `logs/level9.6-development/06-image-audit.txt`  
SHA-256: `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec`  
32 MiB · FBE fstab preserved · L9.4 artifact intact

## Device (sem flash L9.6)

Script de mount empurrado a `/tmp` sob recovery **L9.4**:

| Check | Result |
|-------|-----------|
| Partition persist | PASS (`mmcblk0p22`) |
| Mount RO | PASS |
| Store 18432 + hash L9.5 | PASS (`d63acfae…d0fe`) |
| authtokcont 152 | PASS |
| Write probe negado | PASS |
| Umount / L9.4 intacto | PASS |

Log: `logs/level9.6-development/02-persist-ro-device-validation.txt`

## Runtime L9.6 (Trustonic/KM/HIDL/FBE)

* * NOT EXECUTED** — unauthorised flash. Do not declare PASS of runtime.

## Tabela final

| Item | Result |
|---|---|
| Partition persist identified | PASS — `by-name/persist` |
| Physical origin | `/dev/block/mmcblk0p22` |
| Filesystem | ext4 |
| Read-only mounting | PASS (device pretest + code) |
| Store_1.tf original | PASS 18432 B / `d63acfae…d0fe` |
| authtokcont original | PASS 152 B |
| Integridade dos dados | PASS (RO; no change) |
| Pre-Trustonic assembly | PASS (RC/host); pending runtime L9.6 |
| Lifecycle of services | PASS (design/host); pending runtime L9.6 |
| Stable Daemon | pending (no flash) |
| MCP res 32 | pending (no flash) |
| MCP res 8 | pending (no flash) |
| MCP res 4 | pending (no flash) |
| Registro HIDL | pending (no flash) |
| Operation Keymaster | unproven |
| RPMB | separate track; no writing |
| FBE | not evaluated |
| Testes automatizados | PASS (host + image audit) |
| Build | PASS |
| SHA-256 | `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` |
| Flash | * Not really * |
