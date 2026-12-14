# Level 9.5 — Investigação Trustonic / MobiCore / TEE

**Data:** 2026-12-11  
**Dispositivo:** EYDYTOAQAYLROBWO / TECTOY_5029Y / TokyoPro / CUREF 5029Y-GB7TBRF2  
**Recovery instalada:** Level 9.4-exp (`ro.twrp.tokyopro.level=9.4-exp`)  
**Artefato L9.4:** `builds/experimental/twrp-TokyoPro-LEVEL9.4-exp.img`  
**SHA-256:** `e5cce19eb39fc64ea1b88afec4cc47f0037c93861cb2d204d2e3cda80feb05b3`  
**Escopo:** diagnóstico runtime **sem flash**, sem wipe, sem escrita RPMB, sem alteração userdata/metadata.

## Veredito

A falha de sessão TEE **não começa** com `daemon not connected`. A primeira falha comprovada é `mcp_cmd: open session: res 32` (`MC_MCP_RET_ERR_DOWNGRADE_NOT_AUTHORIZED`) em `rpmb_open` ~4.7s após o boot, com o daemon **já conectado**.

Causa ambiental dominante: **`/mnt/vendor/persist` na recovery é tmpfs**, não a partição `persist` (`mmcblk0p22`). O stock exige `mcRegistry/Store_1.tf` e `backup/00000000.authtokcont` nesse caminho. Na L9.4 o daemon opera sobre um Store efêmero distinto e `MC_AUTH_TOKEN_PATH` aponta para um `backup/` vazio.

`daemon not connected` é **consequência** da morte do `mcDriverDaemon` (~13s), tipicamente após o oneshot `tokyopro_trustonic_start` encerrar. Com restart manual (script fora do cgroup do init), o daemon permanece; mesmo assim Keymaster continua com `open session res 4` (`NO_MORE_SESSIONS`).

## Sequência temporal (boot L9.4 + restart diagnóstico)

| t (s) | Quem | Evento |
|------:|------|--------|
| 4.185 | mcDriverDaemon | `admin_open` TGID 404 — canal admin OK |
| **4.707** | **rpmb_open** | **Primeira falha: res 32 DOWNGRADE_NOT_AUTHORIZED** |
| 4.717 | mcDriverDaemon | res 8 INVALID_PARAM |
| 6.894 | rpmb_open | res 4 NO_MORE_SESSIONS; `result(6)` UNKNOWN |
| 8.918 | tee_log | banner teeKeyMaster4 |
| 8.922 | keymaster | res 4 NO_MORE_SESSIONS |
| ~13 | — | daemon desconecta (inferido) |
| 23+ | rpmb_open | `daemon not connected after 10s/20s/30s` |
| 55.568 | mcDriverDaemon | restart manual TGID 606 |
| 55.856 | rpmb_open | `rpmb_gp_open_session mc_ret=0` (sucesso parcial) |
| 60.439 | keymaster | ainda res 4 com daemon vivo |

Logs: `logs/level9.5-investigation/`, `logs/level9.4-flash-20261211/12-death-km-rpmb.txt`.

## Quem inicia / quem permanece / quem morre primeiro

1. **Primeiro a iniciar (stack Trustonic):** `tokyopro_trustonic_start` (oneshot) → `android.hidl.allocator` → `mcDriverDaemon` → tee → teeregistry → keymaster → gatekeeper.
2. **Após boot auto:** nenhum desses processos permanece (exceto hwservicemanager).
3. **Primeiro a falhar (lógica TEE):** sessão MCP em `rpmb_open` (res 32), **não** a desconexão do daemon.
4. **Primeiro processo a sumir (userspace):** o conjunto iniciado pelo oneshot (daemon incluso) ~13s; a mensagem no kernel aparece depois.
5. **Após restart adb:** processos permanecem (PPID 1); sessões KM ainda falham.

## Preservação (esta etapa)

- Nenhuma partição gravada (`fastboot flash` / `dd` / wipe / format: **não**).
- Nenhuma escrita RPMB.
- `userdata` / `metadata` intactos.
- Persist inspecionado apenas com `mount -o ro` em `/tmp/persist_ro*` e **desmontado**.
- Level 9.4 permanece a recovery instalada.
- Artefatos L5–L9.4 não sobrescritos; sem commit/push git.

## Artefatos desta investigação

| Caminho | Conteúdo |
|---------|----------|
| `tests/level9.5/` | Scripts de coleta |
| `logs/level9.5-investigation/` | Snapshots, ABI, persist RO, timeline |
| `docs/LEVEL9.5-*.md` | Relatórios temáticos |

## Documentos relacionados

- `LEVEL9.5-TRUSTONIC-ROOT-CAUSE.md`
- `LEVEL9.5-MOBICORE-DRIVER.md`
- `LEVEL9.5-ABI-DEPENDENCIES.md`
- `LEVEL9.5-KEYMASTER-HIDL.md`
- `LEVEL9.5-RPMB.md`
- `LEVEL9.5-NEXT-STEPS.md`
