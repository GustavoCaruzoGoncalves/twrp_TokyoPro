# Level 9.4 — correção do import Trustonic

## Problema (L9.3)

`ctl.start tokyopro_trustonic_start` → `Could not find 'tokyopro_trustonic_start'`.  
Serviços Trustonic **nunca registados** no init.

Hipótese inicial (parcial): CRLF em `import` de `mt6765.rc`.

## Causa raiz (confirmada no artefato)

Recovery init (`system/etc/init/hw/init.rc`):

```
import /init.recovery.${ro.hardware}.rc
```

`prop.default`: **`ro.hardware=mt6762`**.

Portanto só **`init.recovery.mt6762.rc`** é carregado.

No L9.3:
- `mt6762.rc` importava apenas `smartlog.rc` (sem Trustonic).
- `mt6765.rc` tinha `import /init.recovery.trustonic.rc` + CRLF — **ficheiro morto** neste boot.
- CRLF noutros `.rc` também existia no ramdisk L9.3 (gate agora falha nesse artefato).

## Correção

1. `init.recovery.mt6762.rc` — import `trustonic.rc` + `tokyopro_diag.rc`; props Trustonic/level 9.4.  
2. `init.recovery.mt6765.rc` — espelho (se `ro.hardware` mudar).  
3. Strip CRLF/BOM em todos os `.rc`/`.sh` relevantes do `recovery/root`.  
4. Gate `tests/level9.4/audit_ramdisk_rc.py` — falha se CR/BOM ou se o RC de `${ro.hardware}` não importar Trustonic.

`init.recovery.trustonic.rc` e `tokyopro_trustonic_start.sh` (L9.3): preservados (start sem chmod falível; script idempotente).

## Prova no artefato L9.4

Ramdisk empacotado:
- `mt6762 cr_count=0`
- `import /init.recovery.trustonic.rc` presente
- audit `--image LEVEL9.4-exp.img` → **PASS**
- audit `--image LEVEL9.3-exp.img` → **FAIL** (CRLF + mt6762 sem Trustonic)
