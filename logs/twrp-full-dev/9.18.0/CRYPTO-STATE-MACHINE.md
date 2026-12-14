# CRYPTO-STATE-MACHINE — 9.18.0

## Estados

| Estado | UI | Flags |
|---|---|---|
| `UNKNOWN` | Data: Encryption status unknown | E=0 D=0 FBE=0 |
| `UNENCRYPTED` | Data: Unencrypted | E=0 D=0 FBE=0 |
| `ENCRYPTED_LOCKED` | Data: Encrypted — Locked | E=1 D=0 FBE=1 |
| `ENCRYPTED_DECRYPTED` | Data: Encrypted — Decrypted | E=1 D=1 FBE=1 (only with EC test; not self) |
| `DETECTION_ERROR` | Data: Encryption detection error | E=0 D=0 FBE=0 |

## Regras

1. `fileencryption` no fstab ≠ FBE ativo.  
2. Mount OK ≠ Decrypted.  
3. Nunca `Is_Encrypted`+`Is_Decrypted` sem estado `ENCRYPTED_DECRYPTED` comprovado.  
4. `encryptable=footer` ≠ FBE.  
5. PIN Android ≠ crypto recovery.  
6. `UNKNOWN` ≠ `UNENCRYPTED`.  
7. Contradiction (prop encrypted without marketers) → `DETECTION ERROR'.
8. Each decision records 'tokyopro.crypto.reasons'.

## Implementation

- `TWPartition::Apply_Honest_Crypto_Status()` em `partition.cpp`  
- Substitui chamada cega a `Set_FBE_Status()` no path mount-ok de `/data`  
- ‘Set Crypto State()’ ceases to force ‘encrypted’
- Props: `tokyopro.crypto.state`, `tw_crypto_display`  
- No password screen if `TW IS ENCRYPTED=0` / `TW CRYPTO PWTYPE=0`
- `tokyopro_fbe_unlock` permanece **REFUSED**

## Testes offline

`tests/crypto_state_machine_sim.py` — **8/8 PASS**
