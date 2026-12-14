# Level 9.5 — Driver MobiCore / canal kernel↔userspace

## Dispositivos no runtime L9.4

```
crw------- 1 system root  u:object_r:device:s0  239,0  /dev/mobicore
crw-rw-rw- 1 system root  u:object_r:device:s0  239,1  /dev/mobicore-user
crw-rw-rw- 1 system root  u:object_r:device:s0  227,0  /dev/rpmb0
```

- Driver embutido no kernel (sem `.ko` MobiCore em `/proc/modules`).
- Threads kernel ativos: `tee_log`, `tee_irq_bh`, `tee_scheduler`, `rpmb_open`, `mmcqd/0rpmb`.
- `mcDriverDaemon` com FD aberto em `/dev/mobicore` e `/dev/mobicore-user` (após restart).

## Funcionalidade comprovada vs não comprovada

| Teste | Resultado |
|-------|-----------|
| Nó existe | Sim |
| `admin_open` / conexão daemon | Sim (`TGID 404` e `606`) |
| MCP open session | Respostas SWd (32/8/4) — canal MCP **ativo** |
| `daemon not connected` | Só após userspace sair; driver **espera** reconnect |
| Compatibilidade ABI ioctl completa | Não auditada byte-a-byte; binários = stock |

**Conclusão:** o driver não está “ausente” nem muda. Ele comunica; o SWd **rejeita** sessões. Existência de `/dev/mobicore` ≠ operação Trustonic completa.

## Origem `request_send` / `admin_open`

Implementação GUD 410 (referência de árvore de pesquisa alinhada ao produto):

- `MobiCoreDriver/admin.c` — espera estado `READY` do daemon; log periódico a cada 10s.
- `MobiCoreDriver/mcp.c` — `mcp_cmd` imprime `open session: res %d`.
- Headers: `mci/mcimcp.h`.

Prefixo dmesg no aparelho: `Trustonic TEE:`.

## TEE reportado no log

```
productId = t-base-MTK-A64-Android-410a-V107-20190917_...
```

TA Keymaster: `teeKeyMaster4-package-4.0.2-...` / API 4.  
DrAndroid no log: `t-base-MTK-ARMv8-Android-400C-V001-20180713_...` (componente legado misturado no boot de drivers).

## Comparação stock `trustonic.rc`

Stock registra **mais** `-r` drbin (devinfo, cmdq, spi1, widevine, etc.). O conjunto de ficheiros em `vendor/app/mcRegistry` exportado **não contém** todos os nomes do RC stock; a recovery carrega o subconjunto presente (020f, 0512, 0507, 030b, 0705, 0709, 0715, 0717) — alinhado aos ficheiros disponíveis, não a uma lista inventada.

Diferença crítica stock vs TWRP **não** é a presença do driver; é **init/mount/persist** e lifecycle do daemon.
