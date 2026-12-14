# Level 9.8 — Trustonic no Android stock

**Firmware:** `TECTOY/TECTOY_5029Y/TokyoPro:10/QP1A.190711.020/v4FBP-0:user/release-keys`  
**Serial:** EYDYTOAQAYLROBWO  
**Modo:** Android 10 normal (`sys.boot_completed=1`)  
**Nota:** build `user` — sem `adb root`; persist/`mcRegistry` inacessíveis ao shell.

## Trustonic opera de verdade?

**Sim**, com evidência além de `ps`:

| Evidência | Resultado |
|-----------|-----------|
| `init.svc.mobicore` / `tee-1-0` / `teeregistry-1-0` | running |
| Processos system | mcDriverDaemon, KM4 Trustonic, tee, teeregistry, GK |
| `lshal` | `android.hardware.keymaster@4.0::IKeymasterDevice/default` registado |
| `lshal` | `vendor.trustonic.tee@1.0::ITee/default`, teeregistry |
| vold | **Using Kinibi Keymaster4 from Trustonic for encryption** (`TRUSTED_ENVIRONMENT`) |

Conclusão: sessão TEE + HAL Keymaster usable para FBE no stock.

## Persist stock

```
/dev/block/mmcblk0p22 on /mnt/vendor/persist type ext4 (rw,seclabel,nosuid,nodev,noatime,...)
```

Contraste TWRP L9.6: mesmas partição/ponto, mas **`ro`**.

## Daemon cmdline (stock)

`--P1 /mnt/vendor/persist/mcRegistry` + **-r** lista completa do `trustonic.rc` stock (inclui 0514, 020b, 030c, 0706, widevine, 0609, 9073…).  
TWRP L9.6 usa subconjunto diferente (0715/0717 em vez de vários stock).

## Limitação

Sem root: sem hash live de `Store_1.tf` no stock; tentativa de recovery stock (sem ADB) abortou leitura RO. Hashes de referência continuam os da inspeção RO em TWRP L9.5/9.6.
