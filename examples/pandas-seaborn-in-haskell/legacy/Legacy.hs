{-# LANGUAGE OverloadedStrings #-}
-- | 記事 I-1 付録 — dataframe / hgg / hanalyze が「無かった頃」の同等実装。
--
--   CSV    = cassava
--   統計   = statistics (Statistics.Sample / Statistics.Quantile / Statistics.Regression)
--   作図   = Chart + Chart-diagrams backend
--
--   本体 (Penguins.hs) と同じ数値・同じ図を出す対照実装です。自作ライブラリを
--   一切使わないので、Hackage の既存パッケージだけで閉じています。
--
--   引数は本体と同じ: [出力ディレクトリ] [CSV パス]。
--
--   使い方 (このディレクトリから):
--     bash ../scripts/fetch-data.sh                        -- データが無ければ先に取得
--     cabal run article-penguins-legacy -- figures ../data/penguins.csv
module Main (main) where

import           System.Environment              (getArgs)
import           System.Directory                (createDirectoryIfMissing)
import           System.FilePath                 ((</>))
import           Data.Maybe                      (mapMaybe)
import           Data.List                       (nub, sort)
import qualified Data.ByteString.Lazy            as BL
import           Data.Text                       (Text)
import qualified Data.Text                       as T
import qualified Data.Vector                     as V
import qualified Data.Vector.Unboxed             as U
import           Text.Read                       (readMaybe)

import           Data.Csv                        (FromNamedRecord (..), (.:), decodeByName)

import qualified Statistics.Sample               as S
import qualified Statistics.Quantile             as Q
import           Statistics.Regression           (olsRegress)
import           Statistics.Distribution         (quantile)
import           Statistics.Distribution.StudentT (studentT)

import           Graphics.Rendering.Chart.Easy
import           Graphics.Rendering.Chart.Backend.Diagrams (toFile, FileOptions (..), FileFormat (SVG), loadSansSerifFonts)

-- ===========================================================================
-- 1. CSV を読む — 行の型を自分で定義し、"NA" を自分で Maybe にする
-- ===========================================================================

data Row = Row
  { rSpecies :: !Text
  , rFlipper :: !(Maybe Double)
  , rMass    :: !(Maybe Double)
  }

instance FromNamedRecord Row where
  parseNamedRecord m =
    Row <$> m .: "species"
        <*> (naDouble <$> m .: "flipper_length_mm")
        <*> (naDouble <$> m .: "body_mass_g")

-- | "NA" や空欄を欠測として扱う (CSV は全部文字列なので自分で判断する)。
naDouble :: Text -> Maybe Double
naDouble t
  | T.null s || s == "NA" || s == "NaN" = Nothing
  | otherwise                           = readMaybe (T.unpack s)
  where s = T.strip t

-- ===========================================================================

main :: IO ()
main = do
  args <- getArgs
  let outDir  = case args of (d:_)   -> d; _ -> "../figures-legacy"
      csvPath = case args of (_:c:_) -> c; _ -> "../code/data/penguins.csv"
  createDirectoryIfMissing True outDir

  -- 1. CSV を読む
  bs <- BL.readFile csvPath
  rows <- case decodeByName bs of
            Left err        -> error ("CSV の読み込みに失敗: " ++ err)
            Right (_, rs)   -> pure (V.toList rs :: [Row])

  -- 2. 欠測行を落とす — 3 列すべてが揃っている行だけ残す
  let complete = mapMaybe keep rows
      keep r = case (rFlipper r, rMass r) of
                 (Just x, Just y) -> Just (rSpecies r, x, y)
                 _                -> Nothing
      xs = U.fromList [ x | (_, x, _) <- complete ]
      ys = U.fromList [ y | (_, _, y) <- complete ]

  -- 3. 中身を見る — 統計量を 1 つずつ呼んで自分で並べる
  putStrLn "== summarize (自前) =="
  putStrLn "Statistic | flipper_length_mm | body_mass_g"
  mapM_ (putStrLn . statLine xs ys)
    [ ("Count",    \v -> fromIntegral (U.length v))
    , ("Mean",     S.mean)
    , ("Minimum",  U.minimum)
    , ("25%",      Q.quantile Q.s 1 4)
    , ("Median",   Q.quantile Q.s 2 4)
    , ("75%",      Q.quantile Q.s 3 4)
    , ("Max",      U.maximum)
    , ("StdDev",   S.stdDev)
    , ("IQR",      \v -> Q.quantile Q.s 3 4 v - Q.quantile Q.s 1 4 v)
    , ("Skewness", S.skewness)
    ]

  -- 4. 回帰を当てる — 戻り値は (係数ベクトル, R²) のタプルだけ
  --    ★係数の並びは [slope, intercept] (intercept が末尾)
  let (coefs, r2) = olsRegress [xs] ys
      slope     = coefs U.! 0
      intercept = coefs U.! 1
      n         = U.length xs
  putStrLn "== LM =="
  putStrLn $ "  intercept = " ++ show intercept
  putStrLn $ "  slope     = " ++ show slope
  putStrLn $ "  r2        = " ++ show r2
  putStrLn $ "  n         = " ++ show n

  -- 5. 95% 信頼区間の帯を自分で計算する
  --    ŷ ± t(0.975, n-2) · s · sqrt(1/n + (x-x̄)²/Sxx)
  let xbar = S.mean xs
      sxx  = U.sum (U.map (\x -> (x - xbar) ** 2) xs)
      yhat x = intercept + slope * x
      rss  = U.sum (U.zipWith (\x y -> (y - yhat x) ** 2) xs ys)
      sigma = sqrt (rss / fromIntegral (n - 2))
      tcrit = quantile (studentT (fromIntegral n - 2)) 0.975
      seAt x = sigma * sqrt (1 / fromIntegral n + (x - xbar) ** 2 / sxx)
      gridX  = [ U.minimum xs + (U.maximum xs - U.minimum xs) * fromIntegral i / 100
               | i <- [0 :: Int .. 100] ]
      band   = [ (x, (yhat x - tcrit * seAt x, yhat x + tcrit * seAt x)) | x <- gridX ]
      fitLine = [ (x, yhat x) | x <- gridX ]

  -- 6. 図を描く — 種ごとに系列を自分で分け、帯・線・散布を順に積む
  let species = sort (nub [ sp | (sp, _, _) <- complete ])
      ptsOf sp = [ (x, y) | (s, x, y) <- complete, s == sp ]
      opts = FileOptions (624, 384) SVG loadSansSerifFonts

  toFile opts (outDir </> "legacy-01-scatter.svg") $ do
    layout_title .= "Palmer penguins"
    layout_x_axis . laxis_title .= "flipper length (mm)"
    layout_y_axis . laxis_title .= "body mass (g)"
    mapM_ (\sp -> plot (points (T.unpack sp) (ptsOf sp))) species

  toFile opts (outDir </> "legacy-02-lm.svg") $ do
    layout_title .= "flipper length -> body mass (LM + 95% CI)"
    layout_x_axis . laxis_title .= "flipper length (mm)"
    layout_y_axis . laxis_title .= "body mass (g)"
    plot (fillBetween "95% CI" band)
    mapM_ (\sp -> plot (points (T.unpack sp) (ptsOf sp))) species
    plot (line "LM" [fitLine])

  putStrLn $ "図を書き出しました: " ++ outDir

-- | 1 統計量の行を「列ごとに関数を適用して」自分で組む。
statLine :: U.Vector Double -> U.Vector Double
         -> (String, U.Vector Double -> Double) -> String
statLine xs ys (name, f) =
  pad 9 name ++ " | " ++ pad 17 (show (round2 (f xs))) ++ " | " ++ show (round2 (f ys))
  where
    pad k s = s ++ replicate (k - length s) ' '
    round2 v = fromIntegral (round (v * 100) :: Integer) / 100 :: Double

-- | 帯を塗るための Chart ヘルパ。
fillBetween :: String -> [(Double, (Double, Double))] -> EC (Layout Double Double) (PlotFillBetween Double Double)
fillBetween title vs = liftEC $ do
  plot_fillbetween_title .= title
  color <- takeColor
  plot_fillbetween_style .= solidFillStyle (dissolve 0.25 color)
  plot_fillbetween_values .= vs
