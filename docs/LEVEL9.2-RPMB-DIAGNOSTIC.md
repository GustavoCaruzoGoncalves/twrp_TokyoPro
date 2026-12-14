# Level 9.2 — diagnóstico RPMB (somente leitura)

**Política:** zero escrita/provisionamento/alteração de chaves no RPMB.  
**Pós-flash L9.2:** `logs/level9.2-flash-20261211/09-manual-trustonic.txt`, `12-fbe-rpmb.txt`.

## Nós (recovery L9.2)

| Node | Presente |
|------|----------|
| `/dev/block/mmcblk0rpmb` | sim (179:96) |
| `/dev/rpmb0` | sim |
| `/dev/mobicore` / `mobicore-user` | sim |
| by-name `mmcblk0rpmb`, `tee1`, `tee2` | sim |

Threads: `[rpmb_open]` (estado D, retries), `[mmcqd/0rpmb]`.

## Sintoma (inalterado vs L9/L9.1)

```
[rpmb_open] Trustonic TEE: ERROR -16 mcp_cmd: open session: res 4
[rpmb_open] rpmb_gp_open_session, mc_open_session failed, result(6), times(N)
```

Sequência observada após start manual do daemon:

1. `res 32` (primeiro open, rpmb_open)  
2. `res 8` (`mcDriverDaemon`)  
3. `res 4` / `result(6)` repetido  
4. Banner `teeKeyMaster4` + versão TA 0400  
5. KM userspace: mesmo `open session: res 4`

## Stock vs recovery (atualizado)

| Aspecto | Stock v4FBP-0 | Recovery L9.2 (após script) |
|---------|---------------|------------------------------|
| `mcDriverDaemon` | running | running |
| KM Trustonic | HAL OK | processo up; session **falha** |
| RPMB open | funcional (históric) | `res 4` / `result(6)` |
| Escrita RPMB nos testes | não | **não** |

## Conclusões

- VINTF L9.2 **não** alterou o bloqueio RPMB.  
- Daemon conectado não basta: open session GP/RPMB continua a falhar.  
- Hipóteses em aberto (só RO): timing `rpmb_open` vs daemon no boot recovery; auth token / persist paths; diferença GUD/kernel recovery vs boot stock; SELinux/perms em `/dev/rpmb0` (permissive mas relevante para stock parity).

## Próximos passos RO (9.3+)

- Capturar dmesg stock no mesmo aparelho em paralelo (já feito parcialmente pré-flash)  
- Comparar ordem de start `rpmb_gp_Dci` vs recovery  
- **Não** provisionar nem regravar RPMB
