# Level 9.7 — Secure partition assembly

## Origem de `Mounting partition 1…`

| Item | Evidence |
|------|-----------|
| Presente em ELF NWd / drbin vendor? | **No**(scan `strings` in `recovery/root/vendor`) |
| Canal de log | `tee_log` — formato `SID(prio)\| typical t-base SWd |
| Mapeamento NWd | `mcDriverDaemon --P1 /mnt/vendor/persist/mcRegistry` |
| File | `Store_1.tf` (`Store_%1X.tf` com x=1) |

* *Conclusion:** assembling ** assembling the secure filesystem Trustonic (index 1), ** not** `mount(2)` of the GPT partition `persist`.

## Relationship with persist Android

| Android | Trustonic |
|---------|-----------|
| Block `mmcblk0p22` montado em `/mnt/vendor/persist` | Host path para `--P1` |
| `mcRegistry/Store_1.tf` | Secure partition content 1 |
| `backup/00000000.authtokcont` | Auth token (lido pelo daemon; strings `mcRegistryReadAuthToken`) |

## Writing

Daemon: multiple messages `mcRegistry store So.*` / 'fwrite error'.
Stock fstab: persist **sem** `ro`.  
L9.6: persist **RO** — deliberate policy.

If SWd/daemon need to update `Store 1.tf` during "Mounting partition 1", RO causes failure or hang. **Do not remove RO in this investigation.** It registers as a block to be discussed with explicit permission.

There was no dynamic proof `open(O RDWR)` (without stroke in the event); the evidence is static + stock + fault contrast after the message.
