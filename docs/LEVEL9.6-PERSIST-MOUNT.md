# Level 9.6 — Montagem persist (somente leitura)

## Identificação

| Campo | Valor |
|-------|-------|
| GPT / by-name | `/dev/block/by-name/persist` |
| Origem física | `/dev/block/mmcblk0p22` |
| Filesystem | ext4 |
| Ponto de montagem | `/mnt/vendor/persist` |
| Opções | `ro,nosuid,nodev,noexec,noatime` (+ seclabel kernel) |

## Script

`recovery/root/system/bin/tokyopro_persist_mount.sh`  
Serviço init oneshot: `tokyopro_persist_mount` (antes de qualquer Trustonic).

Política:

- Falha se o bloco não existir.
- Falha se mount ext4 RO falhar.
- Recusa tmpfs / mount errado (sem fallback silencioso).
- Exige `mcRegistry/Store_1.tf` e `backup/00000000.authtokcont` **originais**.
- Gate de tamanho: Store **18432**, authtok **152** (EYDYTOAQAYLROBWO / L9.5).
- Probe `touch` deve falhar (RO).
- Sucesso → `tokyopro.persist.ready=1`.

## Evidência no device (sem flash L9.6)

Log: `logs/level9.6-development/02-persist-ro-device-validation.txt`

```
mount: mmcblk0p22 → /mnt/vendor/persist ext4 ro,...
Store_1.tf bytes=18432 sha256=d63acfae12d4e9040ecf0628090abcb7cf67f7f963c4f386a9c3a136a8ecd0fe
authtokcont bytes=152
touch → Read-only file system
umount → L9.4 ambient restored
```

## Limitação conhecida (RO)

O daemon stock normalmente **escreve** em `Store_1.tf` / auth sob persist RW.  
Nesta etapa a política **proíbe** RW. Se o Trustonic na imagem L9.6 falhar com `EROFS`/erro de escrita, isso deve ser documentado no runtime pós-flash autorizado — **não** se remove a proteção RO só para “passar”.

## O que não foi feito

- Nenhuma montagem RW  
- Nenhum chown/chmod/fsck repair na partição  
- Nenhum ficheiro fabricado  
