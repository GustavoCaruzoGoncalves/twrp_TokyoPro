# Level 9.8 — Store_1.tf comparação

## Hashes de referência (RO sob TWRP, pré-L9.8)

`d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe` (18432 B)

## Stock live

**Não obtido** — shell sem permissão; `adb root` bloqueado em user build.

## Tentativa pós-stock (`logs/…/09-store-ro-via-recovery.txt`)

`adb reboot recovery` → **não** entrou em TWRP L9.6 (`ro.twrp.tokyopro.level` vazio).  
Após ~3 min o ADB voltou em **Android stock** com persist **RW**; shell sem permissão → `sha256sum` do Store **ausente** (`CHANGED_OR_MISSING` = não medido).  
Leitura RO do Store após boot stock **não** concluída (precisa TWRP L9.6 recovery-only).

## Conclusão parcial

- Não há prova nesta etapa de que o Store **mudou** ou **não mudou** durante o boot stock.  
- Dado em falta: hash RO do Store imediatamente após boot stock (via TWRP/root autorizado, sem escrita).
