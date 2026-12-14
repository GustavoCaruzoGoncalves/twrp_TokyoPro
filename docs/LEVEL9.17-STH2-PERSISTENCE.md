# Level 9.17 — STH2 persistence

## Sintoma (L9.16)

Todo boot TWRP: `Mounting partition 1` → `[STH2] WARNING Partition 1 is corrupted` → `Partition 1 successfully formatted`.  
TEE/KM/RPMB PASS após format; Store reescrito (hashes/tamanho 4096↔18432).

## Causa raiz

`mcDriverDaemon` na 9.15.3 **não** recebia `MC_AUTH_TOKEN_PATH`.

Evidência live (recovery 9.15.3, serial EYDYTOAQAYLROBWO):

```
# /proc/<pid>/environ do mobicore — SEM MC_AUTH_TOKEN_PATH
ANDROID_DATA=/data
…
PATH=/sbin:/system/bin
```

Stock `tee.rc` (v4FBP-0):

```
export MC_AUTH_TOKEN_PATH /mnt/vendor/persist/backup
```

Sem AuthToken, o Secure World **não autentica** o `Store_1.tf` existente → trata como corrompido → formata.  
A formatação “com sucesso” **não** implica persistência reconhecível no boot seguinte.

Não é (como causa primária):

- path `--P1` errado (igual ao stock);
- ausência de `Store_1.tf` / `authtokcont` no disco;
- falta de sync isolada (Store permanece no ext4 entre boots; o SWd rejeita o conteúdo);
- necessidade de mudar `-r` (já validado em 9.15.3).

## Correção mínima (9.17-exp)

Em `init.recovery.trustonic.rc`, serviço `mobicore`:

```
setenv MC_AUTH_TOKEN_PATH /mnt/vendor/persist/backup
```

Sem alterar `--P1` nem a lista mínima `-r` (020f+0512).

## Critério de sucesso

| Boot | Esperado |
|------|----------|
| 1º após fix (se Store inválido p/ auth) | format **só se** SWd ainda rejeitar |
| Boots seguintes | `Partition 1 successfully mounted` **ou** mount sem `successfully formatted` |
| Store SHA | estável entre boots 2↔3 (ou só muda sem format msg) |
