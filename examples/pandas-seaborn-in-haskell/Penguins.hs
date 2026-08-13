-- | 記事「pandas + seaborn の定番分析を Haskell でやってみる」のコード。
--
--   Palmer penguins を読み込み、要約統計 -> 散布図 -> 線形回帰 -> 回帰直線つき
--   散布図、の順に出します。数値・図は記事に載せたものと同じです。
--
--   データは同梱していないので、先に取得してください。
--
--   使い方 (このディレクトリから):
--     bash run.sh                                  -- 取得から図まで通しで
--   あるいは:
--     bash scripts/fetch-data.sh
--     cabal run article-penguins-public -- figures data/penguins.csv
module Main (main) where

import           System.Environment      (getArgs)
import           System.Directory        (createDirectoryIfMissing)
import           System.FilePath         ((</>))
import qualified Numeric.LinearAlgebra   as LA

-- Hackage dataframe (読み込み・整形・要約は dataframe の標準機能をそのまま使う)
import qualified DataFrame                         as D

-- hanalyze (hanalyze)
import           Hanalyze.Model.Core        (coefficientsV, fittedList, rSquared1)
import           Hanalyze.Model.Wrappers    (lmResult)
import           Hanalyze.Plot              ((|->), toPlot, lm)

-- hgg (hgg)
import           Graphics.Hgg.Easy
import           Graphics.Hgg.Frame                ((|>>))
import           Graphics.Hgg.DataFrame            ()   -- instance PlotData DataFrame
import           Graphics.Hgg.Backend.SVG          (saveSVGBound)

-- | 引数: [出力ディレクトリ] [CSV パス]。既定はこのディレクトリからの相対。
main :: IO ()
main = do
  args <- getArgs
  let outDir  = case args of (d:_)     -> d; _ -> "../figures"
      csvPath = case args of (_:c:_)   -> c; _ -> "data/penguins.csv"
  createDirectoryIfMissing True outDir

  -- 1. CSV を読む (pandas: pd.read_csv)
  raw <- D.readCsv csvPath

  -- 2. 欠測行を落とす (pandas: df.dropna(subset=[...]))
  --    filterAllJust だと sex 等 無関係な列の NA まで巻き込むので、使う列だけに掛ける。
  let df = foldr D.filterJust raw ["flipper_length_mm", "body_mass_g", "species"]

  -- 3. 中身を見る (pandas: df.describe())
  --    dataframe の summarize が数値列ごとに記述統計を出す。
  putStrLn "== summarize =="
  print . D.summarize . D.select ["flipper_length_mm", "body_mass_g"] $ df

  -- 4. 散布図 (seaborn: sns.scatterplot(hue="species"))
  --    DataFrame をそのまま |>> に渡し、列名で描く。
  --    散布図と軸ラベルは 2 枚目でも使うので束ねておく (VisualSpec は Monoid)。
  let scatterBase :: VisualSpec
      scatterBase =
           layer (scatter "flipper_length_mm" "body_mass_g"
                    <> colorBy "species" <> size 5 <> alpha 0.85)
        <> xLabel "flipper length (mm)"
        <> yLabel "body mass (g)"

  saveSVGBound (outDir </> "01-scatter.svg") $
    df |>> scatterBase <> title "Palmer penguins"

  -- 5. 回帰を当てる (statsmodels: smf.ols(...).fit())
  --    fit も同じ DataFrame から列名で行う。
  let fit  = df |-> lm "flipper_length_mm" "body_mass_g"
      res  = lmResult fit
  putStrLn "== LM =="
  case LA.toList $ coefficientsV res of
    (b0:b1:_) -> do
      putStrLn $ "  intercept = " ++ show b0
      putStrLn $ "  slope     = " ++ show b1
    _ -> putStrLn "  (係数が取れませんでした)"
  putStrLn $ "  r2        = " ++ show (rSquared1 res)
  putStrLn $ "  n         = " ++ show (length $ fittedList res)

  -- 6. 回帰直線を重ねる (seaborn: scatterplot + regplot)
  saveSVGBound (outDir </> "02-lm.svg") $
    df |>> scatterBase <> toPlot fit
        <> title "flipper length -> body mass (LM + 95% CI)"

  putStrLn $ "図を書き出しました: " ++ outDir
