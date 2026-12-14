# Level 9.17.9 — Integração FBE → MTP

## Fluxo alvo

1. Recovery boot + USB/ADB  
2. MTP pode subir cedo (índice ainda cifrado)  
3. Trustonic → KM HIDL  
4. `tokyopro_fbe_unlock.sh` → DE → CE → bind `/sdcard`  
5. Props `tokyopro.fbe.ce=1` e `tokyopro.fbe.sdcard=1`  
6. `Refresh_MTP_Storage_After_FBE()`  
7. Host recebe `STORE_REMOVED` / `STORE_ADDED` e reenumera plaintext  

## Hooks

### A — thread late DE (`twrp.cpp`)

Após `tokyopro_fbe_unlock.sh` e `Bind_Mount`, se `ce=1 && sdcard=1` → refresh.  
Caso contrário → `tokyopro.mtp.refresh_pending=1`.

### B — pós `Enable_MTP` (`twrp.cpp`)

Se CE/sdcard já OK **ou** `refresh_pending=1` → refresh (cobre unlock antes do MTP).

## Intactos

- `tokyopro_fbe_unlock.sh` (lógica DE/CE/bind)  
- keystore2 stub / `tokyopro.keystore2=0`  
- SELinux permissive recovery  
- Trustonic / STH2 / Keymaster HIDL unwrap  

## Props novas

| Prop | Significado |
|------|-------------|
| `tokyopro.mtp.refreshed` | `1` após rescan bem-sucedido |
| `tokyopro.mtp.refresh_pending` | refresh adiado (MTP down ou plaintext ainda não) |
