# ADB-SIDELOAD-ANALYSIS — 9.18.x

## Código

- `twrpinstall/adb_install.cpp` → `twrp_sideload`
- USB config `sideload`; FUSE sideload host path
- Após recepção chama `TWinstall_zip`
- Interação MTP: sideload muda config USB — risco de conflito com MTP (já estabilizado em 9.17.13/9.18.0 reconnect)

## Fluxo auditado (HOST)

1. Recepção → staging  
2. SHA-256  
3. Validação estrutura ZIP  
4. Hand-off conceptual ao installer  
5. **Sem** escrita em `/dev/block/*`

## Estado

| Item | Classificação |
|---|---|
| Implementação base TWRP | Presente |
| Testes offline | PASS (simulador) |
| Teste em aparelho | **NOT TESTED** / proibido nesta fase |
