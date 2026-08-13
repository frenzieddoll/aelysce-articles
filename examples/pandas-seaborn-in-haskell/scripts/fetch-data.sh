#!/usr/bin/env bash
# =============================================================================
# Palmer penguins のデータを取得する。
#
# このリポジトリは CSV を再配布せず、配布元から取得する方針。走らせると
# data/penguins.csv ができる。
#
# 取得元 = Rdatasets (Vincent Arel-Bundock 氏) が配信している R パッケージ
#          palmerpenguins のデータ。元データは Palmer Station Antarctica LTER /
#          Kristen Gorman 博士による観測 (CC0)。
#
# 記事の数値・図はこのファイル (sha256 は下記 EXPECTED_SHA256) で再現している。
# 配布元が更新された場合はハッシュが合わなくなるので警告を出す (中断はしない)。
# =============================================================================
set -euo pipefail

URL="https://vincentarelbundock.github.io/Rdatasets/csv/palmerpenguins/penguins.csv"
EXPECTED_SHA256="3c4c14fd9d1b3466dff2e046627cc32814ab6226c0e228c55f24e896a93a89b1"

# このスクリプトの 1 つ上 (= プロジェクト root) を基準にする
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/data/penguins.csv"

mkdir -p "$(dirname "$DEST")"

if [ -f "$DEST" ]; then
  echo "既に $DEST があります (再取得するなら消してください)"
else
  echo "取得中: $URL"
  curl -fsSL --max-time 60 "$URL" -o "$DEST"
  echo "保存しました: $DEST"
fi

ACTUAL="$(sha256sum "$DEST" | cut -d' ' -f1)"
if [ "$ACTUAL" = "$EXPECTED_SHA256" ]; then
  echo "sha256 一致 (記事と同じデータです)"
else
  echo "警告: sha256 が記事の検証時と異なります。配布元が更新された可能性があります。" >&2
  echo "  expected: $EXPECTED_SHA256" >&2
  echo "  actual  : $ACTUAL" >&2
  echo "  数値が記事と少しずれることがありますが、コードはそのまま動きます。" >&2
fi
