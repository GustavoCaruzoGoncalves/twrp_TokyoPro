# Integração Trustonic no TWRP — TokyoPro

**Atualizado:** 2026-12-11  
**Objetivo:** descriptografia FBE **legítima** de userdata gerada pelo Android stock, no recovery  
**Fora de escopo:** bypass, força bruta, apagar chaves, formatar data “para liberar”  

Relacionados: `docs/trustonic-stock-inventory.md`, `docs/LEVEL8-STATUS.md`, `docs/trustonic-fbe-investigation.md`

---

## 1. Por que agora

Antes do restore, userdata estava sem FS válido e vendor lógico degradado — decrypt era impossível de validar.  
Hoje:

- Stock `v4FBP-0` bootável
- Trustonic **funcional no Android** (`mobicore`, `tee-1-0`, `teeregistry-1-0`, `gatekeeperd`)
- Userdata **nova** (wipe autorizado no restore) → chaves FBE criadas pelo stack stock
- Level 8 já embute subset Trustonic no ramdisk (**serviços disabled**)

Cenário ideal para integração mínima e testes reais **sem** inventar crypto.

---

## 2. O que o stock faz (amostra viva 2026-12-11)

| Item | Valor observado |
|------|-----------------|
| `ro.crypto.type` | `file` |
| `ro.crypto.state` | `encrypted` |
| `ro.crypto.volume.filenames_mode` | `aes-256-cts` |
| fstab userdata | `f2fs` + `fileencryption=aes-256-xts` |
| `init.svc.mobicore` | running |
| `init.svc.tee-1-0` | running |
| `init.svc.teeregistry-1-0` | running |
| `init.svc.gatekeeperd` | running |
| `ro.hardware.kmsetkey` (TWRP/prop tree) | `trustonic` |
| HAL Keymaster | Trustonic 4.0 no vendor stock (inventário) |

**Nota:** fstab stock **não** escreve `:aes-256-cts:v2` explicitamente; TWRP L6 usa `aes-256-xts:aes-256-cts:v2` com base em props runtime. Alinhar com cuidado na L9 — validar qual policy a userdata **atual** realmente usa (`fscrypt` dump / TWRP log).

---

## 3. O que o TWRP tem hoje

### Level 6 (instalado)
- Flags FBE BoardConfig + fstab
- Soft/keymaster genérico do tree TWRP
- Nodes kernel: `/dev/mobicore`, `/dev/mobicore-user` (DTB)
- **Sem** `mcDriverDaemon` / HAL Trustonic no ramdisk
- Resultado histórico: `Keymaster_Ver::Using keymaster version ''` → decrypt falha

### Level 8 (não instalado)
Empacotado em `recovery/root/vendor/` (~6 MiB):

- `mcDriverDaemon`
- `android.hardware.keymaster@4.0-service.trustonic`
- `android.hardware.gatekeeper@1.0-service`
- `vendor.trustonic.tee@1.0-service` / `teeregistry`
- `libMcClient.so`, `libTEECommon.so`, `kmsetkey.trustonic.so`, `libMcGatekeeper.so`, keymaster4 libs
- `app/mcRegistry/` (subset de TAs presentes no vendor)
- `init.recovery.trustonic.rc` — **todos `disabled`**

OEM `trustonic.rc` lista TAs **ausentes** neste vendor (DRM/fp/etc.) — L8 carrega só TAs existentes (`020f`, `0512`, …). Ver `LEVEL8-STATUS.md`.

---

## 4. Lacunas (stock Android vs recovery)

| Camada | Stock | TWRP L6 | TWRP L8 |
|--------|-------|---------|---------|
| Kernel mobicore nodes | sim | sim | sim |
| mcDriverDaemon | sim | não | sim (off) |
| Keymaster 4.0 Trustonic | sim | não | sim (off) |
| hwservicemanager / HIDL | completo | parcial TWRP | a validar NEEDED |
| `/data` + `/data/vendor/mcRegistry` | sim | data cifrada/indisponível | dirs criados no init; persistência limitada |
| `/mnt/vendor/persist/mcRegistry` | persist OEM | pode não montar | mkdir no init |
| SELinux | enforcing tipicamente | recovery permissive/`u:r:recovery:s0` | serviços com seclabel recovery |
| keystore / vold / fscrypt userspace | completo | TWRP crypto | depende de HAL up |

Bibliotecas Trustonic **no ramdisk ≠ decrypt**. Falta cadeia: daemon → TEE → Keymaster HAL → TWRP fscrypt.

---

## 5. Arquitetura mínima isolada (alvo)

Não subir “class core” Android inteiro.

```
[kernel /dev/mobicore*]
        ↑
[mcDriverDaemon + TAs essenciais]
        ↑
[vendor.trustonic.tee / teeregistry]  (se exigido pelo KM)
        ↑
[android.hardware.keymaster@4.0-service.trustonic]
        ↑
[hwservicemanager + libs HIDL já no TWRP]
        ↑
[TWRP decrypt / fscrypt policy alinhada]
```

Gatekeeper: necessário para verify lockscreen **se** o fluxo TWRP pedir; pode ficar fase 2 se decrypt de volume não depender dele.

### Passos de ativação (após flash autorizado L8/L9)

1. Boot recovery; ADB; **não** auto-start.
2. Confirmar nodes: `ls -l /dev/mobicore*`.
3. `setprop ctl.start mobicore` → logcat/`dmesg`; processo vivo.
4. Subir hwservicemanager se ainda não estiver.
5. `setprop ctl.start trustonic_keymaster` (e tee/registry se KM falhar sem eles).
6. Inspecionar `getprop` / logs TWRP `keymaster_ver`.
7. Tentativa **Mount/Decrypt** userdata — se UI pedir format: **cancelar**.
8. Se montar: listar `/data` (nomes cifrados vs plaintext conforme policy).

Qualquer crash → `ctl.stop` e restore L6.

---

## 6. Compatibilidade kernel

Kernel do recovery = prebuilt IvanIsOK/`k62v1` (não o boot stock bit-a-bit).  
Evidência positiva: nodes Trustonic já aparecem no L5/L6.  
Risco residual: ioctls/ABI se `mcDriverDaemon` stock esperar versão de driver diferente — só runtime L8 dirá.

Comparar strings DTB stock boot vs prebuilt recovery (`mobicore` / `trustonic`) antes do flash (checklist L9-prep).

---

## 7. Alinhamento FBE com stock

| Fonte | fileencryption |
|-------|----------------|
| Vendor fstab stock | `aes-256-xts` |
| Prop filenames | `aes-256-cts` |
| TWRP fstab atual | `aes-256-xts:aes-256-cts:v2` |

Plano:
1. No Android: coletar `fileencryption` real da userdata (se ferramenta disponível) / logs first-boot.
2. No TWRP L9-prep: manter policy 2 **ou** A/B test de flags em builds separados — **sem** wipe.
3. Documentar qual combinação monta a userdata stock atual.

---

## 8. Critérios de sucesso (decrypt)

| Nível | Critério |
|-------|----------|
| T0 | mobicore sobe sem matar recovery |
| T1 | keymaster_ver reporta 4.0 / não vazio |
| T2 | TWRP não pede format ao abrir Data |
| T3 | `/data` monta; listagem coerente com FBE |
| T4 | Backup de pacote app ou `/data/media` (se aplicável) funciona |

Só T3+ permite marcar decrypt como **Confirmado** na matriz.

---

## 9. O que não fazer

- `twrp format data` “para testar crypto”
- Iniciar todos os `vendor/etc/init/*.rc` stock
- Flash de `vendor`/`super` para “consertar” TWRP
- Misturar Microtrust (`teei_daemon`) — HW é Trustonic
- Declarar L8 OK só porque o ZIP/ramdisk contém `.so`

---

## 10. Level 9-prep — runtime (2026-12-11)

Relatório completo: `docs/LEVEL9-HARDWARE-VALIDATION.md`

| Camada | Resultado |
|--------|-----------|
| Flash recovery | OK |
| Smoke / paridade L6 | OK |
| `mcDriverDaemon` | OK via exec direta; `ctl.start` falha (label `rootfs`) |
| tee / teeregistry HIDL | **Falha** — falta `libhidlmemory.so` |
| keymaster Trustonic | **Falha** — ABI `PureSoftKeymasterContext` / `libkeymaster4.so` |
| gatekeeper | Processo sobe; utilidade para FBE não comprovada |
| FBE decrypt | **Falha** — `keymaster_ver=''`, fscrypt keys fail |
| RPMB | Erros `open session res 4` com daemon ativo |

## 11. Level 9.1 (build experimental, 2026-12-11)

Relatório: `docs/LEVEL9.1-STATUS.md` · imagem `LEVEL9.1-exp.img` (`18c21881…f17d`) **não flashada**.

| Item | Estado |
|------|--------|
| `libhidlmemory` + memory/allocator HIDL stock | Empacotado; live link OK |
| PureSoft/portable ABI = VNDK-29/stock | Empacotado; KM Trustonic sobe; TA `teeKeyMaster4` |
| SELinux `file_contexts` → `system_file` | No tree; prefer `setprop tokyopro.trustonic.start 1` |
| RPMB | Erros res 4 / -16 (RO only); pendente |
| FBE decrypt | Ainda não (retest pós-flash) |

## 12. Próximas ações

1. Flash L9.1 com autorização (só `recovery`).  
2. `setprop tokyopro.trustonic.start 1` → validar `keymaster_ver` / fscrypt.  
3. Investigar RPMB session (sem escrita).  
4. Retestar decrypt **sem** wipe.
