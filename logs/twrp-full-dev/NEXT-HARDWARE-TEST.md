# NEXT-HARDWARE-TEST — Full Dev

**Estado:** **nenhum** teste físico autorizado nesta fase.

## Quando houver candidata 9.18.x offline PASS

Autorização futura deverá limitar-se a:

1. Backup stock + hash.  
2. Flash **só** recovery.  
3. Readback.  
4. Smoke: GUI/Touch/ADB/MTP regressão (FULL critérios).  
5. Testes pontuais do âmbito da build (ex.: detecção `unencrypted` sem prompt; backup dry se autorizado).  
6. **Rollback stock obrigatório.**  
7. Android + Magisk + Trustonic + TEE + PIN.

## Explicitamente fora até auth dedicada

- Ativar FBE / wipe userdata / vendor FOTA crypto.  
- Format Data.  
- Persist RW / Store / RPMB.  
- Multi-flash experimental.

## Hipótese FBE em hardware

Só faz sentido **depois** de o OS reportar `ro.crypto.state=encrypted` com DE/CE reais.  
No baseline atual, um teste de “pedir senha” **deve falhar a premissa** (não há o que desbloquear em fscrypt).
