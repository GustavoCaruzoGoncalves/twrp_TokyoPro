# Level 9.5 — Keymaster e HIDL

## O que já funciona

- Descoberta VINTF: `keymaster_ver=4.x` via fragmento  
  `/vendor/etc/vintf/manifest/android.hardware.keymaster@4.0.xml`  
  (recovery.log L9.4 / L9.5).
- Binário KM Trustonic = stock (hash MATCH).
- Após restart manual: processo  
  `android.hardware.keymaster@4.0-service.trustonic` **vivo** (PID 632), com `libMcClient` / `libkeymaster4` / `android.hardware.keymaster@4.0.so` mapeados.

## O que falha

1. **Open session MCP res 4** imediatamente após banner `teeKeyMaster4` — a TA chega a logar versão, mas a sessão NWd↔SWd não completa.
2. **`fscrypt_initialize_systemwide_keys` falha ×3** — coerente com HAL sem capacidade criptográfica real.
3. **Registro HIDL não comprovado:** `lshal` e `dumpsys` ausentes na recovery; `service list` sem entradas keymaster/trustonic. Processos em `binder_ioctl_write_read` / sleep **não** provam `registerAsService` bem-sucedido perante um cliente FBE.

## Ordem: TEE vs HIDL

| Etapa | Estado |
|-------|--------|
| Processo KM sobe | Sim (após restart) |
| TA banner no `tee_log` | Sim |
| Open session OK | **Não** (res 4) |
| HAL útil para FBE | **Não** |
| hwservicemanager running | Sim (PID 322) |

A dependência TEE **não** está disponível de forma utilizável; discutir HIDL “completo” é prematuro até `open session` retornar 0.

## Init vs script

`init.recovery.trustonic.rc` declara `interface android.hardware.keymaster@4.0::IKeymasterDevice default` no serviço `trustonic_keymaster`, mas o boot usa o agregador oneshot que lança o binário via shell. O binário stock **deve** auto-registar; sem ferramenta HIDL na recovery, o registo permanece **não verificado**.

## SELinux

`getenforce` / enforce = **Permissive**. AVC observados não explicam a falha MCP (permissive=1). Não é a causa raiz.

## Recomendação

Antes de forçar versões ou simular respostas: (1) persist montado corretamente; (2) serviços Trustonic como `service` init estáveis (não oneshot agregador); (3) cliente mínimo HIDL ou log `registerAsService` para provar o manager.
