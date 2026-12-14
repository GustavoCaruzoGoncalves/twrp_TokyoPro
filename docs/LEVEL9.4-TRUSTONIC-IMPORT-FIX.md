# Level 9.4 — import Trustonic correction

## Problema (L9.3)

`ctl.start tokyopro_trustonic_start` → `Could not find 'tokyopro_trustonic_start'`.  
Trustonic services**never registered** no init.

Initial (partial) hypothesis: CRLF in `import` of `mt6765. rc`.

## Causa raiz (confirmada no artefato)

Recovery init (`system/etc/init/hw/init.rc`):

```
import /init.recovery.${ro.hardware}.rc
```

`prop.default`: **`ro.hardware=mt6762`**.

So just **`init.recovery. mt6762.rc`** is loaded.

No L9.3:
- `mt6762. rc` imported only 'smartlog.rc' (without Trustonic).
- `mt6765. rc` had `import /init.recovery. Trustonic.rc` + CRLF — **dead file** on this boot.
- CRLF in other `.rc' also existed in the Ramdisk L9.3 (gate now fails this artifact).

## Correction

1. `init.recovery.mt6762.rc` — import `trustonic.rc` + `tokyopro_diag.rc`; props Trustonic/level 9.4.  
2. `init.recovery.mt6765.rc` — espelho (se `ro.hardware` mudar).  
3. Strip CRLF/BOM em todos os `.rc`/`.sh` relevantes do `recovery/root`.  
4. Gate `tests/level9.4/audit ramdisk rc.py` — fails if CR/BOM or if RC of `${ro. hardware}`not import Trustonic.

`init.recovery. trustonic.rc` and `tokyopro trustonic start.sh` (L9.3): preserved (start without fallible chmod; idempotent script).

## Prova no artefato L9.4

Ramdisk empacotado:
- `mt6762 cr_count=0`
- `import /init.recovery.trustonic.rc` presente
- audit `--image LEVEL9.4-exp.img` → **PASS**
- audit `--image LEVEL9.3-exp.img` → **FAIL** (CRLF + mt6762 sem Trustonic)
