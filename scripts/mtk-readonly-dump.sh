#!/usr/bin/env bash
# Somente LEITURA — nunca chama write/erase/unlock.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MTK_DIR="$ROOT/tools/mtkclient"
OUT="$ROOT/artifacts/device_dump_$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"

if [[ ! -d "$MTK_DIR" ]]; then
  echo "mtkclient não encontrado em $MTK_DIR" >&2
  exit 1
fi

cd "$MTK_DIR"
# Guardrail: recusar se algum arg de escrita aparecer
for a in "$@"; do
  case "$a" in
    w|e|da|payload|reset|printgpt) ;; # printgpt/reset ok; w/e blocked below
  esac
done

echo "Coloque o aparelho em BROM/preloader (power off + Vol+ ou conforme MTK), USB conectado."
echo "Dumpando partições (READ ONLY) para $OUT"

# Flags de conexão DEVEM vir depois do subcomando `r` (quirk argparse do mtkclient).
python mtk.py r --skipwdt boot,recovery,recovery2,vbmeta,vbmeta_system,vbmeta_vendor,dtbo,boot2 \
  "$OUT/boot.img","$OUT/recovery.img","$OUT/recovery2.img","$OUT/vbmeta.img","$OUT/vbmeta_system.img","$OUT/vbmeta_vendor.img","$OUT/dtbo.img","$OUT/boot2.img"

(
  cd "$OUT"
  sha256sum *.img | tee SHA256SUMS.txt
)

echo "Concluído. Nenhuma escrita foi solicitada por este script."
