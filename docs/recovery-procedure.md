# Recovery/reconnection procedure

## If the device is missing from the PC

1. Segurar **Power** 15–20 segundos.
2. Remove and reinsert the USB cable into back USB 2.0 port if possible.
3. Tentar modos:
   - **Fastboot (LK):** Power + **Vol−**
   - **Recovery:** Power + **Vol+**
   - **System:** Short power after shutdown
4. No PC: `powershell -File scripts/identify-device.ps1`

## Regras absolutas

- Nunca `fastboot erase` / `format` / `flashing lock` / `oem lock`
- Nunca flashar `preloader`, `lk`, `lk2`, `tee*`, `nvram`, `nvdata`, `nvcfg`, `seccfg`, `persist`, `proinfo`
- Do not use ‘fastboot rebound’ until there is good known recovery
- Prefer `fastboot boot <img>` before any flash

## Se precisar de dump sem sistema

1. Install MTK + UsbDk (Windows) USB drivers according to mtkclient.
2. BROM/preloader device.
3. Read only, example:

```text
python mtk.py r boot,recovery,vbmeta artifacts/stock_boot.img,artifacts/stock_recovery.img,artifacts/stock_vbmeta.img
```

4. Registrar SHA-256 de cada dump em `docs/testing-history.md`.
