# Level 9.7 — Montagem da partição segura

## Origem de `Mounting partition 1…`

| Item | Evidência |
|------|-----------|
| Presente em ELF NWd / drbin vendor? | **Não** (scan `strings` em `recovery/root/vendor`) |
| Canal de log | `tee_log` — formato `SID(prio)\|msg` típico t-base SWd |
| Mapeamento NWd | `mcDriverDaemon --P1 /mnt/vendor/persist/mcRegistry` |
| Ficheiro | `Store_1.tf` (`Store_%1X.tf` com x=1) |

**Conclusão:** montagem **lógica** do filesystem seguro Trustonic (índice 1), **não** `mount(2)` da partição GPT `persist`.

## Relação com persist Android

| Android | Trustonic |
|---------|-----------|
| Block `mmcblk0p22` montado em `/mnt/vendor/persist` | Host path para `--P1` |
| `mcRegistry/Store_1.tf` | Conteúdo da secure partition 1 |
| `backup/00000000.authtokcont` | Auth token (lido pelo daemon; strings `mcRegistryReadAuthToken`) |

## Escrita

Daemon: múltiplas mensagens `mcRegistry store So.*` / `fwrite error`.  
Stock fstab: persist **sem** `ro`.  
L9.6: persist **RO** — política deliberada.

Se o SWd/daemon precisarem atualizar `Store_1.tf` durante “Mounting partition 1”, RO provoca falha ou hang. **Não se remove RO nesta investigação.** Regista-se como bloqueio a discutir com autorização explícita.

Não houve prova dinâmica `open(O_RDWR)` (sem strace no evento); a evidência é estática + contraste stock + fault após a mensagem.
