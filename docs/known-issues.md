# Problemas conhecidos

## Sessão 2026-12-11

### Aparelho offline após `fastboot reboot recovery`

Durante a auditoria, um script de diagnóstico executou por engano:

```text
fastboot reboot recovery
```

O comando foi aceito (`OKAY`). Em seguida o TokyoPro (`EYDYTOAQAYLROBWO`) deixou de aparecer em `adb` e `fastboot`.

Guia XDA da porta IvanIsOK alerta explicitamente para **não** usar `fastboot reboot recovery` se a recovery puder falhar; recomenda `fastboot reboot` + Vol+.

**Recuperação sugerida (manual no aparelho):**

1. Segurar Power ~15–20 s para forçar desligamento/reboot.
2. Entrar em fastboot do bootloader: Power + Vol−.
3. Alternativa: Power + Vol+ (recovery/stock).
4. Se só BROM/preloader: usar mtkclient somente para **leitura** até haver backup.

### C: sem espaço para sync AOSP

~22 GiB livres. Usar D: ou F:.

### WSL requer reboot

Componentes WSL/VMP instalados; reboot do host necessário antes de sync/build.

### Device tree legado (Omni 9) obsoleto

Incompatível com header v2 / vendor Q / evidências do hardware real.

### `fastboot fetch` indisponível

Impossível puxar `boot.img` direto do fastbootd atual.
