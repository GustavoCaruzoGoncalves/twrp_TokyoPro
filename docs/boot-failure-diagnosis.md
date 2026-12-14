# Diagnóstico: `fastboot boot` → retorno ao bootloader

## O que **não** é evidência de TWRP iniciado

| Evento | Significado real |
|---|---|
| `Sending 'boot.img' OKAY` | USB transferiu 32 MiB para o LK |
| `Booting OKAY` | LK **aceitou o comando** de boot e iniciou o handoff |
| Aparelho some do fastboot ~45 s | Pode estar tentando boot, em panic, ou em fallback |
| Volta a `fastboot` sem ADB `EYDY…` | **Recovery não permaneceu**; falha em algum estágio pós-handoff |

Nenhum log de `adbd`, `ro.twrp.version` ou UI foi obtido. Portanto **não** houve Nível 5.

## Estágios possíveis de falha

```
[1] USB download          → OK (comprovado)
[2] LK parse header v2    → provavelmente OK (offsets iguais ao stock boot)
[3] AVB verify temp boot  → SUSPEITO
[4] Load kernel+dtb+dtbo  → possível (dtb_addr ≠ stock boot)
[5] Kernel early init     → possível panic (sem UART)
[6] Recovery userspace    → sem evidência (sem ADB)
[7] Fallback to LK        → observado (~45s)
```

## Hipóteses ordenadas por evidência

### H1 — `fastboot boot` trata a imagem como **boot**, mas AVB marca **recovery** (forte)

- Footer/vbmeta da IvanIsOK declara partição/`hashtree` **`recovery`**.
- O protocolo `fastboot boot` anuncia `Sending 'boot.img'`.
- Em muitos LKs MediaTek, boot temporário verifica o blob como boot; mismatch de nome/AVB → rejeição silenciosa e retorno ao fastboot.
- **Não prova panic de kernel**; pode nem chegar a executar o kernel.

### H2 — `fastboot boot` é incompleto neste LK (forte / comum em MTK)

- Guia XDA da mesma porta recomenda **flash em `recovery`** + Vol+, e só “se possível” testar `fastboot boot`.
- Nosso teste é consistente com “comando aceito, runtime não sustenta”.
- `secure: no` e `unlocked: yes` não garantem suporte pleno a boot temporário.

### H3 — DTB/DTBO/kernel divergem do hardware deste unit (média)

- Kernel e DTB da IvanIsOK **≠** dump eng `k62v1` do GitHub.
- `dtb_addr` recovery `0x41f78000` vs boot stock dump `0x47880000`.
- Ainda assim a porta IvanIsOK reporta boot **após flash** no 5029Y — sugere que o problema do nosso teste é mais H1/H2 do que DTB fatal, **se** o hardware for equivalente.

### H4 — Kernel panic sem console USB (média-baixa até haver UART/pstore)

- Sem `last_kmsg`/`console-ramoops` acessível pelo LK atual.
- OEM commands úteis para dump de log **não** estão expostos (`oem device-info` etc. falharam).

## Evidências LK coletadas (não destrutivas)

Ver `logs/lk-oem-probe.txt` e `logs/fastboot-lk-getvar-all.txt`.

- Bootloader version string contém `k62v1_64_bsp` + timestamps 2021/2022.
- `oem lks = 0`.
- Sem `fetch` → impossível puxar `recovery`/`boot` stock via fastboot.

## Próximos diagnósticos sem flash

1. **Dump somente-leitura via mtkclient** (`r boot,recovery,vbmeta,vbmeta_system,vbmeta_vendor`) com aparelho em BROM/preloader — **sem** `w`/`e`/`da seccfg`.
2. Comparar SHA do `recovery` stock do aparelho com IvanIsOK.
3. Inspecionar pstore após nova tentativa (se o dump revelar partição `expdb`/ramoops legível).
4. Repetir `fastboot boot` com imagem **reconstruída sem AVB footer** / assinada como `boot` (experimento de diagnóstico, ainda temporário) — só após sync/build própria.
5. Observação visual do usuário (logo / preto / vibração) nos 45 s.

## O que NÃO fazer ainda

- Flash permanente sem backup SHA-256 do `recovery` **deste** aparelho.
- Assumir que Vol+ + flash é o único caminho antes de entender H1/H2.
- Usar mtkclient para unlock/erase/write.
