# Level 9.17 — Store comparison

## Hashes observados

| Momento | Size | SHA-256 (prefix) | Nota |
|---------|------|------------------|------|
| L9.11 pós-stock (RO) | 4096 | `2ea75d5a…` | referência stock |
| L9.16 baseline | 18432 | `fa35c16d…` | pós-format TWRP |
| L9.17 pré-fix | 4096 | `864c6355…` | sessão 9.15.3 |
| 9.17 auth boot1 settled | 18432 | `6e9029f0…` | format neste boot |
| 9.17.1 bootA settled | 4096 | `18c74729…` | user system + auth |
| 9.17.1 bootB | 18432 | `ce457ecc…` | **reformat** de novo |

## Header SFS4

Stock 4096 e TWRP live compartilham:

- Magic `SFS4`
- Campos iniciais `(4, 1, 1, 0)` / `0004 1828`
- Payload criptografado distinto a partir de `0x10`

## Conclusão parcial

Presença de ficheiro SFS4 no host **não** implica montagem SWd.  
Cada boot TWRP rejeita o Store do boot anterior (`failed to mount` → `corrupted` → `formatted`), com ou sem `MC_AUTH_TOKEN_PATH` e com `user system`.
