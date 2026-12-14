# Level 9.8 — mcRegistry (potential writing)

## Quem inicializa

1. **init** `tee.rc` (`on post-fs`): mkdir `mcRegistry`/`backup`, `export MC_AUTH_TOKEN_PATH`, **`start mobicore`**.  
2. **`mcDriverDaemon`**(`-P1 .../mcRegistry`, user `system`, class core, not oneshot).
3. After crypt: symlink `authtokcont` → `/data/vendor/mcRegistry/`.

## Static evidence (daemon = MATCH stock)

Symbols/strings present (

- Leitura: `mcRegistryReadAuthToken`, `Found AuthToken`, `Store_%1X.tf`
- Writing: `mcRegistry store So.*`, `fwrite error`, `cleanupSP` / `cleanupTrustlet`

## Evidence runtime stock

- Persist **RW** mounted before/during use by daemon.
- Keymaster Kinibi used by vold  **Completed** in stock (other than FBE HAL would fail as in TWRP).
- ** No** we captured 'open(O RDWR)' passive (without safe root/strace).

## Classification

| Level | Statement |
|-------|-----------|
| Comprovado | Stock uses path `--P1' in persist RW; binary daemon contains store/fwrite |
| Inferido | Safe mounting requires ability to upgrade Store on host FS |
| Not proven | Which exact bytes were written on this boot |

We did not manually provoke mcRegistry store.
