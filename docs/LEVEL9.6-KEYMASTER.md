# Level 9.6 — Keymaster / HIDL

## Preservado do L9.4

- VINTF `android.hardware.keymaster@4.0.xml` (descoberta natural → `keymaster_ver=4.x`)
- Sem `keymaster_ver` forçado em props
- Serviço init `trustonic_keymaster` com `interface ... IKeymasterDevice default`
- Binários Trustonic inalterados (MATCH stock desde L9.5)

## O que L9.6 muda

Apenas ambiente (persist RO) + lifecycle (init `start`, não oneshot killer).

## Runtime L9.6

**Não testado** (sem flash).

Não se declara:

- HAL registada;
- operação Keymaster;
- FBE/decrypt.

Critério futuro: open session MCP = 0 **e** evidência HIDL real **antes** de FBE.
