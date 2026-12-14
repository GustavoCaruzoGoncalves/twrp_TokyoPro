# Level 9.17.9 — Integration FBE → MTP

## Fluxo alvo

1. Recovery boot + USB/ADB
2. MTP may rise early (index still encrypted)
3. Trustonic → KM HIDL  
4. `tokyopro_fbe_unlock.sh` → DE → CE → bind `/sdcard`  
5. Props `tokyopro.fbe.ce=1` e `tokyopro.fbe.sdcard=1`  
6. `Refresh_MTP_Storage_After_FBE()`  
7. Host recebe `STORE_REMOVED` / `STORE_ADDED` e reenumera plaintext  

## Hooks

### A — thread late DE (`twrp.cpp`)

After `tokyopro fbe unlock.sh` and `Bind Mount`, if `ce=1 && sdcard=1` → refresh.
Otherwise → `tokyopro. mtp.refresh pending=1`.

### B — powders `Enable MTP` (`twrp.cpp`)

If CE/sdcard already OK ** or** `refresh pending=1` → refresh (cover unlock before MTP).

## Intactos

- `tokyopro fbe unlock.sh` (DE/CE/bind logic)
- keystore2 stub / `tokyopro.keystore2=0`  
- SELinux permissive recovery  
- Trustonic / STH2 / Keymaster HIDL unwrap  

## Props novas

| Prop | Significado |
|------|-------------|
| `tokyopro.mtp.refreshed` | `1` after successful rest |
| `tokyopro.mtp.refresh_pending` | delayed refresh (MTP down or plaintext not yet) |
