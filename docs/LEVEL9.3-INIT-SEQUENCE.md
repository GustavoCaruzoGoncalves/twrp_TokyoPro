# Level 9.3 — sequência de inicialização Trustonic

## Falha L9.2 (`on fs`)

`init.recovery.trustonic.rc` em L9.2:

```
on fs
    chmod … /dev/mobicore
    …
    chmod … /dev/t-base-tui    # NÃO EXISTE no recovery
    …
    start tokyopro_trustonic_start   # NUNCA alcançado
```

Init Android **aborta o restante da action** após comando falho.  
Evidência L9.2: `ls: /dev/t-base-tui: No such file or directory`; nenhum processo Trustonic no boot; script **manual** OK.

`setprop tokyopro.trustonic.start=1` também não materializou stack no teste L9.2 (provável oneshot já “morto”/não engatado após action falha — validar de novo em L9.3).

## Sequência L9.3

### init.rc (mínimo, sem chmod opcional)

1. `on early-fs` — mkdir persist/mcRegistry/backup  
2. `on fs` — `chmod` só nos **binários**; **`start tokyopro_trustonic_start`**  
3. `on post-fs` — `start` de novo (idempotente; cobre race de registo)  
4. `on property:tokyopro.trustonic.start=1` — reentrada manual  

### Script (`tokyopro_trustonic_start.sh`)

Best-effort chmod em nodes se existirem (`mobicore`, `mobicore-user`, `t-base-tui`, `rpmb0`).

Ordem (sem duplicar se já running):

1. HIDL allocator `@1.0`  
2. `mcDriverDaemon` (+ drbin stock)  
3. `vendor.trustonic.tee@1.0`  
4. `vendor.trustonic.teeregistry@1.0`  
5. `android.hardware.keymaster@4.0-service.trustonic`  
6. `android.hardware.gatekeeper@1.0`  

**Não** define `keymaster_ver`.  
**Não** escreve RPMB/userdata/metadata.

## Critério

Processo up ≠ HAL funcional. Pós-flash: hwservicemanager + op. KM + logs TA; RPMB/FBE separados.

## Runtime L9.3 (flash 2026-12-11)

**Auto-start falhou:** `Could not find 'tokyopro_trustonic_start'` — serviços não registados.

Causa: `init.recovery.mt6765.rc` no artefato tinha **CRLF**; linhas

`import /init.recovery.trustonic.rc\r`

fazem o init falhar o import. O `trustonic.rc` (LF) e o script estão corretos, mas **nunca carregam**.

Script manual: sequência completa OK; TA `teeKeyMaster4` + `open session res 4`.

**Árvore:** CR removidos de `recovery/root/init.recovery.mt6765.rc` → incluir no rebuild Level 9.4.
