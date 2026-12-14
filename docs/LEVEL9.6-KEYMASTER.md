# Level 9.6 — Keymaster / HIDL

## L9.4 Preserved

- VINTF `android.hardware.keymaster@4.0.xml` (descoberta natural → `keymaster_ver=4.x`)
- No `keymaster ver' forced on props
- Init service `trustonic keymaster` with `interface ... IKeymasterDevice default`
- Unaltered Trustonic binaries (MATCH stock since L9.5)

## O que L9.6 muda

Only environment (persist RO) + lifecycle (init `start`, not oneshot killer).

## Runtime L9.6

** Not tested** (without flash).

It shall not be declared:

- HAL registada;
- Keymaster operation;
- FBE/decrypt.

Future criterion: open session MCP = 0 ==References====External links==
