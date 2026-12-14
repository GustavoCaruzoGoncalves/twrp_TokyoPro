# Level 9.17.9 — MTP root cause

## Sintoma (9.17.8 hardware)

- Host (Dolphin/GVFS): pastas `D4cVSqicJjpgUIr3V+ngfA`, etc.
- `adb shell ls /sdcard` e `/data/media/0`: DCIM, Download, Pictures, …

FBE contents `aes-256-xts`, filenames `aes-256-cts:v2`. O unlock CE **funciona**; o índice MTP não.

## Sequência no `/tmp/recovery.log` (9.17.8)

1. `Starting MTP` / `add storage … '/data/media/0'`
2. Depois: HIDL FBE unlock → `user0 CE OK` → `sdcard: bind OK`
3. `E:[MTP] error opening '/data/media/0/D4cVSqic…'`

MTP enumera **antes** das chaves CE; o object DB fica com ciphertext. `ls` local após unlock usa fscrypt com chave → plaintext.

## Prova

Reinício manual do MTP (ou ciclo USB) → host passa a listar nomes reais. Logo o storage precisa ser **reconstruído** pós-CE, não o unlock em si.

## O que não é a causa

- Falha de decrypt CE/DE
- Bind `/sdcard` incorreto após 9.17.8
- SELinux (permissive)
- keystore2 (já desativado)
