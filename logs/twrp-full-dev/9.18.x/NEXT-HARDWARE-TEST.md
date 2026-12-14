# NEXT-HARDWARE-TEST — aguarda autorização explícita

## NÃO executar automaticamente

### Pré-requisitos
1. Autorização escrita para flash da 9.18.1 **ou** fastboot boot.
2. Stock recovery + script de rollback prontos.
3. Confirmar PIN/Trustonic baseline ainda válida.

### Plano proposto (quando autorizado)
1. `fastboot boot` 9.18.1 (preferível a flash permanente).
2. Smoke: GUI, touch, ADB, MTP, exclusive-open, reconnect.
3. Crypto props: deve reportar UNENCRYPTED honestamente.
4. Listar partições; **não** backup userdata completo na primeira passagem.
5. Backup selectivo boot (para /sdcard) + verify SHA — só se autorizado.
6. ZIP TEST-ONLY via Install — só se autorizado (pacote não escreve partições).
7. Sideload TEST-ONLY — só se autorizado.
8. **Nunca** nesta ronda: GSI flash, Format Data, persist write, FBE convert.
9. Rollback stock + `POST-*-ROLLBACK-PIN` checklist.

### Explicitamente fora de escopo até nova missão
- Instalar GSI Android 17
- Tratar GSI ZIP como instalador TWRP
- Unlock FBE / CE
