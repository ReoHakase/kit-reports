#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習I",
  title: "ヒューマンインタフェース 第1週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))

= 目的

外界の刺激と知覚の間に生じる不一致（錯視現象）を理解し、認知特性の実験・分析手法を学ぶことを目的とする。本実験では、ミュラー・リヤー錯視（Müller-Lyer illusion）を題材として、矢羽角度が錯視量に与える影響を調査し、統計的手法（t検定、分散分析）を用いてデータを分析する。

= 実験方法

== 実験概要

標準刺激として主線$10 ["cm"]$、矢羽$3 ["cm"]$の線分を用い、5種類の鋏角（$60 degree$, $120 degree$, $180 degree$, $240 degree$, $300 degree$）について、比較刺激（可変線分）をスライドして「等しく見える長さ」（PSE: Point of Subjective Equality）を求めた。

== 実験手順

測定は @ExperimentProcedure のように2系列で実施した。*上昇系列(A)*：短く見える方から調整、*下降系列(D)*：長く見える方から調整。

#figure(
  caption: "各系列の実験手順（スライドから引用）",
  image("figs/week1/measure.png", width: 50%),
)<ExperimentProcedure>

各条件について8回ずつ測定し、計40試行を実施した。順序効果を避けるため、被験者ごとに課題順序を生まれた月によりカウンターバランスした。

= 実験器具・実験環境

実験には以下のソフトウェアと環境を使用した。
- M4 Pro MacBook Pro + Windows 11 on Parallels Desktop: 実験プログラム実行用の仮想マシン環境
- Visual Studio 2022：実験プログラムの実行環境
- R / Rコマンダー：統計分析ツール
- Microsoft Excel：データ整理

= 結果

== 個人実験結果

実験者個人の測定結果を@PersonalResult に示す。各角度条件について、上昇系列(A)と下降系列(D)をそれぞれ4回ずつ、計8回測定した。条件AとDはそれぞれ上昇系列と下降系列を示す。

#figure(
  caption: "個人の実験結果（白田連大、8月生まれ用）",
  table(
    columns: (auto, auto, auto, auto, auto, auto, auto),
    table.hline(stroke: 0.5pt),
    [試行順], [条件], [120° \ $["cm"]$], [300° \ $["cm"]$], [180° \ $["cm"]$], [240° \ $["cm"]$], [60° \ $["cm"]$],
    table.hline(stroke: 0.5pt),
    [1], [A], [9.52], [10.91], [9.75], [10.63], [8.9],
    [2], [D], [9.06], [11.33], [10.12], [10.81], [9.62],
    [3], [D], [9.7], [11.4], [10.23], [10.84], [8.81],
    [4], [A], [9.2], [11.21], [9.53], [10.8], [9.11],
    [5], [A], [9.51], [11.77], [9.51], [10.61], [9.31],
    [6], [D], [9.33], [11.15], [9.81], [10.99], [9.65],
    [7], [D], [9.81], [11.45], [9.97], [10.65], [9.26],
    [8], [A], [9.04], [11.24], [9.78], [10.86], [9.31],
    table.hline(stroke: 0.5pt),
  )
)<PersonalResult>

個人の実験結果から各条件の平均値と錯視量を算出した結果を@PersonalStats に示す。錯視量は$I = "PSE" - 10 ["cm"]$として算出した。負の値は標準刺激より短く知覚されたことを、正の値は長く知覚されたことを示す。

#figure(
  caption: "個人の実験結果の統計量",
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    table.hline(stroke: 0.5pt),
    [統計量], [60° \ $["cm"]$], [120° \ $["cm"]$], [180° \ $["cm"]$], [240° \ $["cm"]$], [300° \ $["cm"]$],
    table.hline(stroke: 0.5pt),
    [条件A 平均], [9.16], [9.32], [9.64], [10.73], [11.28],
    [条件A 錯視量(I)], [-0.84], [-0.68], [-0.36], [0.73], [1.28],
    [条件D 平均], [9.34], [9.48], [10.03], [10.82], [11.33],
    [条件D 錯視量(I)], [-0.67], [-0.53], [0.03], [0.82], [1.33],
    table.hline(stroke: 0.5pt),
  )
)<PersonalStats>

== 共有データ（9班・10班統合）

統計的検定を行うため、9班と10班の被験者14名分のデータを統合した。統合データを@SharedData に示す。表中のAとDはそれぞれ上昇系列と下降系列を示し、各値は同様に錯視量$I = "PSE" - 10 ["cm"]$である。

#figure(
  caption: [9班・10班の錯視量(I)の実験結果 `subs.xlsx`],
  table(
    columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [被験者 No.\ `sub.NO`], [60A \ $["cm"]$], [60D \ $["cm"]$], [120A \ $["cm"]$], [120D \ $["cm"]$], [180A \ $["cm"]$], [180D \ $["cm"]$], [240A \ $["cm"]$], [240D \ $["cm"]$], [300A \ $["cm"]$], [300D \ $["cm"]$]
    ),
    table.hline(stroke: 0.5pt),
    [1], [-0.61], [-0.65], [-0.77], [-0.31], [-0.23], [0.01], [1.09], [1.02], [1.98], [2.22],
    [2], [-0.86], [0.02], [-0.94], [-0.68], [-0.20], [0.12], [0.32], [0.69], [0.62], [1.45],
    [3], [-0.54], [-1.03], [-0.64], [-0.89], [-0.02], [-0.10], [0.49], [-0.09], [-0.13], [-0.34],
    [4], [-1.07], [-0.74], [-1.19], [-0.87], [-0.14], [0.05], [0.21], [1.07], [1.31], [1.79],
    [5], [0.24], [0.01], [-0.43], [-0.60], [0.29], [0.02], [1.12], [1.45], [1.39], [1.62],
    [6], [-1.64], [-1.17], [-1.08], [-0.77], [-0.94], [-0.71], [0.50], [1.10], [1.27], [2.03],
    [7], [0.20], [-0.37], [0.72], [0.39], [0.15], [0.04], [-1.24], [-1.88], [-1.61], [-1.76],
    [8], [-2.22], [-2.40], [-0.80], [-1.09], [-0.78], [0.25], [0.66], [0.78], [1.82], [2.50],
    [9], [-0.93], [-0.32], [-0.76], [-0.12], [-0.34], [0.16], [0.90], [1.78], [1.72], [2.11],
    [10], [-1.50], [-1.36], [-1.18], [-0.75], [-0.35], [-0.43], [0.07], [0.28], [0.66], [0.79],
    [11], [-2.82], [-2.70], [-1.85], [-1.86], [-0.12], [-0.05], [0.63], [0.72], [1.20], [1.56],
    [12], [-0.84], [-0.67], [-0.68], [-0.53], [-0.36], [0.03], [0.73], [0.82], [1.28], [1.33],
    [13], [-1.08], [-1.06], [-1.21], [-0.93], [-0.22], [-0.30], [0.27], [0.71], [1.10], [1.22],
    [14], [-1.29], [-1.43], [-0.79], [-1.45], [-1.00], [-1.27], [-1.77], [-2.19], [-2.55], [-2.96],
    table.hline(stroke: 0.5pt),
  )
)<SharedData>

また、平均値プロット、上昇系列(A)の被験者毎プロット、下降系列(D)の被験者毎プロットをそれぞれ @SharedDataAvgPlot 、@SharedDataAPlot、@SharedDataDPlot に示す。概ねの被験者では角度と錯視量(I)に正の相関があるように見えるが、被験者7と被験者14は例外であり、角度が大きくなるにつれて錯視量(I)が減少する傾向が見られた。

#figure(
  caption: [9班・10班の錯視量(I)の平均値プロット (横軸: 角度条件 (deg), 縦軸: 錯視量(I) (cm))],
  image("figs/week1/mlavg.png", width: 75%),
)<SharedDataAvgPlot>

#figure(
  caption: [9班・10班の錯視量(I)の上昇系列(A)の被験者毎プロット (横軸: 角度条件 (deg), 縦軸: 錯視量(I) (cm))],
  image("figs/week1/mla.png", width: 75%),
)<SharedDataAPlot>

#figure(
  caption: [9班・10班の錯視量(I)の下降系列(D)の被験者毎プロット (横軸: 角度条件 (deg), 縦軸: 錯視量(I) (cm))],
  image("figs/week1/mld.png", width: 75%),
)<SharedDataDPlot>


また、Rコマンダーを使った統計分析のために、上昇系列(A)と下降系列(D)の錯視量(I)をそれぞれ @AngleData のように `angle_i_a.xlsx` と `angle_i_d.xlsx`にまとめた。この形式は、各角度条件ごとに14名の被験者の錯視量がまとめられており、分散分析に適した形式となっている。

#figure(
  caption: [上昇系列(A) `angle_i_a.xlsx` と下降系列(D) `angle_i_d.xlsx` の錯視量データ（抜粋）],
  grid(
    columns: 2,
    column-gutter: 1em,
    // 上昇系列(A)
    table(
      columns: (auto, auto),
      align: center,
      table.hline(stroke: 0.5pt),
      table.header(
        [*上昇系列(A)*], [],
        [角度条件\ `angle`], [錯視量 $I$\ $["cm"]$]
      ),
      table.hline(stroke: 0.5pt),
      [60A], [-0.61],
      [60A], [-0.86],
      [60A], [-0.54],
      [$dots.v$], [$dots.v$],
      [60A], [-1.29],
      table.vline(x: 1, stroke: 0.5pt),
      [120A], [-0.77],
      [120A], [-0.94],
      [120A], [-0.64],
      [$dots.v$], [$dots.v$],
      [120A], [-0.79],
      table.vline(x: 1, stroke: 0.5pt),
      [180A], [-0.23],
      [180A], [-0.20],
      [180A], [-0.02],
      [$dots.v$], [$dots.v$],
      [180A], [-1.00],
      table.vline(x: 1, stroke: 0.5pt),
      [240A], [1.09],
      [240A], [0.32],
      [240A], [0.49],
      [$dots.v$], [$dots.v$],
      [240A], [-1.77],
      table.vline(x: 1, stroke: 0.5pt),
      [300A], [1.98],
      [300A], [0.62],
      [300A], [-0.13],
      [$dots.v$], [$dots.v$],
      [300A], [-2.55],
      table.hline(stroke: 0.5pt),
    ),
    // 下降系列(D)
    table(
      columns: (auto, auto),
      align: center,
      table.hline(stroke: 0.5pt),
      table.header(
        [*下降系列(D)*], [],
        [角度条件\ `angle`], [錯視量 $I$\ $["cm"]$]
      ),
      table.hline(stroke: 0.5pt),
      [60D], [-0.65],
      [60D], [0.02],
      [60D], [-1.03],
      [$dots.v$], [$dots.v$],
      [60D], [-1.43],
      table.vline(x: 1, stroke: 0.5pt),
      [120D], [-0.31],
      [120D], [-0.68],
      [120D], [-0.89],
      [$dots.v$], [$dots.v$],
      [120D], [-1.45],
      table.vline(x: 1, stroke: 0.5pt),
      [180D], [0.01],
      [180D], [0.12],
      [180D], [-0.10],
      [$dots.v$], [$dots.v$],
      [180D], [-1.27],
      table.vline(x: 1, stroke: 0.5pt),
      [240D], [1.02],
      [240D], [0.69],
      [240D], [-0.09],
      [$dots.v$], [$dots.v$],
      [240D], [-2.19],
      table.vline(x: 1, stroke: 0.5pt),
      [300D], [2.22],
      [300D], [1.45],
      [300D], [-0.34],
      [$dots.v$], [$dots.v$],
      [300D], [-2.96],
      table.hline(stroke: 0.5pt),
    ),
  )
)<AngleData>

= 考察

== 検証課題①：上昇系列と下降系列の差

上昇系列(A)と下降系列(D)で錯視量(I)に差があるかを検証するため、各角度条件（$60 degree$, $120 degree$, $180 degree$, $240 degree$, $300 degree$）について対応のあるt検定を実施した。有意水準を$alpha = 0.05$として、帰無仮説「上昇系列と下降系列の錯視量に差がない」を検定した。

対応のあるt検定の実施例を@TTestCode に示す。

#figure(
  caption: "対応のあるt検定の実施と結果（Rコマンダー）",
  sourcecode(```r
> with(reo1, (t.test(X60A, X60D, alternative='two.sided', 
                     conf.level=.95, paired=TRUE)))

	Paired t-test

data:  X60A and X60D
t = -0.74008, df = 13, p-value = 0.4724
alternative hypothesis: true mean difference is not equal to 0
95 percent confidence interval:
 -0.3128275  0.1531847
sample estimates:
mean difference 
    -0.07982143 

> with(reo1, (t.test(X120A, X120D, alternative='two.sided', 
                     conf.level=.95, paired=TRUE)))

	Paired t-test

data:  X120A and X120D
t = -0.82301, df = 13, p-value = 0.4253
alternative hypothesis: true mean difference is not equal to 0
95 percent confidence interval:
 -0.2959534  0.1326676
sample estimates:
mean difference 
    -0.08164286 

> with(reo1, (t.test(X180A, X180D, alternative='two.sided', 
                     conf.level=.95, paired=TRUE)))

	Paired t-test

data:  X180A and X180D
t = -1.5783, df = 13, p-value = 0.1385
alternative hypothesis: true mean difference is not equal to 0
95 percent confidence interval:
 -0.34737251  0.05408679
sample estimates:
mean difference 
     -0.1466429 

> with(reo1, (t.test(X240A, X240D, alternative='two.sided', 
                     conf.level=.95, paired=TRUE)))

	Paired t-test

data:  X240A and X240D
t = -1.2893, df = 13, p-value = 0.2198
alternative hypothesis: true mean difference is not equal to 0
95 percent confidence interval:
 -0.4391846  0.1108989
sample estimates:
mean difference 
     -0.1641429 

> with(reo1, (t.test(X300A, X300D, alternative='two.sided', 
                     conf.level=.95, paired=TRUE)))

	Paired t-test

data:  X300A and X300D
t = -2.556, df = 13, p-value = 0.02392
alternative hypothesis: true mean difference is not equal to 0
95 percent confidence interval:
 -0.46182771 -0.03874372
sample estimates:
mean difference 
     -0.2502857 
```)
)<TTestCode>

5つの角度条件すべてについてt検定を実施した結果を@TTestResults に示す。

#figure(
  caption: "対応のあるt検定の結果",
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [角度条件], [t値], [自由度\ df], [p値], [平均差\ $["cm"]$], [判定]
    ),
    table.hline(stroke: 0.5pt),
    [$60 degree$], [-0.740], [13], [0.472], [-0.080], [有意差なし],
    [$120 degree$], [-0.823], [13], [0.425], [-0.082], [有意差なし],
    [$180 degree$], [-1.578], [13], [0.139], [-0.147], [有意差なし],
    [$240 degree$], [-1.289], [13], [0.220], [-0.164], [有意差なし],
    [$300 degree$], [-2.556], [13], [*0.024*], [-0.250], [*有意差あり*],
    table.hline(stroke: 0.5pt),
  )
)<TTestResults>

$60 degree$から$240 degree$の4条件では、上昇系列(A)と下降系列(D)の錯視量に有意差は認められなかった（$p > 0.05$）。しかし、$300 degree$条件では有意差が認められた（$t(13) = -2.556$, $p = 0.024 < 0.05$）。この結果から、矢羽が外向き（$300 degree$）の場合、測定系列によって錯視量に差が生じることが示された。平均差が負の値であることから、下降系列(D)の方が上昇系列(A)よりも錯視量が大きい（より長く知覚される）傾向があると考えられる。

== 検証課題②：矢羽角度と錯視量の関係

矢羽角度と錯視量(I)の関係を検証するため、各系列(A, D)ごとに一要因分散分析（ANOVA）を実施した。有意水準を$alpha = 0.05$として、帰無仮説「矢羽角度による錯視量に差がない」を検定した。

=== 上昇系列(A)の分散分析

上昇系列(A)について一要因分散分析を実施した。Rコマンダーでの実施例と結果を@ANOVACodeA に示す。

#figure(
  caption: "上昇系列(A)の一要因分散分析とTukey法の実施結果（Rコマンダー）",
  sourcecode(```r
> AnovaModel.5 <- aov(i ~ angle, data=reo3)
> summary(AnovaModel.5)
            Df Sum Sq Mean Sq F value      Pr(>F)    
angle        4  31.20    7.80   10.99 0.000000719 ***
Residuals   65  46.12    0.71                        
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

> with(reo3, numSummary(i, groups=angle, statistics=c("mean", "sd")))
           mean        sd data:n
120A -0.8277143 0.5646267     14
180A -0.3033929 0.3760570     14
240A  0.2828571 0.8251124     14
300A  0.7185714 1.3133262     14
60A  -1.0687500 0.8256395     14

> local({
+   .Pairs <- glht(AnovaModel.5, linfct = mcp(angle = "Tukey"))
+   print(summary(.Pairs)) # pairwise tests
+   print(cld(.Pairs, level=0.05)) # compact letter display
+ })

	 Simultaneous Tests for General Linear Hypotheses

Multiple Comparisons of Means: Tukey Contrasts

Fit: aov(formula = i ~ angle, data = reo3)

Linear Hypotheses:
                 Estimate Std. Error t value Pr(>|t|)    
180A - 120A == 0   0.5243     0.3184   1.647 0.473586    
240A - 120A == 0   1.1106     0.3184   3.488 0.007642 ** 
300A - 120A == 0   1.5463     0.3184   4.857 < 0.0001 ***
60A - 120A == 0   -0.2410     0.3184  -0.757 0.941803    
240A - 180A == 0   0.5863     0.3184   1.841 0.359238    
300A - 180A == 0   1.0220     0.3184   3.210 0.016994 *  
60A - 180A == 0   -0.7654     0.3184  -2.404 0.127253    
300A - 240A == 0   0.4357     0.3184   1.369 0.649658    
60A - 240A == 0   -1.3516     0.3184  -4.245 0.000689 ***
60A - 300A == 0   -1.7873     0.3184  -5.614 < 0.0001 ***
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
(Adjusted p values reported -- single-step method)

120A 180A 240A 300A  60A 
 "a" "ab" "bc"  "c"  "a" 
```)
)<ANOVACodeA>

分散分析の結果を@ANOVAResultA に示す。

#figure(
  caption: "上昇系列(A)の分散分析結果",
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [要因], [自由度\ Df], [平方和\ Sum Sq], [平均平方\ Mean Sq], [F値], [p値]
    ),
    table.hline(stroke: 0.5pt),
    [angle], [4], [31.20], [7.80], [10.99], [*0.00000072*],
    [Residuals], [65], [46.12], [0.71], [-], [-],
    table.hline(stroke: 0.5pt),
  )
)<ANOVAResultA>

分散分析の結果、$F(4, 65) = 10.99$, $p < 0.001$となり、矢羽角度による錯視量に有意差が認められた。各角度条件の記述統計量を@DescStatsA に示す。

#figure(
  caption: "上昇系列(A)各角度条件の記述統計量",
  table(
    columns: (auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [角度条件], [平均 $["cm"]$], [標準偏差 $["cm"]$], [標本数 n]
    ),
    table.hline(stroke: 0.5pt),
    [$60 degree$A], [-1.069], [0.826], [14],
    [$120 degree$A], [-0.828], [0.565], [14],
    [$180 degree$A], [-0.303], [0.376], [14],
    [$240 degree$A], [0.283], [0.825], [14],
    [$300 degree$A], [0.719], [1.313], [14],
    table.hline(stroke: 0.5pt),
  )
)<DescStatsA>

有意差が認められたため、Tukey法による多重比較を実施した。主要な結果を@TukeyResultA に示す。

#figure(
  caption: "上昇系列(A)のTukey法による多重比較結果（抜粋）",
  table(
    columns: (auto, auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [比較], [推定値\ $["cm"]$], [t値], [p値], [有意性]
    ),
    table.hline(stroke: 0.5pt),
    [$240 degree$A - $120 degree$A], [1.111], [3.488], [*0.0076*], [`**`],
    [$300 degree$A - $120 degree$A], [1.546], [4.857], [*< 0.001*], [`***`],
    [$300 degree$A - $180 degree$A], [1.022], [3.210], [*0.017*], [`*`],
    [$60 degree$A - $240 degree$A], [-1.352], [-4.245], [*0.00069*], [`***`],
    [$60 degree$A - $300 degree$A], [-1.787], [-5.614], [*< 0.001*], [`***`],
    table.hline(stroke: 0.5pt),
  )
)<TukeyResultA>

Compact Letter Display による群分けの結果は、120A="a", 180A="ab", 240A="bc", 300A="c", 60A="a" となった。これは、$60 degree$と$120 degree$が同じグループ、$300 degree$が独立したグループであることを示している。

=== 下降系列(D)の分散分析

下降系列(D)についても同様に一要因分散分析を実施した。Rコマンダーでの実施例と結果を@ANOVACodeD に示す。

#figure(
  caption: "下降系列(D)の一要因分散分析とTukey法の実施結果（Rコマンダー）",
  sourcecode(```r
> AnovaModel.7 <- aov(i ~ angle, data=reo4)
> summary(AnovaModel.7)
            Df Sum Sq Mean Sq F value     Pr(>F)    
angle        4  37.13   9.283   9.384 0.00000475 ***
Residuals   65  64.30   0.989                       
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

> with(reo4, numSummary(i, groups=angle, statistics=c("mean", "sd")))
           mean        sd data:n
120D -0.7460714 0.5453075     14
180D -0.1567500 0.4078195     14
240D  0.4470000 1.1456121     14
300D  0.9688571 1.5887000     14
60D  -0.9889286 0.8038751     14

> local({
+   .Pairs <- glht(AnovaModel.7, linfct = mcp(angle = "Tukey"))
+   print(summary(.Pairs)) # pairwise tests
+   print(cld(.Pairs, level=0.05)) # compact letter display
+ })

	 Simultaneous Tests for General Linear Hypotheses

Multiple Comparisons of Means: Tukey Contrasts

Fit: aov(formula = i ~ angle, data = reo4)

Linear Hypotheses:
                 Estimate Std. Error t value Pr(>|t|)    
180D - 120D == 0   0.5893     0.3759   1.568  0.52321    
240D - 120D == 0   1.1931     0.3759   3.174  0.01894 *  
300D - 120D == 0   1.7149     0.3759   4.562  < 0.001 ***
60D - 120D == 0   -0.2429     0.3759  -0.646  0.96679    
240D - 180D == 0   0.6038     0.3759   1.606  0.49903    
300D - 180D == 0   1.1256     0.3759   2.994  0.03071 *  
60D - 180D == 0   -0.8322     0.3759  -2.214  0.18770    
300D - 240D == 0   0.5219     0.3759   1.388  0.63735    
60D - 240D == 0   -1.4359     0.3759  -3.820  0.00267 ** 
60D - 300D == 0   -1.9578     0.3759  -5.208  < 0.001 ***
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
(Adjusted p values reported -- single-step method)

120D 180D 240D 300D  60D 
 "a" "ab" "bc"  "c"  "a"
```)
)<ANOVACodeD>

分散分析の結果を@ANOVAResultD に示す。

#figure(
  caption: "下降系列(D)の分散分析結果",
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [要因], [自由度\ Df], [平方和\ Sum Sq], [平均平方\ Mean Sq], [F値], [p値]
    ),
    table.hline(stroke: 0.5pt),
    [angle], [4], [37.13], [9.283], [9.384], [*0.0000048*],
    [Residuals], [65], [64.30], [0.989], [-], [-],
    table.hline(stroke: 0.5pt),
  )
)<ANOVAResultD>

下降系列(D)でも$F(4, 65) = 9.384$, $p < 0.001$となり、矢羽角度による錯視量に有意差が認められた。各角度条件の記述統計量を@DescStatsD に示す。

#figure(
  caption: "下降系列(D)各角度条件の記述統計量",
  table(
    columns: (auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [角度条件], [平均 $["cm"]$], [標準偏差 $["cm"]$], [標本数 n]
    ),
    table.hline(stroke: 0.5pt),
    [$60 degree$D], [-0.989], [0.804], [14],
    [$120 degree$D], [-0.746], [0.545], [14],
    [$180 degree$D], [-0.157], [0.408], [14],
    [$240 degree$D], [0.447], [1.146], [14],
    [$300 degree$D], [0.969], [1.589], [14],
    table.hline(stroke: 0.5pt),
  )
)<DescStatsD>

Tukey法による多重比較の主要な結果を@TukeyResultD に示す。

#figure(
  caption: "下降系列(D)のTukey法による多重比較結果（抜粋）",
  table(
    columns: (auto, auto, auto, auto, auto),
    align: center,
    table.hline(stroke: 0.5pt),
    table.header(
      [比較], [推定値\ $["cm"]$], [t値], [p値], [有意性]
    ),
    table.hline(stroke: 0.5pt),
    [$240 degree$D - $120 degree$D], [1.193], [3.174], [*0.019*], [`*`],
    [$300 degree$D - $120 degree$D], [1.715], [4.562], [*< 0.001*], [`***`],
    [$300 degree$D - $180 degree$D], [1.126], [2.994], [*0.031*], [`*`],
    [$60 degree$D - $240 degree$D], [-1.436], [-3.820], [*0.0027*], [`**`],
    [$60 degree$D - $300 degree$D], [-1.958], [-5.208], [*< 0.001*], [`***`],
    table.hline(stroke: 0.5pt),
  )
)<TukeyResultD>

下降系列(D)でもCompact Letter Displayは120D="a", 180D="ab", 240D="bc", 300D="c", 60D="a" となり、上昇系列(A)と同様のパターンが確認された。

== 錯視現象の解釈

=== 被験者7と被験者14の角度と錯視量の負の相関

被験者7と被験者14では例外的に、角度が大きくなるにつれて錯視量(I)が減少する傾向が見られた。これは、彼らが錯視量(I)の計算式の定義を間違えて計算して、符号が反転していたためだと考えられる。

- 誤り (授業中の修正前のスライド記載): $I = 10 - "PSE" ["cm"]$
- 正しい (授業中の修正後のスライド記載): $I = "PSE" - 10 ["cm"]$

=== 矢羽角度と錯視量の関係

分散分析とTukey法による多重比較の結果から、矢羽角度は錯視量に有意な影響を与えることが明らかになった。@DescStatsA と@DescStatsD に示されるように、矢羽角度が$60 degree$（内向き）から$300 degree$（外向き）に変化するにつれて、錯視量が単調に増加する傾向が見られた。

特に、$60 degree$と$120 degree$の内向き矢羽では負の錯視量（標準刺激より短く知覚される）を示し、$240 degree$と$300 degree$の外向き矢羽では正の錯視量（標準刺激より長く知覚される）を示した。$180 degree$（矢羽なし）の条件は中間的な値を示し、矢羽の方向が錯視量に与える影響を明確に示している。

Tukey法の結果から、特に$60 degree$と$300 degree$の間には極めて大きな差（$p < 0.001$）があり、この2条件が最も対照的な錯視効果を持つことが確認された。

=== 測定系列による差異

検証課題①の結果から、$300 degree$条件でのみ上昇系列(A)と下降系列(D)の間に有意差が認められた。これは、測定系列による系統誤差（順序効果や期待効果）が、特定の角度条件で顕著になることを示している。

外向き矢羽（$300 degree$）では、下降系列で測定した場合の方が錯視量が大きくなる傾向があった。これは、初期値が大きい状態から調整を始める下降系列では、被験者が過大評価する傾向があるためと考えられる。

他の角度条件では系列間の差が有意でなかったことから、内向き矢羽や中間的な角度では、測定系列の影響が相対的に小さいと推測される。

= 結論

主な結果として、以下の知見が得られた：

1. *矢羽角度の影響*：分散分析の結果、矢羽角度は錯視量に有意な影響を与えることが確認された（上昇系列：$F(4, 65) = 10.99$, $p < 0.001$；下降系列：$F(4, 65) = 9.384$, $p < 0.001$）。内向き矢羽（$60 degree$, $120 degree$）では線分が短く知覚され、外向き矢羽（$240 degree$, $300 degree$）では長く知覚される傾向が明確に示された。

2. *測定系列の影響*：対応のあるt検定の結果、$300 degree$条件でのみ上昇系列と下降系列の間に有意差が認められた（$t(13) = -2.556$, $p = 0.024$）。これは、特定の条件下では測定方法が結果に影響を与えることを示している。
