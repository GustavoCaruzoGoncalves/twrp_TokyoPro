# Level 9.8 — Secure World stock vs TWRP

## Timeline stock (observável)

1. Persist RW montada.  
2. `post-fs` → `start mobicore` (`--P1` + drivers).  
3. Processos tee / teeregistry / KM / GK sobem e **permanecem**.  
4. vold seleciona **Kinibi Keymaster4** TEE para encryption.  
5. Sem `TEE HALTED` / `Mounting partition` visível no logcat shell (dmesg negado).

## Timeline TWRP L9.6 (logs existentes)

1. Persist **RO** + gate.  
2. `mobicore` sobe; `admin_open` OK.  
3. SWd: `Mounting partition 1…`  
4. 50s MCP timeout → **TEE HALTED** → SIGALRM → restart loop.  
5. KM/HIDL não operacionais.

## Primeiro ponto de divergência

Após `admin_open` / início do mount seguro `--P1`:  
- **Stock:** completa → KM TEE usable.  
- **TWRP:** hang/fault no SWd com host FS **RO** (+ race bootstrap, lista `-r` incompleta).

Binários daemon/KM/libMcClient: **MATCH** extract stock ↔ TWRP tree.
