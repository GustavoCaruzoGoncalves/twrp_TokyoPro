# NEXT-HARDWARE-TEST — Full Dev

* *State:** **No authorized physical test at this stage.

## When there is candidate 9.18.x offline PASS

Future authorisation should be limited to:

1. Backup stock + hash.  
2. Flash**recovery.
3. Readback.  
4. Smoke: GUI/Touch/ADB/MTP regression (FULL criteria).
5. Specific tests of build scope (e.g. detection `unencrypted` without prompt; backup dry if authorized).
6. **Rollback compulsory stock. **
7. Android + Magisk + Trustonic + TEE + PIN.

## Explicitly out until dedicated auth

- Ativar FBE / wipe userdata / vendor FOTA crypto.  
- Format Data.  
- Persist RW / Store / RPMB.  
- Multi-flash experimental.

## FBE hypothesis in hardware

It only makes sense after OS reports `ro.crypto. state=encrypted` with real DE/CE.
In the current baseline, a “ask password” test **must fail the premise** (there is nothing to unlock in fscrypt).
