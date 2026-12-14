# Level 9.17.7 — Boot sequence

```
LK → recovery kernel
  → init (early-init)
       setprop tokyopro.keystore2=0
       setprop tokyopro.selinux.target=enforcing
  → init (init)
       write /sys/fs/selinux/enforce 1
       Trustonic RC import; nível 9.17.7-exp
  → fs / post-fs
       tokyopro_tee_controller (persist RW → AuthToken → mobicore → tee → KM)
  → recovery GUI thread
       wait tokyopro.trustonic.bootstrapped + tee.km=1
       [keystore2==0] → tokyopro_fbe_unlock.sh  (sem 3× Decrypt_DE)
            de_hidl_unwrap DE/CE
            mount --bind /data/media/0 /sdcard
       Bind_Mount TWRP
  → UI pronta + storage interno visível em /sdcard
```

## O que foi removido do caminho crítico

- Até 3 tentativas de `Decrypt_DE` com timeout de 20s (~20–40s de atraso)
- Start automático de `keystore2`
