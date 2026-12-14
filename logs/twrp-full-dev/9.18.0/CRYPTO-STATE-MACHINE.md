# CRYPTO-STATE-MACHINE — 9.18.0

## Estados

| Estado | UI | Flags |
|---|---|---|
| `UNKNOWN` | Data: Encryption status unknown | E=0 D=0 FBE=0 |
| `UNENCRYPTED` | Data: Unencrypted | E=0 D=0 FBE=0 |
| `ENCRYPTED_LOCKED` | Data: Encrypted — Locked | E=1 D=0 FBE=1 |
| `ENCRYPTED_DECRYPTED` | Data: Encrypted — Decrypted | E=1 D=1 FBE=1 (só com prova CE; não auto) |
| `DETECTION_ERROR` | Data: Encryption detection error | E=0 D=0 FBE=0 |

## Regras

1. `fileencryption` no fstab ≠ FBE ativo.  
2. Mount OK ≠ Decrypted.  
3. Nunca `Is_Encrypted`+`Is_Decrypted` sem estado `ENCRYPTED_DECRYPTED` comprovado.  
4. `encryptable=footer` ≠ FBE.  
5. PIN Android ≠ crypto recovery.  
6. `UNKNOWN` ≠ `UNENCRYPTED`.  
7. Contradição (prop encrypted sem markers) → `DETECTION_ERROR`.  
8. Cada decisão regista `tokyopro.crypto.reasons`.

## Implementação

- `TWPartition::Apply_Honest_Crypto_Status()` em `partition.cpp`  
- Substitui chamada cega a `Set_FBE_Status()` no path mount-ok de `/data`  
- `Set_Crypto_State()` deixa de forçar `encrypted`  
- Props: `tokyopro.crypto.state`, `tw_crypto_display`  
- Sem ecrã de senha se `TW_IS_ENCRYPTED=0` / `TW_CRYPTO_PWTYPE=0`  
- `tokyopro_fbe_unlock` permanece **REFUSED**

## Testes offline

`tests/crypto_state_machine_sim.py` — **8/8 PASS**
