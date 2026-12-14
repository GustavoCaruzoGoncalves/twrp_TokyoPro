# Level 9.8 — mcRegistry (escrita potencial)

## Quem inicializa

1. **init** `tee.rc` (`on post-fs`): mkdir `mcRegistry`/`backup`, `export MC_AUTH_TOKEN_PATH`, **`start mobicore`**.  
2. **`mcDriverDaemon`** (`--P1 …/mcRegistry`, user `system`, class core, não oneshot).  
3. Após crypto: symlink `authtokcont` → `/data/vendor/mcRegistry/`.

## Evidência estática (daemon = MATCH stock)

Símbolos/strings presentes (≠ prova de chamada em cada boot):

- Leitura: `mcRegistryReadAuthToken`, `Found AuthToken`, `Store_%1X.tf`
- Escrita: `mcRegistry store So.*`, `fwrite error`, `cleanupSP` / `cleanupTrustlet`

## Evidência runtime stock

- Persist **RW** montada antes/durante o uso pelo daemon.  
- Keymaster Kinibi usado por vold ⇒ secure FS/`--P1` **completou** no stock (caso contrário FBE HAL falharia como na TWRP).  
- **Não** capturámos `open(O_RDWR)` passivo (sem root/strace seguro).

## Classificação

| Nível | Afirmação |
|-------|-----------|
| Comprovado | Stock usa path `--P1` em persist RW; daemon binário contém store/fwrite |
| Inferido | Montagem segura exige capacidade de atualizar Store no host FS |
| Não comprovado | Quais bytes exatos foram escritos neste boot |

Não provocámos `mcRegistry store` manualmente.
