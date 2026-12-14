# Level 9.5 — Próximos passos técnicos

## Próximo marco (L9.6 — correção ambiental, ainda controlada)

**Objetivo:** fazer o Trustonic ver o mesmo persist/auth que o Android stock, com daemon **estável**, **sem** wipe e **sem** tocar noutras partições além do necessário para mount.

### Correções recomendadas (por prioridade)

1. **Montar `persist` (`by-name/persist`) em `/mnt/vendor/persist` antes de iniciar MobiCore**  
   - Alinhar com stock (`mcRegistry` + `backup/authtokcont`).  
   - Preferir validar primeiro com observação; mount RW implica o daemon poder atualizar `Store_1.tf` (normal no stock) — obter OK explícito antes.

2. **Abandonar o agregador oneshot como único lifecycle**  
   - Subir `mobicore` / tee / teeregistry / keymaster / gatekeeper como serviços init **não-oneshot** (ou oneshot apenas do wrapper que faz `exec` sem matar filhos).  
   - Evitar double-start `on fs` + `on post-fs` a matar a primeira geração.

3. **Manter `MC_AUTH_TOKEN_PATH=/mnt/vendor/persist/backup`** só depois do mount real.

4. **Revalidar timeline:** esperar desaparecimento de res 32; depois verificar open session KM = 0; só então FBE/`fscrypt`.

5. **Provar HIDL** com ferramenta mínima (ou logcat `registerAsService`) — só após sessão TEE OK.

### O que NÃO fazer no L9.6 prematuro

- Não flashar “só para ver” sem a correção de persist/lifecycle.
- Não copiar bibliotecas stock em massa (já MATCH).
- Não desligar SELinux globalmente (já permissive).
- Não chmod 777 indiscriminado.
- Não write/provision RPMB.
- Não sobrescrever artefatos L9.4; gerar **novo** img `LEVEL9.6-exp` se/quando build for autorizado.

### Testes de confirmação / descarte

| Hipótese | Teste |
|----------|-------|
| Persist tmpfs causa res 32 | Boot com persist montado; comparar dmesg |
| Oneshot mata daemon | Serviços long-running; `ps` estável >60s sem adb restart |
| ABI | Já descartada (MATCH) |
| HIDL | Cliente getService após sessão OK |

## Critério de sucesso do próximo marco

- `mcDriverDaemon` permanece com `admin_open` estável.
- Sem `daemon not connected` em operação normal.
- Open session KM ≠ res 4/32 (idealmente 0).
- Evidência de HAL registada **ou** explicação documentada se FBE ainda falhar por outro motivo.
- Preservação: recovery-only flash se build; userdata/metadata/RPMB intocados.
