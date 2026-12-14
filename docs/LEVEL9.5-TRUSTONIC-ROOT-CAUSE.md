# Level 9.5 — Causa raiz Trustonic (análise)

## Causa raiz comprovada (ambiente)

**O caminho stock `/mnt/vendor/persist` não está montado na partição `persist` durante a recovery L9.4.**

Evidência:

| Item | Stock / partição real | Recovery L9.4 |
|------|----------------------|---------------|
| Montagem | `persist` → `/mnt/vendor/persist` | `stat`: **Type: tmpfs** |
| `Store_1.tf` | 18432 B, sha256 `d63acfae…d0fe` | 22528 B, sha256 `ea2a4295…a77f` (**diferente**) |
| Auth token | `backup/00000000.authtokcont` (152 B) | `backup/` **vazio** |
| `MC_AUTH_TOKEN_PATH` | (stock) persist/backup | `/mnt/vendor/persist/backup` (vazio no tmpfs) |
| `/persist` TWRP | — | pasta criada, **sem mount** de `mmcblk0p22` |

Inspeção RO: `logs/level9.5-investigation/12-persist-ro-inspect.txt`, `13-store-compare-umount.txt`.

Sem o persist real, o `mcDriverDaemon` cria/usa um Store efêmero e opera sem o container de autenticação provisionado no aparelho. Isso alinha com a primeira resposta do SWd: **`MC_MCP_RET_ERR_DOWNGRADE_NOT_AUTHORIZED` (res 32)**.

## Causa raiz da mensagem `daemon not connected`

**Origem exata:** driver kernel GUD MobiCore, função `request_send()` em `admin.c`:

```c
mc_dev_info("daemon not connected after %d0s, waiting", wait_tens);
```

Referência local:  
`/home/gustavo/android/research/kernel-419-ellis/kernel-tokyopro-build/drivers/misc/mediatek/gud/410/MobiCoreDriver/admin.c` (~L229–256).

- **Quem registra:** thread kernel `rpmb_open` (não `libMcClient`).
- **Significado:** `g_request.server_state == NOT_CONNECTED` — o userspace `mcDriverDaemon` deixou de manter o canal admin em `/dev/mobicore`.
- **Não é** a falha primária de open session (que ocorre com daemon conectado).

Mecanismo provável da morte do daemon no boot auto: serviço init `tokyopro_trustonic_start` **oneshot** que faz `fork`/`&` dos filhos; ao terminar o script, o cgroup/serviço do init encerra a árvore. Restart via `adb shell` do mesmo script mantém os processos (evidência L9.4 `13-post-auto-restart.txt` + snapshot L9.5 com PIDs vivos).

## Códigos MCP / MC_DRV (mapeamento)

Fonte: `mci/mcimcp.h` e `public/mobicore_driver_api.h` (GUD 410).

| Código observado | Enum | Significado |
|------------------|------|-------------|
| open session **res 32** | `MC_MCP_RET_ERR_DOWNGRADE_NOT_AUTHORIZED` | Downgrade de container/serviço não autorizado |
| open session **res 8** | `MC_MCP_RET_ERR_INVALID_PARAM` | Parâmetro inválido |
| open session **res 4** | `MC_MCP_RET_ERR_NO_MORE_SESSIONS` | Sem slots de sessão |
| rpmb `result(9)` | `MC_DRV_ERR_INVALID_OPERATION` | Operação inválida (NWd) |
| rpmb `result(6)` | `MC_DRV_ERR_UNKNOWN` | Erro desconhecido (após falha MCP) |
| errno wrapper **-16** | `EBUSY` | Driver propaga falha MCP |
| errno **-1** | genérico | Primeira falha MCP |

## Hipótese ordenada (confiança)

1. **Persist/auth não montado (tmpfs)** — confiança **alta** (evidência direta de mount/stat/hash).
2. **Falha de sessão SWd (res 32 → 4) independente da morte do daemon** — confiança **alta** (timeline + restart).
3. **Morte do daemon por lifecycle oneshot/cgroup** — confiança **média-alta** (reproduzível por contraste boot vs adb).
4. **Registro HIDL incompleto / não comprovado** — confiança **média** (processos vivos; `lshal`/`dumpsys` ausentes; FBE falha).
5. **ABI binário incompatível vs stock** — confiança **baixa** (hashes **MATCH** stock).
6. **Driver MobiCore “morto”** — confiança **baixa** (`admin_open` OK; nós presentes; ioctl funciona o suficiente para MCP).

## O que ainda falta para certeza absoluta no elo Store↔res 32

Teste L9.6 (ainda **sem** flash de recovery nova, se possível): montar `persist` em `/mnt/vendor/persist` (idealmente como o stock) **antes** de subir o daemon e repetir a timeline. Se res 32 desaparecer, o elo fica comprovado.  
**Cuidado:** mount RW permite que o daemon escreva `Store_1.tf`/auth (comportamento stock); não é wipe, mas **é** escrita em persist — só com autorização explícita na próxima etapa.
