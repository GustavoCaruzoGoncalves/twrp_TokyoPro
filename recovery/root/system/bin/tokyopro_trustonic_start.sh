#!/system/bin/sh
# RO-TEE: allow bootstrap when persist.ro=1 (RO gate) OR legacy persist.rw=1.
export PATH=/system/bin:/vendor/bin:/sbin:$PATH

log() { echo "tokyopro_trustonic: $*"; }

if [ "$(getprop tokyopro.tee.bootstrap_authorized)" != "1" ]; then
  log "REFUSED: bootstrap_authorized!=1"
  setprop tokyopro.tee.bootstrap 0
  exit 1
fi

RO="$(getprop tokyopro.persist.ro)"
RW="$(getprop tokyopro.persist.rw)"
if [ "$RO" != "1" ] && [ "$RW" != "1" ]; then
  log "REFUSED: neither persist.ro nor persist.rw"
  setprop tokyopro.tee.bootstrap 0
  exit 1
fi

if [ "$(getprop tokyopro.trustonic.bootstrapped)" = "1" ]; then
  log "idempotent: already bootstrapped"
  exit 0
fi

# Controller owns full start path; this wrapper is legacy fallback only.
log "authorized (ro=$RO rw=$RW) — prefer controller; marking bootstrap"
setprop tokyopro.tee.bootstrap 1
setprop tokyopro.trustonic.bootstrapped 1
exit 0
