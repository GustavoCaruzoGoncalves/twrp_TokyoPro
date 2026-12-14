# Level 9.14 — Próximos passos

## Operacional (já válido)

1. Flash TWRP só no **LK** (`is-userspace: no`).  
2. Entrar com **`fastboot reboot-recovery`** (hífen).  
3. **Nunca** bootar Android com TWRP só em `recovery` (stock `flash_recovery` restaura).

## Bloqueio técnico do teste RW

Auto-start Trustonic em RO ocorre **antes** do ADB. Remount RW no race é tarde.

## Proposta L9.15 (requer auth de código + build)

Sem flash de outras partições; opções mínimas:

1. **Não** auto-iniciar Trustonic; só via `setprop tokyopro.trustonic.start=1` após remount RW manual; **ou**  
2. Prop `tokyopro.persist.allow_rw=1` (só com auth) → mount RW no gate antes do bootstrap.

Depois: repetir observação Mounting/Formatting/HALTED/KM4.

## Fora de escopo até auth

- Gravar `recovery2`  
- Desativar `flash_recovery` no system/vendor  
- Escrita RPMB manual  
