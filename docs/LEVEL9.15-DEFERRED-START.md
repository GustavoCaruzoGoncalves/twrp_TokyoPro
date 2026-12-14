# Level 9.15 — Deferred start

## Sequência

```
TWRP boot
 → on fs / on post-fs
 → tokyopro_tee_controller (oneshot, idempotente)
 → resolve /dev/block/by-name/persist → mmcblk0p22
 → umount tmpfs/RO/errado se necessário
 → mount ext4 RW @ /mnt/vendor/persist
 → prova /proc/mounts + mountinfo + touch probe
 → Store_1.tf + authtokcont (tamanho/magic SFS4 diag)
 → setprop bootstrap_authorized=1 (+ persist.rw/ready/…)
 → start hidl_memory → mobicore → tee → teeregistry → KM → GK
 → tee.daemon=1 se mobicore running; tee.swd=0; tee.km=0
```

## Controlador

**Script:** `recovery/root/system/bin/tokyopro_tee_controller.sh`  
**Serviço:** `tokyopro_tee_controller` (disabled + oneshot; iniciado só por `on fs`/`on post-fs`)

### Idempotência

- Se `tokyopro.trustonic.bootstrapped=1` **e** `bootstrap_authorized=1` → exit 0
- Se `tokyopro.ctl.busy=1` → exit 0 (reentrada)
- Serviços já `running` não são re-startados

### O que NÃO faz

- Não usa `sleep` longo como sincronização de readiness TEE
- Não depende de ADB / intervenção manual
- Não formata persist / não `mcRegistry store` / não escreve RPMB
- Não altera `-r` nem argumentos do daemon
- Não declara `tee.swd` / `tee.km` sem evidência runtime

## Ordem stock-like

Allocator HIDL → `mcDriverDaemon -r` → tee@1.1 → teeregistry → keymaster@4.0 → gatekeeper@1.0

Poll curto de `init.svc.*` (0,1s × 50) apenas para observar estado do serviço — não “espera mágica” de Secure World.
