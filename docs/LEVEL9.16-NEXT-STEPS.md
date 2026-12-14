# Level 9.16 — Próximos passos (L9.17)

## Prioridade 1 — Persistência STH2 partition 1

Todo boot: mount falha → **format sucesso** → Store reescrito.  
Investigar sem mudar `-r`/`--P1` às cegas:

- sync/flush pós-format;
- ordem mount RW vs daemon vs kernel `tee_log`;
- se Store 4096 vs 18432 é montável;
- comparação com Android stock (mesmo Store).

## Prioridade 2 — FBE CE

- Testar UI de credencial com PIN/padrão do proprietário (auth explícita);
- Distinguir DE já acessível vs CE.

## Prioridade 3 — KM operação não destrutiva

- Trazer `lshal` ou cliente HIDL mínimo de **consulta**;
- Provar getHardwareInfo / properties sem gerar chaves.

## Prioridade 4 — Hygiene

- Desabilitar/isolar `keystore2` crash-loop na recovery;
- Padronizar reboot de teste: sempre LK `reboot-recovery` + settle.

**Não** criar build novo só por nomenclatura. Nova experimental só com correção mínima do reformat STH2.
