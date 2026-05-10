#import "../template.typ": *

#show: project.with(
  subject: "2025年度 プロジェクト実習III",
  title: "組み込み 第二回レポート (第3週, 第4週)",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))
#show heading: set text(font: ("Noto Sans CJK JP"), weight: 500)

#let lcd_char(c) = block(
  stroke: 0.5pt + gray,
  width: 100%,
  height: 1.5em,
  align(center + horizon)[#text(font: "Courier", size: 1.2em)[#c]]
)

#let lcd_screen(l1, l2) = block(
  fill: rgb("#f0f0f0"),
  stroke: 2pt + gray,
  inset: 4pt,
  radius: 2pt,
  grid(
    columns: (1fr,) * 16,
    rows: (auto, auto),
    gutter: 0pt,
    ..l1.clusters().map(lcd_char),
    ..l2.clusters().map(lcd_char)
  )
)

#outline()

#outline(target: figure, title: "図目次")

= 実験機材

本実験で使用した機材を以下に示す。

- マイコンボード: Tiva C Series TM4C123G LaunchPad (Board No. 75)
- パソコン: 個人所有の MacBook Pro (M4 Pro, macOS 26.0) (@EnvInfo)
- センサ: カラーセンサモジュール (TCS34725), ロータリーエンコーダ
- 黒色の台紙
- 赤・青・黄・緑の色付きプラスチック製円盤

ただし、以下の条件で使用した。

- カラーセンサー使用時の距離
  - センサと背景の黒い台紙: 約 20 mm
  - センサと対象物の円盤: 約 5 mm

#figure(
  caption: "開発環境のシステム情報",
  image("figs/fastfetch-envinfo.png", width: 80%),
)<EnvInfo>

= 理論

本実験で新規に利用したデバイスについて説明する。

== カラーセンサ (TCS34725)
本デバイスは、Red, Green, Blue, Clear (RGBC) の各成分をデジタル値で出力するセンサである @taos2012tcs3472。フォトダイオードには赤外線カットフィルタが配置されており、入射光から赤外線成分を除去することで正確な色測定を実現している。各チャンネルのアナログ信号は、内部のADCによって積分時間に応じた分解能でデジタル化され、$"I"^2"C"$ (Inter-Integrated Circuit) 通信で出力される @nxp2021um10204_i2c。
また、Clearチャンネルの値が事前に設定した上下限閾値（AIHT/AILT）を逸脱した際に割り込み信号（INT）を出力する機能を備えており、本実験ではこれを物体の近接検知に利用している。

== ロータリーエンコーダとQEI
ロータリーエンコーダは、回転軸の動きを2相（A相・B相）のパルス信号として出力するインクリメンタル型センサである。両信号は90度の位相差を持っており、その先行関係（A相が先か、B相が先か）を判定することで回転方向を特定する。
本実験で使用するTiva CマイコンのQEI (Quadrature Encoder Interface) モジュールは、これら2相の信号のエッジ（立ち上がり・立ち下がり）をすべてカウントする「4逓倍」処理をハードウェアで実行する @ti2014tm4c123gh6pm_datasheet。これにより、1回転あたり24パルスのエンコーダから96カウントの分解能を得ることができ、かつ高速回転時においてもCPUの介入なしに正確な位置情報を保持することが可能となっている。

= 実験内容

== 【課題6】カラーセンサとロータリーエンコーダ

#quoteblock[
  形式は LCD の 1 行目に Red と Blue の値をR:xxxx B:xxxx(xxxx は 16 進 4 桁の値)，2 行目に Green と Clear の値をG:xxxx C:xxxxと 表示させなさい．ここまでに説明した画面の表示例を以下に示します．
  R:06AE B:1ADF
  G:DEAD C:BEEF
  以上が完成したら，チケットを審査待ちに変更し，実行結果を TA に示しな さい．
]

カラーセンサから取得したRGBC値を LCD (Liquid Crystal Display) に表示するプログラムを作成した。$"I"^2"C"$バスを利用して通信を行う @sitronix2008st7032。
表示形式は指定通り、1行目にRedとBlue、2行目にGreenとClearの値を16進数4桁で表示するように実装した。

== 【課題7】ラーメンタイマー

#quoteblock[
  ラーメンタイマーの製作を行います．指定された秒数をカウントダウ ンし，時間が到来すると LED を点灯するプログラムです．rotary プロジェク トに改良を加えることで実装してください．
  •まずロータリーエンコーダを利用して計測するべき時間を設定する．LCD に数値を表示し，左へ回すと数値が減少し，右へ回すと数値が増加する． 数値の下限は 0，上限は 600 としなさい．
  •プッシュスイッチ SW1 を押すとカウントダウンが始まる．1 秒ごとに LCD に表示された数値を 1 ずつ減らす．
  •タイマーが 0 になるとブザーを鳴動させる．ロータリーエンコーダを動か すとブザーは鳴動を停止する．
]

ロータリーエンコーダで時間を設定し、ボタンでカウントダウンを開始するキッチンタイマーを作成した。
計測ロジックには SysTick (System Tick Timer) @arm2010dui0553a_cortexm4_generic_ug 割り込みを利用し、ユーザー入力（時間設定、停止）にはGPIO割り込みを利用することで、正確な時間計測と応答性の良いUIを両立させた。

== 【課題8】色判定器

#quoteblock[
  色判定器を作成します．利用者が選択した色と同じ色をセンサが読み込んだら，ブザー を鳴らして知らせるデバイスです．
  •ロータリーエンコーダの回転に応じて，LCD の 1 行目の左側にRed YellowBlueGreenが順に表示されるようにします．
  •LCD の 2 行目左側には，現在カラーセンサが検知している色をRed Yellow BlueGreenNoneとして表 示します．
  •LCD の 1 行目右側と 2 行目の右側に各色をカラーセンサが検知した回数 を表示します．
  •1 行目左側で選択した色と同じ色を検出したら，ブザーからラ (O4A)の 音を出す．異なる色であった場合でも，その他の 3 色のいずれかであれば， ブザーからミ (O4E)の音を出します．
]

カラーセンサを用いて対象物の色を識別し、あらかじめ選択した色と一致するかどうかを判定するシステムを作成した。
色判定ロジックとして、RGB各成分の比率（正規化）を用いて、明るさの変化に影響されにくいアルゴリズムを実装した。また、自動キャリブレーション機能を導入し、環境光に適応できるようにした（発展課題の内容を含むが、本課題の安定化のために利用した）。

= 実験結果

== 【課題6】カラーセンサデータの表示
カラーセンサ割り込みハンドラ `CSPinIntHandler` および、LCD表示関数 `updateDisplay` のソースコードを @Task6UpdateDisplay および @Task6Handler に示す。
`itoh`関数を用いて取得した16ビットのRGBC値を16進数文字列に変換し、LCDの指定された位置に表示していることを確認した。

#figure(
  caption: [【課題6】`updateDisplay` LCD表示更新関数],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題6.c.txt", showrange: (85, 129), read("codes/colorsensor/color_sensor_main_課題6.c.txt"), lang: "c")
)<Task6UpdateDisplay>

#figure(
  caption: [【課題6】`CSPinIntHandler` カラーセンサ割り込みハンドラ],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題6.c.txt", showrange: (153, 173), read("codes/colorsensor/color_sensor_main_課題6.c.txt"), lang: "c")
)<Task6Handler>

#figure(
  caption: "【課題6】動作イメージ",
  lcd_screen(
    "R:0123 B:4567   ",
    "G:89AB C:CDEF   "
  )
)

== 【課題7】ラーメンタイマーの実装
ロータリーエンコーダによる時間設定と、タイマーの動作制御を行う割り込みハンドラ群（`SysTickIntHandler`, `SW1PinIntHandler`, `REPinIntHandler`）を @Task7SysTick, @Task7SW1, @Task7RE に示す。
`timer_state` という状態変数を導入し、設定中・カウントダウン中・アラーム中という3つの状態を管理することで、複雑な仕様を整理して実装した。ロータリーエンコーダの回転速度に応じて設定値の増減量を変化させる工夫も取り入れた。

#figure(
  caption: [【課題7】グローバル変数と型定義],
  sourcefile(file: "codes/rotary/rotary_main.c", showrange: (47, 60), read("codes/rotary/rotary_main.c"), lang: "c")
)<Task7Globals>

#figure(
  caption: [【課題7】`updateTimerDisplay` LCD表示更新関数],
  sourcefile(file: "codes/rotary/rotary_main.c", showrange: (106, 130), read("codes/rotary/rotary_main.c"), lang: "c")
)<Task7DisplayCode>

#figure(
  caption: [【課題7】`SysTickIntHandler` SysTick割り込みハンドラ（カウントダウン制御）],
  sourcefile(file: "codes/rotary/rotary_main.c", showrange: (159, 205), read("codes/rotary/rotary_main.c"), lang: "c")
)<Task7SysTick>

#figure(
  caption: [【課題7】`SW1PinIntHandler` SW1割り込みハンドラ（状態遷移）],
  sourcefile(file: "codes/rotary/rotary_main.c", showrange: (207, 234), read("codes/rotary/rotary_main.c"), lang: "c")
)<Task7SW1>

#figure(
  caption: [【課題7】`REPinIntHandler` RE割り込みハンドラ（時間設定・アラーム停止）],
  sourcefile(file: "codes/rotary/rotary_main.c", showrange: (236, 285), read("codes/rotary/rotary_main.c"), lang: "c")
)<Task7RE>

#figure(
  caption: "【課題7】LCD表示遷移（設定中 → カウントダウン中 → アラーム鳴動中）",
  grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 0.5em,
    lcd_screen(
      "Set duration    ",
      "     180 seconds"
    ),
    lcd_screen(
      "Counting...     ",
      "     125 seconds"
    ),
    lcd_screen(
      "Rotate to mute! ",
      "       0 seconds"
    )
  )
)

動作確認として、ロータリーエンコーダを回して時間を設定し、SW1でカウントダウンが開始されること、0になるとブザーが鳴り、ロータリーエンコーダ操作で止まることを確認した。

== 【課題8】色判定器の実装
色検知ロジック `detectColor` および、メインの割り込み処理 `CSPinIntHandler` 等を @Task8DetectColor, @Task8SysTick, @Task8SW1, @Task8CSHandler に示す。
`detectColor`関数では、RGB値をClear値で割って正規化し、各色の成分比を比較することで色を特定している。例えば、R/Clear比率が他の成分より高ければRedと判定するといったロジックである。

また、起動時の自動校正処理（メイン関数内）を @Task8Calibration に示す。

#figure(
  caption: [【課題8】`main` 自動校正処理（main関数の一部）],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (463, 517), highlighted: (486, 505, 516), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8Calibration>

#figure(
  caption: [【課題8】グローバル変数と型定義],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (49, 75), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8Globals>

#figure(
  caption: [【課題8】`detectColor` 色判定ロジック],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (97, 153), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8DetectColor>

#figure(
  caption: [【課題8】`SysTickIntHandler` SysTick割り込みハンドラ（ブザー停止制御）],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (294, 303), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8SysTick>

#figure(
  caption: [【課題8】`SW1PinIntHandler` SW1割り込みハンドラ（測定開始 / カウンタリセット）],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (305, 333), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8SW1>

#figure(
  caption: [【課題8】`CSPinIntHandler` カラーセンサ割り込みハンドラ],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (340, 384), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8CSHandler>

また、ロータリーエンコーダによる色選択機能（`REPinIntHandler`）についても @Task8RECode に示す。

#figure(
  caption: [【課題8】`REPinIntHandler` RE割り込みハンドラ],
  sourcefile(file: "codes/colorsensor/color_sensor_main_課題8.c.txt", showrange: (391, 418), read("codes/colorsensor/color_sensor_main_課題8.c.txt"), lang: "c")
)<Task8RECode>

#figure(
  caption: "【課題8】LCD表示（左: 待機時/不一致, 右: 一致時）",
  grid(
    columns: (1fr, 1fr),
    gutter: 1em,
    lcd_screen(
      "Red      R0  Y0 ",
      "Blue     G0  B15"
    ),
    lcd_screen(
      "Yellow   R1  Y99",
      "Yellow   G15 B15"
    )
  )
)

結果として、指定された色紙をセンサにかざすと正しく色が認識され、選択色と一致した場合はラ、不一致だが色を認識した場合はミの音が鳴ることを確認した。

= 考察

実験結果について考察を行う。

== 考察1

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察1】の課題* \
  ロータリーエンコーダの値の読み込みで SysTick 割り込みではなく GPIO 割り込みを利用すべき理由について考察しなさい．
]

【考察1】
【考察1】
ロータリーエンコーダの信号は、回転操作に応じて不定期かつ高速に変化する可能性がある。SysTick割り込みを用いたポーリング（一定間隔での状態確認）方式では、サンプリング周期よりも速く回転させた場合にパルスの変化を取りこぼし、回転量や回転方向を誤検出する恐れがある。
これに対し、GPIO割り込み（信号の変化が生じた瞬間に処理を呼び出す方式）を利用すれば、パルスの変化（エッジ）が発生した瞬間に即座に割り込み処理を実行できるため、高速な回転であっても取りこぼすことなく正確に位置情報を追跡できるからである。

== 考察2

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察2】の課題* \
  カラーセンサの調整において赤，黄，青，緑を判定するために収集したカラーデータ，および，カラーデータから得られた各色を判定させる基準を記述し，安定して判定できるように工夫した点について述べなさい．
]

【考察2】
実験では、黒色の台紙をセンサから約 20 mm 離して設置し、その間に赤・青・黄・緑の4色のプラスチック製円盤を約5 mm離してかざしてRGB値およびClear値を取得した。デバッグターミナルへの出力 (@ColorSensorDebug)を介して収集し、計算した結果を @ColorDataTable に示す。(デバッグ出力から得た多数のサンプルのうち、各色の代表例を示す。)

#figure(
  caption: "カラーセンサー取得データ (デバッグ出力)",
  sourcecode[
    ```
SW1が押されました。Clear値の測定を開始します
測定 1回目: Clear値 = 0x04dd
...
測定 10回目: Clear値 = 0x04ba
Clear値の平均: 0x04bf (1215)
設定する閾値: 0x071e (1822)
検知色: R=0x0af4, G=0x038a, B=0x03e8, C=0x1169
検知色: R=0x11ec, G=0x0553, B=0x05ff, C=0x1b72
検知色: R=0x029d, G=0x0529, B=0x05aa, C=0x0d55
検知色: R=0x022e, G=0x0398, B=0x03d9, C=0x098c
検知色: R=0x1010, G=0x0f9e, B=0x07be, C=0x2720
検知色: R=0x05a6, G=0x058f, B=0x031d, C=0x0e42
...
    ```
  ]
)<ColorSensorDebug>

#figure(
  caption: "カラーセンサ取得データと正規化値の例",
  table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: center,
    [*識別対象の色*], [*R*], [*G*], [*B*], [*C*], [*$r'$*], [*$g'$*], [*$b'$*],
    [赤 (Red)], [0x11F7], [0x056B], [0x059A], [0x1B42], [*1.00*], [0.30], [0.31],
    [黄 (Yellow)], [0x05A6], [0x058F], [0x031D], [0x0E42], [*1.00*], [*0.98*], [0.55],
    [緑 (Green)], [0x0B9D], [0x215A], [0x13E6], [0x3F43], [0.55], [*1.00*], [0.60],
    [青 (Blue)], [0x18BE], [0x5419], [0x61F2], [0xCCF5], [0.25], [0.87], [*1.00*],
  )
)<ColorDataTable>

表において、$R, G, B, C$ はセンサからの生データ（16進数）である。また、$r', g', b'$ は以下の手順で正規化した値である。
1. 各成分をClear値で割り、明るさによる変動を除去する ($r = R/C, g = G/C, b = B/C$)。
2. その中で最大の値を基準として、再度正規化する ($m = max(r, g, b)$ とし、$r' = r/m, g' = g/m, b' = b/m$)。これにより、最も強い成分が必ず $1.0$ となる。

このデータに基づき、以下の基準で色を判定することとした。

1. *黄色の判定*: 赤と緑の成分が共に強く、かつ青が弱い場合を黄色とする。表のデータからも $r' approx 1.0, g' approx 1.0, b' < 0.6$ となっていることが分かるため、閾値を余裕を持たせて以下のように設定した。
   $ r' > 0.8 and g' > 0.8 and b' < 0.7 $

2. *赤色の判定*: 黄色以外で、赤成分が最大の場合 ($r'$ が1.0) を赤色とする。
   $ r' > g' and r' > b' $

3. *緑と青の判定*: 緑または青成分が最大の場合、単純な大小比較では水色などの判別が難しいため、比率を用いて判定する。
   - $g' / b' > 1.15$ ならば 緑色
   - $b' / g' > 1.15$ ならば 青色
   - それ以外（差が小さい場合）は青色（または水色）として扱う。

このように、絶対値ではなく相対的な比率（$r', g', b'$）を基準に用いることで、センサと対象物の距離や照明の明るさが変化しても、色の成分比という特徴量を安定して抽出できるように工夫した。

また、このアルゴリズムで、240個のサンプルデータの正規化後の各成分の分布を可視化したものを @ColorScatterPlot に示す。この散布図から、単純な正規化と識別境界ではあるものの、しっかりとクラスタリングできることが確認できる。

#figure(
  caption: "各色判定における成分比率の散布図",
  image("figs/color_log.subplots_rgb_rg_bg_rb.v2.png", width: 100%),
)<ColorScatterPlot>

== 考察3

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察3】の課題* \
  実際に物体の色を判定した結果，うまく判定できなかった場合には何が問題だったかを考察しなさい．うまく判定できた場合には，周囲の明るさを変えるなどを試してどのような環境だと誤判定が生じるのか，また，誤判定が可能な限り発生しないようにするための工夫について考察しなさい．
]

【考察3】
主な誤判定の原因は、環境光（蛍光灯など）の映り込みや、センサと対象物との距離の変化による影の影響であった。特に、対象物をセンサから離しすぎると環境光の影響が支配的になり、すべて白や薄い青（蛍光灯色）と判定されやすくなる。
誤判定を防ぐ工夫としては、センサの周囲を覆って外光を遮断する、あるいは【課題8】の実装で行ったように、起動時に基準となる明るさ（Clear値）を測定して閾値を動的に設定するキャリブレーションを行うことが有効であると考えられる。また、判定ロジックにおいて、ある程度の色成分の差がない場合（グレーゾーン）はNoneとして判定を保留することも安定性の向上に寄与する。

== 考察4

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察4】の課題* \
  課題8においては AILT 以下を利用すると良い場合がある．それはどのような場合か考察せよ．課題8において AILT 以下を利用した者は，何のために利用したか述べよ
]

【考察4】
AILT（低光量閾値）以下の割り込みは、センサに入ってくる光が極端に少なくなった場合、つまり対象物がセンサから取り除かれたり、黒い物体で覆われたりした場合の検知に利用できる。
【課題8】においては、色付きのプラスチック製の円盤を交換する際に一度センサの前から物体がなくなる状態（Open状態）を検知し、判定結果をリセットするために利用できると考えられる。これにより、前の色の判定結果が残ったまま次の色を判定してしまう誤動作を防ぎ、常に物体がかざされた瞬間に判定を行うような、より直感的な動作を実現できる。

#bibliography("references.bib", title: "参考文献")
