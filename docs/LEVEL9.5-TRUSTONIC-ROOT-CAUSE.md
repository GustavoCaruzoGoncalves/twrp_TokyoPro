# Level 9.5 — Causes Root Trustonic (analysis)

## Causa raiz comprovada (ambiente)

* *The stock path `/mnt/vendor/persist` is not mounted on the `persist' partition during recovery L9.4.**

Evidence:

| Item | Stock/real partition | Recovery L9.4 |
|------|----------------------|---------------|
| Assembly | `persist` → `/mnt/vendor/persist` | `stat`: **Type: tmpfs** |
| `Store_1.tf` | 18432 B, sha256 `d63acfae…d0fe` | 22528 B, sha256 `ea2a4295…a77f` (**diferente**) |
| Auth token | `backup/00000000.authtokcont` (152 B) | `backup/` **vazio** |
| `MC_AUTH_TOKEN_PATH` | (stock) persist/backup | `/mnt/vendor/persist/backup` (vazio no tmpfs) |
| `/persist` TWRP | — | pasta criada, **sem mount** de `mmcblk0p22` |

RO inspection: `logs/level9.5-investigation/12-persist-ro-inspect.txt`, `13-store-compare-umount.txt`.

Without the actual persist, mcDriverDaemon creates/uses an ephemeral Store and operates without the authentication container provided on the device. This aligns with the first SWd response: **`MC MCP RET ERR DOWNGRADE NOT AUTHORIZED` (res 32)**.

## Causa raiz da mensagem `daemon not connected`

* *Exact source:** kernel driver GUD MobiCore, function `request send()` in `admin.c`:

```c
mc_dev_info("daemon not connected after %d0s, waiting", wait_tens);
```

Local reference:
`/home/gustavo/android/research/kernel-419-ellis/kernel-tokyopro-build/drivers/misc/mediatek/gud/410/MobiCoreDriver/admin.c` (~L229–256).

- * * Who records: ** thread kernel `rpmb open` (not `libMcClient`).
- **Significado:** `g_request.server_state == NOT_CONNECTED` — o userspace `mcDriverDaemon` deixou de manter o canal admin em `/dev/mobicore`.
- ** It is not** the primary open session failure (which occurs with connected daemon).

Problemal mechanism of daemon death in the auto boot: service init `tokyopro trust start` **oneshot** that makes `fork`/`&` of children; when finishing the script, the init cgroup/service closes the tree. Rest via `adb shell` of the same script keep the processes (evidence L9.4 `13-post-auto-restart.txt` + snapshot L9.5 with live PIDs).

## MCP / MC DRV codes (mapping)

Source: `mci/mcimcp.h` and `public/mobicore driver api.h` (GUD 410).

| Code observed | Enum | Significado |
|------------------|------|-------------|
| open session **res 32** | `MC_MCP_RET_ERR_DOWNGRADE_NOT_AUTHORIZED` | Unauthorised container/service downgrade |
| open session **res 8** | `MC_MCP_RET_ERR_INVALID_PARAM` | Invalid parameter |
| open session **res 4** | `MC_MCP_RET_ERR_NO_MORE_SESSIONS` | No session slots |
| rpmb `result(9)` | `MC_DRV_ERR_INVALID_OPERATION` | Invalid operation (NWd) |
| rpmb `result(6)` | `MC_DRV_ERR_UNKNOWN` | Unknown error (after MCP failure) |
| errno wrapper **-16** | `EBUSY` | Driver propaga falha MCP |
| errno **-1** | general | Primeira falha MCP |

## Ordered hypothesis (confidence)

1. **Persist/auth unmounted (tmpfs)** — high confidence** (direct evidence of mount/stat/hash).
2. * *SWd session failure (res 32 → 4) independent of the death of daemon** — high confidence** (timeline + restort).
3. **Daemon death by lifecycle oneshot/cgroup** — high-overage confidence** (reproductive by boot vs adb contrast).
4. **Incomplete/unproven HIDL record** — confidence **average**(live processes; `lshal`/`celays` missing; FBE failure).
5. **ABI binary incompatible vs stock** — low confidence** (hashes **MATCH** stock).
6. **Driver MobiCore “dead”** — trust **low**(‘admin open’ OK; we present; ioctl works enough for MCP).

## O que ainda falta para certeza absoluta no elo Store↔res 32

Test L9.6 (yet **no new recovery flash, if possible): mount `persist` in `/mnt/vendor/persist` (ideally as stock)**before**to climb the daemon and repeat the timeline. If 32 is gone, the link is proven.
* *Care:** mount RW allows the daemon to write `Store 1.tf`/auth (stock behavior); is not wipe, but **is** written in persist — only with explicit authorization in the next step.
