"""記事 I-1 の Python 側 (pandas + seaborn + statsmodels) 参照実装。

記事本文に載せる Python コードはこのファイルから引用する (想像で書いたコードは
載せない)。Haskell 側 (Penguins.hs) と同じ手順・同じ列を扱い、出力が一致することを
確かめるために実際に走らせる。

引数は Haskell 側 (Penguins.hs) と同じ: [出力ディレクトリ] [CSV パス]。
既定値もこのディレクトリからの相対で揃えてある。

使い方 (このディレクトリから):
    ../../../../aelysce-analyze/bench/venv/bin/python penguins.py ../figures
"""

import sys
import pathlib

import pandas as pd
import seaborn as sns
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import statsmodels.formula.api as smf

out_dir = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "../figures")
csv_path = sys.argv[2] if len(sys.argv) > 2 else "data/penguins.csv"
out_dir.mkdir(parents=True, exist_ok=True)

# 1. CSV を読む
raw = pd.read_csv(csv_path)

# 2. 欠測行を落とす (Haskell 側の foldr D.filterJust と同じ 3 列を対象にする)
df = raw.dropna(subset=["flipper_length_mm", "body_mass_g", "species"])

# 3. 中身を見る
print("== body_mass_g ==")
print(df["body_mass_g"].describe())
print("== flipper_length_mm ==")
print(df["flipper_length_mm"].describe())

# 4. 散布図 (種で色分け)
plt.figure(figsize=(6.5, 4))
sns.scatterplot(data=df, x="flipper_length_mm", y="body_mass_g", hue="species")
plt.title("Palmer penguins")
plt.xlabel("flipper length (mm)")
plt.ylabel("body mass (g)")
plt.tight_layout()
plt.savefig(out_dir / "py-01-scatter.png", dpi=800 / 6.5)  # 幅 800px (figsize 6.5 inch)
plt.close()

# 5. 回帰を当てる
fit = smf.ols("body_mass_g ~ flipper_length_mm", data=df).fit()
print("== OLS ==")
print(f"  intercept = {fit.params['Intercept']:.6f}")
print(f"  slope     = {fit.params['flipper_length_mm']:.6f}")
print(f"  r2        = {fit.rsquared:.6f}")
print(f"  n         = {int(fit.nobs)}")

# 6. 回帰直線つき散布図
#    Haskell 側 (scatterBase <> toPlot fit) と対等にするため、散布図は種で色分けし、
#    その上に全体の回帰直線 + 95% CI を重ねる (regplot の散布は描かせない)。
plt.figure(figsize=(6.5, 4))
sns.scatterplot(data=df, x="flipper_length_mm", y="body_mass_g", hue="species")
sns.regplot(data=df, x="flipper_length_mm", y="body_mass_g",
            scatter=False, color="C0")
plt.title("flipper length -> body mass (OLS + 95% CI)")
plt.xlabel("flipper length (mm)")
plt.ylabel("body mass (g)")
plt.tight_layout()
plt.savefig(out_dir / "py-02-lm.png", dpi=800 / 6.5)  # 幅 800px (figsize 6.5 inch)
plt.close()

print(f"図を書き出しました: {out_dir}")
