# ZIP-SIDELOAD-AUDIT — 9.18.0 (HOST)

## Estado

| Item | Avaliação |
|---|---|
| ZIP installer (`libtwrpinstall`) | Compila no tree |
| ADB sideload | Suporte adbd recovery genérico |
| Validação TokyoPro-específica | **Ausente** |
| Teste HW | **NOT TESTED** |

## Limitações

- Não declarar compatibilidade com pacotes não testados.  
- ZIPs que toquem persist/Trustonic/crypto: risco alto — bloquear por política futura.  
- Sideload depende de USB estável (MTP+ADB já validados em 9.17.13).

## Esta fase

Auditoria apenas. Classificação: **PARTIAL** / **NOT VALIDATED HW**.
