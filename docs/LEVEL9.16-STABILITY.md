# Level 9.16 — Estabilidade

**Método de reboot:** `adb reboot bootloader` → settle 3s → `fastboot reboot-recovery`  
(`adb reboot recovery` **pendura** neste host/device; não usar.)

**Logs:** `logs/level9.16/stability/`

## Ciclos (3 boots distintos, uptime &lt; 30s)

| Ciclo | Uptime | res4 | err16 | HALTED | tee.* | --P1 | FMTOK |
|-------|--------|------|-------|--------|-------|------|-------|
| 1 | 22s | 0 | 0 | 0 | 1/1/1 | sim | **1** |
| 2 | 23s | 0 | 0 | 0 | 1/1/1 | sim | **1** |
| 3 | 23s | 0 | 0 | 0 | 1/1/1 | sim | **1** |

Todos: `9.15.3-exp`, persist RW `mmcblk0p22`, stack running, RPMB `mc_ret=0`.

## Achado

**Partition 1 é reformatada em todo boot** (`Partition 1 successfully formatted`).  
Hashes Store mudam (ex.: `08832bc8…` → `3b429542…` → `864c6355…`).  
Tamanho oscila 4096/18432. **Não** é falha de TEE health imediata, mas **quebra persistência** do SFS.

## Critérios de ciclo

- Sem inicialização antecipada Trustonic: **PASS** (controller → RW → start)
- Sem restart loop Trustonic: **PASS** (keystore2 loop à parte)
- Sem HALTED / res4 / ERROR -16 / format **fail**: **PASS**
- Sem format inesperado: **FAIL** (format sucesso recorrente)
