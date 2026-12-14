# RESUMPTION-ROADMAP — retomar TWRP TokyoPro

A linha **9.18.x está congelada**. Só retomar com **solicitação explícita**.

## Antes de qualquer flash

1. Ler `FINAL-PROJECT-STATUS.md`, `KNOWN-LIMITATIONS.md`, `ARTIFACT-INVENTORY.md`  
2. Verificar hashes das imagens imutáveis  
3. Confirmar aparelho em stock + PIN + TEE  
4. Obter autorização escrita do utilizador  

## Candidatas de trabalho futuro (não iniciar agora)

| Prioridade sugerida | Tema | Notas |
|---------------------|------|-------|
| P0 | Crypto honesty → `UNENCRYPTED` | Props `ro.crypto.state` vs markers; sem fingir FBE |
| P1 | ZIP Install path USB-stable | `twrp install` sem oscilar para sideload |
| P1 | Backup UI (`twrp backup`) | Sem dropar ADB; restore gates TokyoPro |
| P2 | Sideload com pacote real | Só com ZIP próprio autorizado — nunca GSI-as-installer |
| P3 | FBE | Continua NOT SUPPORTED até missão dedicada |
| — | GSI 17 | Continua NOT SUPPORTED para boot |

## Não misturar com kernel/ROM

Prioridade actual do projecto: **kernel 4.19** e **Custom ROM**.  
Alterações TWRP só quando forem bloqueio documentado para instalação/recuperação.

## Checklist mínima de regressão (próxima sessão TWRP)

- [ ] Preflight stock + TEE + Magisk  
- [ ] Flash candidata + readback  
- [ ] GUI / Touch / ADB / MTP / Persist RO  
- [ ] Crypto props honestos  
- [ ] Rollback stock + readback  
- [ ] `POST-*-ROLLBACK-PIN: PASS`  

## Contacto de contexto

Último relatório HW: `logs/twrp-full-dev/9.18.1/DEVICE-TEST-REPORT.md`  
Última imagem: `9.18.x/builds/TWRP-TokyoPro-LEVEL9.18.1-FULL-DEV.img`
