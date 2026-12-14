# Level 9.7 — Investigação TEE HALTED

**Data:** 2026-12-11  
**Recovery instalada:** Level 9.6-exp (inalterada — **sem flash**)  
**Serial:** EYDYTOAQAYLROBWO  

## Veredito

`Mounting partition 1…` é log do **Secure World** (encaminhado por `tee_log`), correspondente à partição segura índice **1** ligada a `--P1` → `/mnt/vendor/persist/mcRegistry` → `Store_1.tf`. Não é montagem da partição block Android.

Durante essa operação o SWd deixa de responder ao MCP. Após **50s** (`MCP_TIMEOUT×MCP_RETRIES`), o driver GUD declara hang, faz dump via `fc_info` e imprime **`TEE HALTED`** — estado `MC_STATUS_HALT` (exceção irrecuperável no kernel MobiCore), com fault estilo data-abort em VA `0x10` e uuid associada à família **0705**.

O `mcDriverDaemon` usa `alarm()` + `select()`; sem notificações do SWd recebe **SIGALRM (14)** e o init reinicia `mobicore` em loop.

A evidência mais forte de diferença vs stock: **persist stock é RW**; o daemon contém múltiplos caminhos `mcRegistry store`/`fwrite`; L9.6 monta **somente RO** por política. A necessidade de escrita é um **bloqueio de segurança documentado**, não uma autorização para RW.

Corrida real em `start_svc` (1s): bootstrap pode sair após `start mobicore` sem subir tee/KM.

## Respostas diretas

| # | Pergunta | Resposta |
|---|----------|----------|
| 1 | Quem emite `Mounting partition 1`? | SWd (tee_log); **não** encontrado em ELF NWd |
| 2 | O que é a operação? | Montagem lógica do FS seguro índice 1 (`Store_1.tf` via `--P1`) |
| 3 | Quem recebe SIGALRM? | Processo `mobicore` / `mcDriverDaemon` (TGID do admin) |
| 4 | Quem configura o timeout? | Daemon: `alarm` em volta de `select`; Kernel MCP: 10s×5 |
| 5 | O que bloqueia? | SWd após iniciar mount da partição segura — sem resposta MCP |
| 6 | Significado TEE HALTED? | Dump NWd após hung; SWd em `MC_STATUS_HALT` / faultRec |
| 7 | SWd ainda responde? | Não, após HALT (`mcp_dead`/hung path) |
| 8 | Persist / auth / RPMB / driver / lifecycle? | Primário: **secure FS + RO persist + fault SWd**; race lifecycle secundária; RPMB consequência |
| 9 | Diff stock? | Stock fstab **RW** persist; symlink authtok; mkdir registry no post-fs |
| 10 | Correção justificável? | (1) readiness real sem sleep fixo; (2) **só com autorização explícita** avaliar persist RW mínima; **não** contornar segurança |

## Preservação

Sem flash; persist RO; sem escrita RPMB; userdata/metadata intactos; L9.6 continua instalado.
