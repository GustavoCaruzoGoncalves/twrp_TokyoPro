# Procedimento de recuperação / reconexão

## Se o aparelho sumiu do PC

1. Segurar **Power** 15–20 segundos.
2. Remover e reinserir o cabo USB em porta USB 2.0 traseira se possível.
3. Tentar modos:
   - **Fastboot (LK):** Power + **Vol−**
   - **Recovery:** Power + **Vol+**
   - **Sistema:** Power curto após desligar
4. No PC: `powershell -File scripts/identify-device.ps1`

## Regras absolutas

- Nunca `fastboot erase` / `format` / `flashing lock` / `oem lock`
- Nunca flashar `preloader`, `lk`, `lk2`, `tee*`, `nvram`, `nvdata`, `nvcfg`, `seccfg`, `persist`, `proinfo`
- Não usar `fastboot reboot recovery` até existir recovery conhecida boa
- Preferir `fastboot boot <img>` antes de qualquer flash

## Se precisar de dump sem sistema

1. Instalar drivers USB MTK + UsbDk (Windows) conforme mtkclient.
2. Aparelho em BROM/preloader.
3. Somente leitura, exemplo:

```text
python mtk.py r boot,recovery,vbmeta artifacts/stock_boot.img,artifacts/stock_recovery.img,artifacts/stock_vbmeta.img
```

4. Registrar SHA-256 de cada dump em `docs/testing-history.md`.
