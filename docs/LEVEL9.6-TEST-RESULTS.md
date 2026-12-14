# Level 9.6 — Resultados de testes

## Host (obrigatório)

```
bash tests/level9.6/run_all.sh
```

Resultado: **PASS** (`tests/level9.6/out/test-results.txt`, `logs/level9.6-development/host-test-results.txt`)

Cobertura: CRLF/BOM, import mt6762→trustonic, mount RO policy, sem tmpfs fallback, bootstrap via `start`, serviços não-oneshot, gate persist.ready, VINTF KM, discovery L9.3, level 9.6-exp.

## Imagem

```
python3 tests/level9.6/audit_level96.py --image builds/experimental/twrp-TokyoPro-LEVEL9.6-exp.img
```

**PASS** — `logs/level9.6-development/06-image-audit.txt`  
SHA-256: `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec`  
32 MiB · FBE fstab preservado · L9.4 artifact intacto

## Device (sem flash L9.6)

Script de mount empurrado a `/tmp` sob recovery **L9.4**:

| Check | Resultado |
|-------|-----------|
| Partição persist | PASS (`mmcblk0p22`) |
| Mount RO | PASS |
| Store 18432 + hash L9.5 | PASS (`d63acfae…d0fe`) |
| authtokcont 152 | PASS |
| Write probe negado | PASS |
| Umount / L9.4 intacto | PASS |

Log: `logs/level9.6-development/02-persist-ro-device-validation.txt`

## Runtime L9.6 (Trustonic/KM/HIDL/FBE)

**NÃO EXECUTADO** — flash não autorizado. Não declarar PASS de runtime.

## Tabela final

| Item | Resultado |
|---|---|
| Partição persist identificada | PASS — `by-name/persist` |
| Origem física | `/dev/block/mmcblk0p22` |
| Filesystem | ext4 |
| Montagem somente leitura | PASS (device pretest + código) |
| Store_1.tf original | PASS 18432 B / `d63acfae…d0fe` |
| authtokcont original | PASS 152 B |
| Integridade dos dados | PASS (RO; sem alteração) |
| Montagem anterior ao Trustonic | PASS (RC/host); runtime L9.6 pendente |
| Ciclo de vida dos serviços | PASS (desenho/host); runtime L9.6 pendente |
| Daemon estável | pendente (sem flash) |
| MCP res 32 | pendente (sem flash) |
| MCP res 8 | pendente (sem flash) |
| MCP res 4 | pendente (sem flash) |
| Registro HIDL | pendente (sem flash) |
| Operação Keymaster | não comprovada |
| RPMB | trilha separada; sem escrita |
| FBE | não avaliado |
| Testes automatizados | PASS (host + image audit) |
| Compilação | PASS |
| SHA-256 | `47c9bf1264a2b72bc7ccf14ee580a87d16d95ded3b2f77ae418982ed3b8ebdec` |
| Flash | **NÃO REALIZADO** |
