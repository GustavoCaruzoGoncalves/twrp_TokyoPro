# NEXT-HARDWARE-TEST — 9.18.0-FULL-DEV

**Flash: NÃO autorizado automaticamente.**

Quando houver autorização explícita:

1. Gates LIVE + backup stock.  
2. Verificar SHA `fab6f91e…`.  
3. Flash só recovery; readback.  
4. Confirmar log: `TokyoPro crypto state=UNENCRYPTED` / `Data: Unencrypted`.  
5. Confirmar **ausência** de página decrypt.  
6. Regressão MTP-FULL critérios + reconnect (menos spin).  
7. ADB + persist RO.  
8. Rollback stock + PIN.

Não testar FBE unlock / wipe / format.
