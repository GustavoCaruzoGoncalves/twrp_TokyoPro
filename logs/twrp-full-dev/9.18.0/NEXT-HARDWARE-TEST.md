# NEXT-HARDWARE-TEST — 9.18.0-FULL-DEV

**Flash: NOT automatically authorized. **

where there is explicit authorisation:

1. Gates LIVE + backup stock.  
2. Verificar SHA `fab6f91e…`.  
3. Flash only recovers; readback.
4. Confirm log: `TokyoPro crypto state=UNENCRYPTED` / `Data: Unencrypted`.
5. Confirm **absence** of decrypt page.
6. MTP-FULL regression criteria + reconnect (less spin).
7. ADB + persist RO.  
8. Rollback stock + PIN.

Do not test FBE unlock / wipe / format.
