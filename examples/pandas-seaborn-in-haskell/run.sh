#!/usr/bin/env bash
# =============================================================================
# 記事のコードを最初から最後まで走らせる。
#
#   bash run.sh            図を figures/ に出す
#   bash run.sh out        図を out/ に出す
#
# データが無ければ先に取得する (このリポジトリは CSV を再配布しない)。
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${1:-$ROOT/figures}"

bash "$ROOT/scripts/fetch-data.sh"

echo
echo "== Haskell (hanalyze + hgg) =="
cd "$ROOT"
cabal run -v0 article-penguins-public -- "$OUT" "$ROOT/data/penguins.csv"

if command -v python3 >/dev/null 2>&1 && python3 -c 'import seaborn' >/dev/null 2>&1; then
  echo
  echo "== Python (pandas + seaborn + statsmodels) =="
  python3 "$ROOT/penguins.py" "$OUT" "$ROOT/data/penguins.csv"
else
  echo
  echo "(Python 側はスキップ: pandas / seaborn / statsmodels が要ります)"
fi

echo
echo "図の出力先: $OUT"
