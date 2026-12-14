# Level 9.7 — SIGALRM

## Quem recebe

Service process init **`mobicore`**: torque `/vendor/bin/mcDriverDaemon`.
Log init: `Service 'mobicore' (pid 568) received signal 14` (= SIGALRM).  
Coincide com `admin_release: daemon connection closed, TGID 568`.

## Quem configura

`mcDriverDaemon` (NEEDED: `alarm@LIBC`, `signal@LIBC`, `select@LIBC`).  
Strings:

- `Timeout during select() / No more notifications`
- `Start listening to secure world` / `Stop listening…`
- `Timeout [%s:%d]`

Trustonic pattern: **watchdog `alarm()`** while daemon is in `select()` waiting for SWd/driver notifications.

## Relationship with TEE

1. SWd starts secure partition mount and stops notifying.
2. Kernel MCP is already waiting until 50 seconds.
3. Daemon userspace, em paralelo, expira o `alarm` → SIGALRM → processo termina.  
4. Init (service**not**-oneshot) restarts → loop `exit status 1` (SWd already dead).

## What not to do

- Do not increase/remove alarm just to “pass”.
- Do not orphan the process outside the init.
- Tratar SIGALRM como **sintoma** do SWd bloqueado/halted.
