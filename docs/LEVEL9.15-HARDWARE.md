# Level 9.15 — Hardware (flash + smoke)

**Flash:** recovery-only · `fastboot reboot-recovery` · serial `EYDYTOAQAYLROBWO`  
**Imagem:** `01c461948206d4a136b7f6a272a06dfd43fa876969f8be30c5d84e853469d15d`  
**Logs:** `logs/level9.15/hardware/`

## Resultado principal

| Item | Resultado |
|------|-----------|
| Boot L9.15 | **OK** `9.15-exp` |
| Persist física RW antes do Trustonic | **OK** `mmcblk0p22` rw ext4 |
| Gate SFS4 diag | **OK** `diag_sfs4_magic` · 4096 · auth 152 |
| Corrida RO L9.14 | **Eliminada** (daemon ~12,5s com RW já montada) |
| Mount/format SWd partition 1 | **AINDA FALHA** (`Partition 1 not found` → format fail) |
| `tee.swd` / `tee.km` | **0** (evidência negativa) |

## Timeline (dmesg)

- Persist RW comprovada pelo gate (props `rw=1`, `bootstrap_authorized=1`)
- `~12.53s` — `start mobicore` / `admin_open`
- `~12.80s` — `Mounting partition 1` → **failed to mount**
- `~14.99s` / `~21.47s` — `Partition 1 not found` → **failed to format**
- KM TA aparece no log apesar das falhas STH2

## Problemas colaterais observados

1. **Binário tee@1.1 ausente** — RC pede `vendor.trustonic.tee@1.1-service`; no ramdisk só existe `@1.0-service` → `trustonic_tee` não sobe.
2. **Controlador ficou `ctl.busy=1`** / `tee.bootstrap=0` apesar de mobicore+teeregistry+KM running — provável hang no wait/`sleep 0.1` ou no start do tee@1.1 em falta.
3. **Store hash** no device: `acd33fcc…` (pós-stock L9.14), não o backup host `2ea75d5a…`.

## Conclusão

O objetivo L9.15 (primeira tentativa Trustonic **só após** persist RW) foi alcançado.  
A falha SWd de mount/format da partition 1 **não** é mais explicada pela corrida RO — há causa residual (Store/RPMB/caminho STH2/binários).
