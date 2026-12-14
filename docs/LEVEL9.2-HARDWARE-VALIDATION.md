# Level 9.2 — validação em hardware (TokyoPro)

**Data:** 2026-12-11  
**Serial:** `EYDYTOAQAYLROBWO`  
**CUREF / modelo:** `5029Y-GB7TBRF2` / `TECTOY_5029Y` / `TokyoPro`  
**Artefato:** `builds/experimental/twrp-TokyoPro-LEVEL9.2-exp.img`  
**SHA-256:** `6975c5cffd9f955461807d12303cc33079a374f8789d63d38a88e6e560c676d1`  
**Logs:** `logs/level9.2-flash-20261211/`

## Escopo executado

| Autorizado | Feito |
|------------|-------|
| Flash só `recovery` | sim |
| Reboot recovery + smoke | sim |
| VINTF / Trustonic / KM (não destrutivo) | sim |
| FBE diagnóstico (sem wipe) | sim |
| RPMB somente leitura | sim |
| Rollback L9-prep | **não necessário** (boot OK) |

**Não executado:** wipe/format/erase, flash de outras partições, escrita RPMB, `TW_FORCE_KEYMASTER_VER`.

---

## Fase 1 — pré-checks

| Check | Resultado |
|-------|-----------|
| Modelo / product | `TECTOY_5029Y` / `TokyoPro` |
| Serial | `EYDYTOAQAYLROBWO` |
| Bootloader | `unlocked: yes` |
| Fastboot | LK (`is-userspace: no`) — não fastbootd |
| Artefato existe | 32 MiB (`33554432`) |
| SHA-256 L9.2 | **match** `6975c5cf…76d1` |
| Backup L9-prep | presente |
| SHA-256 L9-prep | **match** `5531b619…d65f` |
| Destino | exclusivamente `recovery` |

Fonte: `01-precheck.txt`, `02-lk-identity.txt`.

---

## Fase 2 — instalação

```
fastboot -s EYDYTOAQAYLROBWO flash recovery …/twrp-TokyoPro-LEVEL9.2-exp.img
Sending 'recovery' (32768 KB)  OKAY [  1.304s]
Writing 'recovery'             OKAY [  0.431s]
Finished. Total time: 1.739s
EXIT:0
```

Fonte: `03-flash-recovery.txt`. Em seguida `reboot recovery` → ADB `recovery` (`04-reboot-recovery.txt`).

---

## Fase 3 — smoke

| Item | Resultado |
|------|-----------|
| Versão | `3.7.1_12-TokyoPro-level9.2-exp` |
| Level prop | `ro.twrp.tokyopro.level=9.2-exp` |
| Touch | `fts_ts` (Focaltech) + `mtk-tpd` |
| ADB / USB | `mtp,adb` |
| Brilho | `lcd-backlight` = 125 |
| Mapper | `system/vendor/product/odm` (dm-0…3) |
| Fstab | base L6 / L9-prep (metadata=`md_udc`, FBE xts:cts:v2) |
| Regressão grave vs L9-prep | **não** (UI sobe; partições detectadas) |

`fb0/virtual_size` reportou `736,3040` (altura ≈ 2× painel; alinhado a double-buffer). Sem wipe/format.

Fonte: `05-smoke.txt`, `14-service-logs-smoke.txt`.

---

## Fase 4 — VINTF (prioridade)

### Artefato / ramdisk (OK)

No recovery (ramdisk `/vendor`):

- `manifest/android.hardware.keymaster@4.0.xml` — `IKeymasterDevice/default`, version **4.0**
- `manifest.xml` enxuto (KM + GK + TEE + teeregistry)
- Fragmentos GK / Trustonic presentes

Parse **host** do XML puxado do aparelho → `keymaster_ver=4.0`.

### Runtime TWRP (FALHA)

`recovery.log`:

```
Keymaster_Ver::Unable to find vendor manifest…
Keymaster_Ver::Using keymaster version '' for decryption
```

Prop: `keymaster_ver=[]`  
Ausentes no log: `Separate manifest doesn't exist`, `Looking for 'android.hardware.keymaster'`, `Found version`.

### Causa raiz (evidência)

`Get_Service_From_Manifest` faz:

```cpp
Exec_Cmd("find … -name *android.hardware.keymaster*", filename, false);
// filename inclui '\n' (fgets / popen — sem trim)
if (Path_Exists(filename)) { /* parse */ }
```

Prova host: `os.path.exists(path)` True; `os.path.exists(path+"\n")` **False**.

Com o fragmento L9.2 presente, `find` devolve path+`\n` → `Path_Exists` falha → **não** cai no fallback `manifest.xml` → versão vazia.  
Ironia: o fragmento dedicado dispara o bug; sem trim, a descoberta runtime falha apesar do VINTF correto.

**Não** se forçou `keymaster_ver`. Critério “TWRP descobre e utiliza efetivamente KM 4.0” → **não cumprido** neste flash.

Fontes: `06-vintf.txt`, `08-vintf-debug.txt`, `11-vintf-content.txt`, `recovery.log`, código `twrp-functions.cpp` (`Exec_Cmd` / `Get_Service_From_Manifest`).

---

## Fase 5 — Trustonic / Keymaster

### Auto-start (`on fs`)

`init.recovery.trustonic.rc` define `on fs` → `start tokyopro_trustonic_start` e trigger `tokyopro.trustonic.start=1`.  
No boot: **nenhum** processo Trustonic/KM além de `hwservicemanager`. `setprop` também não materializou `init.svc.*`. Hipótese: trigger `on fs` do RC recovery não efetivou a tempo / start do oneshot não engatou.

### Start manual (script direto, sem duplicar)

`/system/bin/tokyopro_trustonic_start.sh` → todos OK:

| Serviço | PID (exemplo) | Estado |
|---------|---------------|--------|
| `android.hidl.allocator@1.0-service` | 684 | up |
| `mcDriverDaemon` | 689 | up |
| `vendor.trustonic.tee@1.0-service` | 700 | up |
| `vendor.trustonic.teeregistry@1.0-service` | 706 | up |
| `android.hardware.keymaster@4.0-service.trustonic` | 713 | up; fd `/dev/hwbinder` |
| `android.hardware.gatekeeper@1.0-service` | 720 | up |

### Operação HAL

- Logs stdout dos serviços em `/tmp/tokyopro-*.log` → **vazios**
- `lshal` **ausente** no recovery
- dmesg: banner `teeKeyMaster4` / `Keymaster TA version 0400.0000` / API 4  
- Em seguida (PID KM): `mcp_cmd: open session: res 4` (ERROR -16)
- **Sem** comprovação de registro útil no hwservicemanager nem de chamada HAL bem-sucedida

Processo ativo ≠ HAL operacional.

Fontes: `07-trustonic.txt`, `09-manual-trustonic.txt`, `10-hal-ops.txt`, `13-hal-crypto-detail.txt`, `17-init-trustonic-rc.txt`.

---

## Fase 6 — FBE (somente diagnóstico)

| Item | Resultado |
|------|-----------|
| `ro.crypto.state` | `encrypted` |
| `ro.crypto.type` | `file` |
| filenames_mode | `aes-256-cts` |
| `/data` | montado f2fs; nomes **cifrados** visíveis |
| `fscrypt_initialize_systemwide_keys` | **fail ×3** (`recovery.log`) |
| metadata (`md_udc`) | **não** montado no momento da coleta |
| Ações destrutivas | **nenhuma** |

Primeira falha útil na cadeia pós-boot: `keymaster_ver` vazio → stack KM não pronta no decrypt → `fscrypt_initialize_systemwide_keys` falha. Mesmo com stack iniciada manualmente depois, não se reexecutou decrypt destrutivo nem se contornou FBE.

Fonte: `12-fbe-rpmb.txt`, `recovery.log`.

---

## Fase 7 — RPMB (RO)

| Item | Resultado |
|------|-----------|
| Nodes | `/dev/block/mmcblk0rpmb`, `/dev/rpmb0`, `/dev/mobicore`, `/dev/mobicore-user` |
| Threads | `[rpmb_open]` (D), `[mmcqd/0rpmb]` |
| Erro persistente | `open session res 4` / `result(6)` (dezenas de retries) |
| Também | `res 32` (primeiro), `res 8` via `mcDriverDaemon` |
| Escrita / provisionamento | **não** |

VINTF não resolveu RPMB. Paridade com diagnóstico prévio stock vs recovery mantida: stock tem KM OK + caminho RPMB funcional; recovery continua bloqueado em open session.

Fonte: `12-fbe-rpmb.txt`, `09-manual-trustonic.txt`.

---

## Fase 8 — rollback

Não aplicado. L9.2 inicializa; smoke sem regressão impeditiva. Imagem L9-prep e hash `5531b619…d65f` permanecem válidos para rollback futuro.

---

## Critério principal

| Critério | Estado |
|----------|--------|
| Descoberta efetiva KM 4.0 sem versão forçada | **FALHA** (bug trim/`Path_Exists` no `find`) |
| HAL registrada e operacional | **FALHA** (open session `res 4`) |
| FBE decrypt | **FALHA** (fscrypt fail; independente) |
| Smoke / instalação recovery-only | **OK** |

## Recomendação Level 9.3

1. **Trim** do resultado de `Exec_Cmd` em `Get_Service_From_Manifest` (ou `find -print0` + leitura sem `\n`) — desbloqueia `keymaster_ver=4.0` de verdade.  
2. Workaround de imagem (se não patchar TWRP): remover fragmento solto e deixar só `manifest.xml` (find vazio → fallback path sem newline).  
3. Garantir start Trustonic **antes** de `Process_Keymaster_Version` / decrypt (init import timing ou chamada explícita no recovery early).  
4. RPMB: trilha separada (timing daemon vs `rpmb_open`, paths auth token, comparação GUD stock) — sem escrita.
