# Level 9.3 — Trustonic startup sequence

## Falha L9.2 (`on fs`)

`init.recovery.trustonic.rc` em L9.2:

```
on fs
    chmod … /dev/mobicore
    …
    chmod... /dev/t-base-tui # DON'T EXIST NO RECOVERY
    …
    start tokyopro trustonic start # NEVER reached
```

Android Init ** Aborts the rest of the action** after failed command.
Evidence L9.2: `ls: /dev/t-base-tui: No such file or directory`; no Trustonic process on boot; script **manual** OK.

‘setprop tokyopro.trustonic.start=1’ also did not materialize stack in the L9.2 test (probable oneshot already “dead”/not engaged after action failure — revalidate on L9.3).

## Sequence L9.3

### init.rc (minimum, no optional chmod)

1. `on early-fs` — mkdir persist/mcRegistry/backup  
2. ‘on fs’ — ‘chmod’ only in the **binaries**; **`start tokyopro trustonic start**
3. `on post-fs` — `start` de novo (idempotente; cobre race de registo)  
4. `on property:tokyopro.trustonic.start=1` — reentrada manual  

### Script (`tokyopro_trustonic_start.sh`)

Best-effort chmod em nodes se existirem (`mobicore`, `mobicore-user`, `t-base-tui`, `rpmb0`).

Order (without duplicate if already running):

1. HIDL allocator `@1.0`  
2. `mcDriverDaemon` (+ drbin stock)  
3. `vendor.trustonic.tee@1.0`  
4. `vendor.trustonic.teeregistry@1.0`  
5. `android.hardware.keymaster@4.0-service.trustonic`  
6. `android.hardware.gatekeeper@1.0`  

** No** defines `keymaster ver'.
**No** writes RPMB/userdata/metadata.

## Criteria

Process up  Post-flash: hwservicemanager + op. KM + TA logs; RPMB/FBE separate.

## Runtime L9.3 (flash 2026-12-11)

**Auto-start failed:** `Could not find 'tokyopro trustonic start' — unregistered services.

Causa: `init.recovery.mt6765.rc` no artefato tinha **CRLF**; linhas

`import /init.recovery.trustonic.rc\r`

make init fail import. The `trustonic.rc` (LF) and script are correct, but ** never carry**.

Manual script: complete sequence OK; TA `teeKeyMaster4` +`open session res 4`.

**Tree:**CR removed from `recovery/root/init.recovery. mt6765.rc` → include in the rebuild Level 9.4.
