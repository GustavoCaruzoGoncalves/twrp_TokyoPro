# Level 9.17.7 — /sdcard

## Causa raiz

1. `Setup_Data_Media()` configura `Symlink_Path=/data/media/0` e `Symlink_Mount_Point=/sdcard`.
2. `Mount()` só faz `MS_BIND` se `/data` **não** estiver montado (`Is_Mounted()` early-return).
3. Unlock FBE HIDL é **tardio** (após TEE). Quando CE fica legível, `/data` já está montado → bind de `/sdcard` nunca ocorre.
4. Resultado 9.17.6: `/data/media/0` OK, `/sdcard` diretório rootfs vazio.

Prova manual (auditoria): `mount --bind /data/media/0 /sdcard` listou DCIM imediatamente.

## Correção

`tokyopro_fbe_unlock.sh` → `expose_sdcard()` após CE/DE OK:

```sh
mount --bind /data/media/0 /sdcard
setprop tokyopro.fbe.sdcard 1
```

`twrp.cpp` late path também chama `data->Bind_Mount(false)` após HIDL.

## Critério PASS (após flash)

```bash
ls /data/media/0
ls /sdcard                 # deve espelhar media/0
# escrita descartável:
echo test > /sdcard/TWRP/.tokyopro_sdcard_probe
cat /data/media/0/TWRP/.tokyopro_sdcard_probe
rm /sdcard/TWRP/.tokyopro_sdcard_probe
```

| Ambiente | Resultado |
|----------|-----------|
| Host (código + ramdisk) | PASS (script presente) |
| Hardware 9.17.7 | **NOT TESTED** (sem flash) |
