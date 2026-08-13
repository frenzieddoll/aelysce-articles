# ∀LIC∃ Project — 記事とサンプルコード

(ASCII: Aelysce Project)

Qiita / Zenn に投稿している技術記事の本文と、記事で使ったコード一式を置いています。
記事のコードは**すべて実際にビルド・実行した結果**で、載せている数値や図に手打ちは
ありません。

## 記事

| 記事 | 内容 | コード |
| :-- | :-- | :-- |
| [pandas + seaborn の定番分析を Haskell でやってみる](articles/pandas-seaborn-in-haskell.md) | CSV 読み込み → 要約統計 → 散布図 → 回帰 → 回帰直線の重ね描きを、pandas + seaborn + statsmodels と並べて書く | [examples/pandas-seaborn-in-haskell](examples/pandas-seaborn-in-haskell) |

## 出てくるライブラリ

記事で使っている自作ライブラリです。どちらも Hackage にあります。

- **[hanalyze](https://hackage.haskell.org/package/hanalyze)** — 統計ツールキット
  (回帰・ベイズ・実験計画法・機械学習)。[GitHub](https://github.com/frenzieddoll/hanalyze)
- **[hgg](https://hackage.haskell.org/package/hgg)** — Haskell Grammar of Graphics。
  レイヤを重ねて図を組むプロットライブラリ。[GitHub](https://github.com/frenzieddoll/hgg)

データフレームは [dataframe](https://hackage.haskell.org/package/dataframe)
(Michael Chavinda 氏) にそのまま乗っています。

## 構成

```
articles/   記事の本文 (1 記事 = 1 Markdown)
images/     記事の図の原本 (本文は投稿先にアップロードした画像を参照します)
examples/   記事のコード一式 (そのままビルドして走ります)
```

各 `examples/<記事>/` で `bash run.sh` を実行すると、データの取得から図の生成まで
通しで走ります。

## データについて

**データファイルは同梱していません。**各 example の `scripts/fetch-data.sh` が配布元から
取得します。取得元と出典は example の README に書いてあります。

## ライセンス

- **コード** (`examples/`) — BSD-3-Clause ([LICENSE](LICENSE))
- **記事本文と図** (`articles/`, `images/`) — [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.ja)

## このリポジトリについて

記事本文 (`articles/`)・図 (`images/`)・コード (`examples/`) は、執筆に使っている
別のリポジトリから同期しています。記事の誤りやコードの不具合を見つけた場合は
[Issue](https://github.com/frenzieddoll/aelysce-articles/issues) で教えていただけると
助かります (これらのファイルへの Pull Request は同期で上書きされてしまうため、
Issue の方が確実です)。
