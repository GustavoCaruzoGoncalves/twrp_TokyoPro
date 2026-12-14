# Level 9.5 — Driver MobiCore / canal kernel↔userspace

## Devices in runtime L9.4

```
crw------- 1 system root  u:object_r:device:s0  239,0  /dev/mobicore
crw-rw-rw- 1 system root  u:object_r:device:s0  239,1  /dev/mobicore-user
crw-rw-rw- 1 system root  u:object_r:device:s0  227,0  /dev/rpmb0
```

- Driver embutido no kernel (sem `.ko` MobiCore em `/proc/modules`).
- Threads kernel ativos: `tee_log`, `tee_irq_bh`, `tee_scheduler`, `rpmb_open`, `mmcqd/0rpmb`.
- ‘mcDriverDaemon’ with open FD in ‘/dev/mobicore’ and ‘/dev/mobicore-user’ (after restoration).

## Proven vs. unproven functionality

| Teste | Result |
|-------|-----------|
| Node exists | Sim |
| `admin open` / daemon connection | Sim (`TGID 404` e `606`) |
| MCP open session | Respostas SWd (32/8/4) — canal MCP **ativo** |
| `daemon not connected` | Only after userspace leaves; driver**wait**reconnect |
| Compatibilidade ABI ioctl completa | Not audited byte-a-byte; binary = stock |

**Conclusion:** the driver is not “absent” or changes. It communicates; SWd**rejects** sessions. Existence of `/dev/mobicore` 

## Origin `request_send` / `admin_open`

Implementation GUD 410 (research tree reference aligned to product):

- 'MobiCoreDriver/admin.c' — waits 'READY' daemon status; periodic log every 10s.
- `MobiCoreDriver/mcp.c` — `mcp_cmd` imprime `open session: res %d`.
- Headers: `mci/mcimcp.h`.

Dmesg prefix on the device: `Trustonic TEE:`.

## TEE reportado no log

```
productId = t-base-MTK-A64-Android-410a-V107-20190917_...
```

TA Keymaster: `teeKeyMaster4-package-4.0.2-...` / API 4.  
DrAndroid on log: `t-base-MTK-ARMv8-Android-400C-V001-20180713 ...` ( legacy component mixed in driver boot).

## Stock comparison `trustonic.rc`

Stock records **more**`-r` drbin (devinfo, cmdq, spi1, widevine, etc.). The 'windor/app/mcRegister' file set exported ** does not contain** all names of the stock RC; recovery loads the present subset (020f, 0512, 0507, 030b, 0705, 0709, 0715, 0717) — aligned to the available files, not an invented list.

Critical Stock Difference vs TWRP ** is the presence of the driver; it is **init/mount/persist** and daemon lifecycle.
