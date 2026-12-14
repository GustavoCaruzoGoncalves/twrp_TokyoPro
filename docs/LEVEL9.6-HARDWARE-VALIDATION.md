# Level 9.6 — Hardware validation

## Classificação

| Classe | Resultado |
|--------|-----------|
| **A. Recovery** | **PASS** — boot, UI version, `fts_ts`, ADB, MTP `mtp,adb`, fstab, mapper |
| **B. Persist** | **PASS** — `mmcblk0p22` RO em `/mnt/vendor/persist`, Store/auth íntegros, gate=1 |
| **C. Trustonic** | **FAIL parcial** — inicia após persist; `mobicore` sobe via init; depois TEE HALT + loop restart |
| **D. TEE** | **FAIL** — `Mounting partition 1...` → timeout MCP → **TEE HALTED**; sem res 32/8/4 clássicos |
| **E. Keymaster** | **FAIL** — `keymaster_ver=4.x` (VINTF); processo/HIDL/sessão **não** comprovados |
| **F. RPMB / FBE** | RPMB: timeout/`result(11)`/`(15)`; FBE: `fscrypt_…` fail ×3 — pendente |

## Smoke

- Versão: `3.7.1_12-TokyoPro-level9.6-exp`
- Modelo: `TECTOY_5029Y` / serial `EYDYTOAQAYLROBWO`
- Touch: `fts_ts`
- Persist props: `ready=1` source=`/dev/block/mmcblk0p22` opts=`ro,ext4`

## Preservação

- Única gravação: `recovery`
- Persist: somente leitura; write probe → EROFS; sem chmod/chown/alteração de ficheiros
- Sem escrita RPMB; userdata/metadata intocados
- L9.6 permanece instalado

## Conclusão

As duas mudanças de ambiente (persist RO + start via init) **funcionam**. O TEE **não** fica operacional: com persist real RO o SWd trava (`TEE HALTED`) em vez da sequência L9.5 `res 32→4`. Próximo marco: analisar “Mounting partition 1” / necessidade de escrita vs hang do driver `0705*`, e corrigir race do bootstrap (`start_svc` 1s) sem abrir RW sem autorização.
