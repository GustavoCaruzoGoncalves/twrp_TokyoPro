#!/system/bin/sh
# RO-TEE: mcDriverDaemon without LD_PRELOAD Store-hold (avoids write-intent open).
# --P1 still points at RO-mounted persist mcRegistry; format must fail on RO.
export PATH=/system/bin:/vendor/bin:$PATH
export MC_AUTH_TOKEN_PATH=/mnt/vendor/persist/backup

if [ -d /data/vendor ]; then
  case "$(grep ' /data/vendor ' /proc/mounts 2>/dev/null | tail -1)" in
    *tmpfs*) ;;
    *) mount -t tmpfs -o mode=0771,uid=1000,gid=1000 tmpfs /data/vendor 2>/dev/null || true ;;
  esac
  mkdir -p /data/vendor/mcRegistry 2>/dev/null || true
  if [ -f /mnt/vendor/persist/backup/00000000.authtokcont ]; then
    ln -sf /mnt/vendor/persist/backup/00000000.authtokcont \
      /data/vendor/mcRegistry/00000000.authtokcont 2>/dev/null || true
  fi
fi

LOG=/tmp/tokyopro_mobicore_openlog.txt
echo "==== $(cat /proc/uptime) wrap RO start (no LD_PRELOAD) ====" >>"$LOG" 2>/dev/null || true

exec /vendor/bin/mcDriverDaemon \
  --P1 /mnt/vendor/persist/mcRegistry \
  -r /vendor/app/mcRegistry/020f0000000000000000000000000000.drbin \
  -r /vendor/app/mcRegistry/05120000000000000000000000000000.drbin \
  >>"$LOG" 2>&1
