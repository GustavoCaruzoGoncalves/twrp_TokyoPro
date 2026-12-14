# Level 9.11 — Stock vs TWRP L9.6

| Componente | Android STOCK | TWRP L9.6 |
|------------|---------------|-----------|
| OS | Android 10 user | Recovery omni eng |
| Persist | **RW** `mmcblk0p22` | **RO** `mmcblk0p22` (quando gate OK) |
| Trustonic | running + Kinibi KM4 | problemático / gate pode abortar |
| Store_1.tf no disco | = estado lido RO pós-stock: **4096** / `2ea75d5a…` | mesma partição (RO) |
| authtokcont | 152 / `1b708f7b…` (SHA só medido em recovery) | idem |
| Daemon binário | MATCH | MATCH |
| `--P1` | `/mnt/vendor/persist/mcRegistry` | igual |
| `-r` | lista stock completa | lista reduzida + 0715/0717 |
| Auth path | também `/data/vendor/mcRegistry` pós-crypto | persist/backup |
| SELinux | enforcing | permissive |
| Gate L9.6 | n/a | **exige Store==18432** → **FAIL** no estado atual |

## Gate L9.6 (impacto novo)

`tokyopro_persist_mount.sh`:

```
EXPECT_STORE_BYTES=18432
… se tamanho ≠ 18432 → fail → ready≠1 → trustonic_start ABORT
```

Observado em L9.11 com persist já montada RO: `tokyopro.persist.ready=0`, `source=unknown` — consistente com falha do gate após mudança do Store (ou props não setados neste boot).

**Consequência:** mesmo com persist física RO correta, o bootstrap Trustonic L9.6 **recusa** arrancar enquanto o gate estiver cravado em 18432.

## Permissões / owner

Iguais nas inspeções: `0600 system:system` para Store e authtok.

## Não assumir

- RW como **única** causa do TEE HALTED histórico  
- Que 4096 B é “válido para SWd” só por existir (stock funcionou **com** esse estado no host — forte indício de validade **para o stock**, não prova de montagem SWd sob RO)
