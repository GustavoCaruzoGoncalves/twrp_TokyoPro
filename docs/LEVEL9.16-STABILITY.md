# Level 9.16 — Estabilidade

**Reboot method:**`adb reboot bootloader` →set 3s →`fastboot reboot-recovery`
('adb rebound recovery') ** Hangs** on this host/device; do not use.)

**Logs:** `logs/level9.16/stability/`

## Ciclos (3 boots distintos, uptime &lt; 30s)

| Ciclo | Uptime | res4 | err16 | HALTED | tee.* | --P1 | FMTOK |
|-------|--------|------|-------|--------|-------|------|-------|
| 1 | 22s | 0 | 0 | 0 | 1/1/1 | sim | **1** |
| 2 | 23s | 0 | 0 | 0 | 1/1/1 | sim | **1** |
| 3 | 23s | 0 | 0 | 0 | 1/1/1 | sim | **1** |

Todos: `9.15.3-exp`, persist RW `mmcblk0p22`, stack running, RPMB `mc_ret=0`.

## Achado

**Partition 1 is reformatted throughout boot**(`Partition 1 successively formatted`).
Hashes Store mudam (ex.: `08832bc8…` → `3b429542…` → `864c6355…`).  
Size oscillates 4096/18432. **No** is immediate TEE health failure, but **breaks persistence** of the SPS.

## Cycle criteria

- No early start Trustonic: **PASS** (controller → RW → start)
- Unrestarted Loop Trustonic: **PASS** (keystore2 loop apart)
- Sem HALTED / res4 / ERROR -16 / format **fail**: **PASS**
- No unexpected format: **FAIL** (recurrent success format)
