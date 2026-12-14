# Level 9.8 — Secure World stock vs TWRP

## Timeline stock (observable)

1. Persist RW montada.  
2. `post-fs` → `start mobicore` (`--P1` + drivers).  
3. Processos tee / teeregistry / KM / GK sobem e **permanecem**.  
4. vold seleciona **Kinibi Keymaster4** TEE para encryption.  
5. Without `TEE LATED` / `Mounting partition` visible in logcat shell (dmesg denied).

## Timeline TWRP L9.6 (logs existentes)

1. Persist **RO** + gate.  
2. `mobicore` sobe; `admin_open` OK.  
3. SWd: `Mounting partition 1…`  
4. 50s MCP timeout → **TEE HALTED** → SIGALRM → restart loop.  
5. KM/HIDL not operational.

## First point of divergence

After `admin open` / start of secure mount `--P1`:
- **Stock:** completa → KM TEE usable.  
- **TWRP:** hang/fault no SWd com host FS **RO** (+ race bootstrap, lista `-r` incompleta).

Diaries daemon/KM/libMcClient: **MATCH** extract stock ↔ TWRP tree.
