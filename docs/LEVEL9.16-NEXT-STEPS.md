# Level 9.16 — Next steps (L9.17)

## Priority 1 — STH2 partition persistence 1

Every boot: mount fails → **format success** → Store rewritten.
Investigating without changing `-r`/`-P1` blindly:

- post-format sync/flush;
- ordem mount RW vs daemon vs kernel `tee_log`;
- if Store 4096 vs 18432 is mountable;
- comparison with Android stock (same Store).

## Prioridade 2 — FBE CE

- Test UI of credentials with PIN/owner's standard (explicit auth);
- Distinguishing EN already accessible vs EC.

## Priority 3 — KM non-destructive operation

- Bring `lshal` or minimum HIDL client of **consult**;
- Provar getHardwareInfo / properties sem gerar chaves.

## Prioridade 4 — Hygiene

- Desabilitar/isolar `keystore2` crash-loop na recovery;
- Padronizar reboot de teste: sempre LK `reboot-recovery` + settle.

* * No** create new build by nomenclature only. New trial only with minimal correction of the STH2 reformat.
