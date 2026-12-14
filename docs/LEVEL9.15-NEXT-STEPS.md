# Level 9.15 — Próximos passos (flash = auth separada)

## Esta etapa NÃO faz flash

A recovery no aparelho continua **L9.12**. Imagem L9.15 é só experimental no host.

## Procedimento de teste em hardware (após autorização de flash)

Atenção: o Android stock restaura recovery via `init.svc.flash_recovery`.  
**Não** inicializar Android stock entre o flash e o boot da TWRP.

1. Com Android stock ainda acessível: `adb reboot bootloader`
2. Confirmar LK fastboot (`is-userspace: no`) e serial
3. `fastboot flash recovery builds/experimental/twrp-TokyoPro-LEVEL9.15-exp.img`
4. Readback / SHA da partição recovery
5. **`fastboot reboot-recovery`** (hífen; funciona neste LK)
6. **Não** usar `fastboot reboot recovery`
7. **Não** `fastboot reboot` para Android

### Smoke esperado

- `ro.twrp.tokyopro.level=9.15-exp`
- `tokyopro.persist.rw=1` **antes**/junto do bootstrap (log `tokyopro_ctl`)
- `tokyopro.tee.bootstrap_authorized=1`
- `init.svc.mobicore=running` sem format fail por RO
- Sem HALTED precoce por persist RO
- `tee.swd` / `tee.km` só 1 com evidência real

## Candidatos L9.16+

- Validação runtime SWD/KM em hardware
- Observar se Secure World completa Mounting/format com RW desde o início
- Nunca restaurar Store a partir de host sem auth explícita
