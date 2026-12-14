# Level 9.7 — Research TEE HALTED

**Date:** 2026-12-11  
**Recovery instalada:** Level 9.6-exp (inalterada — **sem flash**)  
**Serial:** EYDYTOAQAYLROBWO  

## Veredito

`Mounting partition 1...` is the log of **Secure World** (directed by `tee log`), corresponding to the secure partition index **1** linked to `-P1` → `/mnt/vendor/persist/mcRegistry` → `Store 1.tf`. It is not mounting the Android block partition.

During this operation SWd stops responding to MCP. After **50s** (`MCP TIMEOUT×MCP RETRIES`), the GUD driver declares hang, dumps via `fc info` and prints **`TEE HALTED`** — status `MC STATUS HALT` (unrecoverable exception in the MobiCore kernel), with default data-abort style in VA `0x10` and uuid associated with family **0705**.

`mcDriverDaemon` uses `alarm()` + `select()`; no SWd notifications receive **SIGALRM (14)** and the init restarts `mobicore` in loop.

The strongest evidence of difference vs. stock: **Persist stock is RW**; the daemon contains multiple paths `mcRegistry store`/`fwrite`; L9.6 mounts **Ro only by policy. The need for writing is a documented security lock**, not an RW authorization.

Real race in `start svc` (1s): bootstrap can leave after `start mobicore` without climbing tee/KM.

## Respostas diretas

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Quem emite `Mounting partition 1`? | SWd (tee log); **not** found in ELF NWd |
| 2 | What's the operation? | Logical assembly of safe FS index 1 (`Store 1.tf` via `--P1`) |
| 3 | Quem recebe SIGALRM? | Processo `mobicore` / `mcDriverDaemon` (TGID do admin) |
| 4 | Quem configura o timeout? | Daemon: `alarm` em volta de `select`; Kernel MCP: 10s×5 |
| 5 | O que bloqueia? | SWd after starting secure partition mount — no MCP response |
| 6 | Significado TEE HALTED? | Dump NWd after hung; SWd at `MC STATUS HALT` / FaultRec |
| 7 | SWd ainda responde? | No, after HALT (`mcp dead`/hung path) |
| 8 | Persist / auth / RPMB / driver / lifecycle? | Primary: **Secure FS + RO persist + fault SWd**; secondary race lifecycle; RPMB consequence |
| 9 | Diff stock? | Stock fstab **RW** persist; symlink authtok; mkdir registry no post-fs |
| 10 | Justifiable correction? | (1) real readiness without fixed sleep; (2) ** only with explicit authorization** evaluate persist minimum RW; ** do not** bypass security |

## Preservation

No flash; persist RO; no RPMB writing; intact userdata/metadata; L9.6 remains installed.
