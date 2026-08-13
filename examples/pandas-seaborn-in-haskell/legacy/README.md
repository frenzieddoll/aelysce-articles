# 付録 — 自作ライブラリが無かった頃はどう書いたか

記事の「おまけ」節のコードです。`dataframe` も hanalyze も hgg も使わず、同じことを
既存の Hackage パッケージだけで書くとどうなるかを示す対照実装です。

| 役割 | ライブラリ |
| :-- | :-- |
| CSV | [cassava](https://hackage.haskell.org/package/cassava) |
| 統計 | [statistics](https://hackage.haskell.org/package/statistics) |
| 作図 | [Chart](https://hackage.haskell.org/package/Chart) + [Chart-diagrams](https://hackage.haskell.org/package/Chart-diagrams) |

**出力される数値は本体 (`../Penguins.hs`) と一致します。**

## 動かす

データは 1 つ上の階層と共有します。まだ取得していなければ先に取得してください。

```bash
bash ../scripts/fetch-data.sh
cabal run article-penguins-legacy -- figures ../data/penguins.csv
```

`figures/` に `legacy-01-scatter.svg` と `legacy-02-lm.svg` が出ます。
