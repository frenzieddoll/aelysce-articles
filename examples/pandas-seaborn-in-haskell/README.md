# pandas + seaborn の定番分析を Haskell でやってみる — コード一式

記事「[pandas + seaborn の定番分析を Haskell でやってみる](../../articles/pandas-seaborn-in-haskell.md)」
で使ったコードです。Hackage の公開パッケージだけでビルドできます。

| ファイル | 中身 |
| :-- | :-- |
| `Penguins.hs` | Haskell 側 (dataframe + hanalyze + hgg) |
| `penguins.py` | Python 側 (pandas + seaborn + statsmodels) — 対照実装 |
| `article-penguins-public.cabal` | 依存の定義 |
| `scripts/fetch-data.sh` | データの取得 (下記) |
| `run.sh` | データ取得 → Haskell → Python を通しで実行 |
| `legacy/` | 記事の「おまけ」— 自作ライブラリを使わずに同じことを書いた版 (下記) |

## 動かす

```bash
bash run.sh
```

図が `figures/` に出ます。Haskell だけ動かすなら:

```bash
bash scripts/fetch-data.sh
cabal run article-penguins-public -- figures data/penguins.csv
```

必要なのは GHC 9.6 系と cabal です (記事は **GHC 9.6.7** で検証)。`hmatrix` が
BLAS/LAPACK を要求するので、Debian/Ubuntu なら
`sudo apt install libblas-dev liblapack-dev` を先に入れてください。

Python 側は任意です。動かすなら `pandas` / `seaborn` / `statsmodels` を入れてください。

## データについて

**このリポジトリは CSV を同梱していません。**`scripts/fetch-data.sh` が配布元から
取得します (`data/penguins.csv` に置かれます)。

- データ: **Palmer penguins** — Palmer Station Antarctica LTER と Kristen Gorman 博士に
  よる観測データ (CC0)
- 取得元: [Rdatasets](https://vincentarelbundock.github.io/Rdatasets/) が配信している
  R パッケージ [palmerpenguins](https://allisonhorst.github.io/palmerpenguins/) のデータ

記事の数値・図を再現したものと同じファイルかどうかを sha256 で照合します。配布元が
更新されてハッシュが変わった場合は警告が出ますが、コードはそのまま動きます。

## 期待される出力

```
== LM ==
  intercept = -5780.831358077073
  slope     = 49.685566406100094
  r2        = 0.758992519357118
  n         = 342
```

Python 側 (statsmodels) も同じ値になります。

## おまけ — 自作ライブラリが無かった頃はどう書いたか

`legacy/` は、`dataframe` も hanalyze も hgg も使わず、同じことを既存の Hackage
パッケージだけで書いた対照実装です。CSV は
[cassava](https://hackage.haskell.org/package/cassava)、統計は
[statistics](https://hackage.haskell.org/package/statistics)、作図は
[Chart](https://hackage.haskell.org/package/Chart) +
[Chart-diagrams](https://hackage.haskell.org/package/Chart-diagrams)。
**出力される数値は本体と一致します。**

データは 1 つ上の階層と共有します。

```bash
bash scripts/fetch-data.sh          # まだ取得していなければ
cd legacy
cabal run article-penguins-legacy -- figures ../data/penguins.csv
```

`legacy/figures/` に `legacy-01-scatter.svg` と `legacy-02-lm.svg` が出ます。
