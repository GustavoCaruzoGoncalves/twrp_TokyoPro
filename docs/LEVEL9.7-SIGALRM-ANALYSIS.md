# Level 9.7 — SIGALRM

## Quem recebe

Processo do serviço init **`mobicore`**: binário `/vendor/bin/mcDriverDaemon`.  
Log init: `Service 'mobicore' (pid 568) received signal 14` (= SIGALRM).  
Coincide com `admin_release: daemon connection closed, TGID 568`.

## Quem configura

`mcDriverDaemon` (NEEDED: `alarm@LIBC`, `signal@LIBC`, `select@LIBC`).  
Strings:

- `Timeout during select() / No more notifications`
- `Start listening to secure world` / `Stop listening…`
- `Timeout [%s:%d]`

Padrão Trustonic: **watchdog `alarm()`** enquanto o daemon está em `select()` à espera de notificações do SWd/driver.

## Relação com TEE

1. SWd inicia mount da partição segura e deixa de notificar.  
2. Kernel MCP já está a esperar até 50s.  
3. Daemon userspace, em paralelo, expira o `alarm` → SIGALRM → processo termina.  
4. Init (serviço **não**-oneshot) reinicia → loop `exit status 1` (SWd já morto).

## O que não fazer

- Não aumentar/remover o alarm só para “passar”.  
- Não orphanar o processo fora do init.  
- Tratar SIGALRM como **sintoma** do SWd bloqueado/halted.
