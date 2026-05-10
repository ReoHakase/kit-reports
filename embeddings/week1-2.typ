#import "../template.typ": *

#show: project.with(
  subject: "2025年度 プロジェクト実習III",
  title: "組み込み 第一回レポート (第1週, 第2週)",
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


= 実験機材

本実験で使用した機材を以下に示す。

- マイコンボード: Tiva C Series TM4C123G LaunchPad (Board No. 75)
- パソコン: 個人所有の MacBook Pro (M4 Pro, macOS 26.0) (@EnvInfo)

#figure(
  caption: "開発環境のシステム情報",
  image("figs/fastfetch-envinfo.png", width: 80%),
)<EnvInfo>

= 理論

本実験で利用した技術およびデバイスについて説明する。

== PWM (Pulse Width Modulation)
PWMは、デジタルのON/OFF信号のデューティ比（周期に対するON時間の割合）を変化させることで、擬似的にアナログ的な電圧制御を行う技術である。LEDの輝度調整やモータの速度制御、ブザーの音階生成などに利用される。

== I2C (Inter-Integrated Circuit)
I2Cは、2本の信号線（SDA: データ、SCL: クロック）を用いて通信を行う同期式シリアル通信プロトコルである。マスタとスレーブの関係で通信を行い、各デバイスはユニークなアドレスを持つことでバスとしての接続が可能である。配線が少なく済むため、センサやLCDなどの周辺機器との接続に広く用いられる。

== マイコンボード
本実験で使用したTiva C Series LaunchPadは、ARM Cortex-M4Fプロセッサを搭載したマイコンボードである。GPIO、UART、I2C、PWM、ADCなどの豊富な周辺機能を備え、組み込みシステムの学習やプロトタイピングに適している。ファームウェア開発にはTexas Instrumentsが提供するTivaWare Peripheral Driver Libraryを使用した @TivaWare 。

== LED
LED（Light Emitting Diode）は、電圧をかけると発光する半導体素子である。本実験では、マイコンのGPIOから出力される信号によって点灯・消灯を制御するほか、PWMを用いて輝度や色（フルカラーLEDの場合）を制御した。

== ブザー
ブザーは、電気信号を音に変換するデバイスである。本実験では、PWM信号の周波数を変化させることで音の高さを制御し、デューティ比やON/OFF制御によって音の鳴動を制御した。

== LCD (Liquid Crystal Display)
LCDは、液晶を利用して文字や図形を表示するデバイスである。本実験で使用したLCDはI2C通信に対応しており、コマンドやデータを送信することで、文字の表示やカーソル位置の制御などが可能である。制御ICとしてSitronix社のST7032を搭載している @ST7032 。

= 実験内容

== 【課題1】仮想シリアルポートの確認
サンプルプログラム`blinky`内の`UARTprintf()`を有効化し、パソコン側のTerminal Pluginでデバッグメッセージを受信できることを確認した。開発環境のセットアップに加え、デバッグ手法の基礎を習得することを目的とする。

== 【課題2】GPIO割り込みによるLED色変更
プッシュスイッチ（SW1）を押すたびに、内蔵LEDの色を「青→赤→緑→白→青...」の順で変化させるプログラムを作成した。初期化処理は`initInterruptPins()`に、割り込みハンドラは`SW1PinIntHandler()`に記述し、GPIO割り込みを用いたハードウェア制御の基礎を学ぶ。

== 【課題3】割り込みによる音階制御
ブザー用プログラムを改造し、SW1を押すたびに「ド・レ・ミ・ファ・ソ」の順で音を出し、もう一度押すと止まるトグル動作を実装した。処理はすべて割り込みハンドラ内で行い、割り込みによる状態遷移と周辺機器（ブザー）の制御を組み合わせる。

== 【課題4】LCD制御関数の実装
`I^2C`プロトコルを用いた外部デバイス（LCDモジュール）の制御を学ぶため、`lcd_SB1602.c`において、カーソル位置を指定する`setAddressLCD()`と、テキスト表示を行う`writeTextLCD()`を実装した。

== 【課題5】割り込み駆動のカウンタ表示
SW1を押した回数をカウントし、LCDの1行目にリアルタイムで表示するプログラムを作成した。この実装には必ずGPIO割り込みを使用し、イベント駆動によるディスプレイ更新を行う。

== 【発展課題1】点滅状態の維持と色変更
`blinky`本来の「点滅動作」を維持したまま、SW1の押下によって点滅する色だけを切り替えられるように実装した。

== 【発展課題2】PWMによる調光制御
PWM機能を利用してLEDの輝度を調整し、明滅をデジタル的なON/OFFではなく、滑らかに（フェードイン・フェードアウト）変化させる機能を実装した。

== 【発展課題3】長押しによるリセット機能
SysTick割り込みを利用してSW1の状態を監視し、1秒以上継続して押された場合にLCDのカウント表示を0にリセットする機能を実装した。高度なタイマー割り込みの活用を目的とする。

== 【発展課題4】ストップウォッチの製作
最初のSW1押下から次の押下までの経過時間を測定し、LCDの2行目にリアルタイムで表示するプログラムを作成した。これも割り込み駆動での実装を行った。

= 実験結果

== 【課題1】仮想シリアルポートへの出力
仮想シリアルポートへの出力を @TerminalOutput に示す。
Moodleで配布されていたサンプルプログラム内の`UARTprintf("Hello, world!\n");`のコメントアウトを外すと、ターミナルに`Hello, world!`と出力された。(1行目)
その後、マルチバイト文字の出力テストのために`UARTprintf("Hello, world!\nこんにちは世界!\n");`と変更し、出力を確認した。(2行目, 3行目)

#figure(
  caption: "【課題1】仮想シリアルポートへの出力",
  image("figs/1-terminal.png", width: 80%),
)<TerminalOutput>

== 【課題2】blinkyにおける`initInterruptPins`関数および`SW1PinIntHandler`
スイッチ割り込みの初期設定を行う`initInterruptPins`関数、および割り込みハンドラ`SW1PinIntHandler`のソースコードを @GithubBlinky に示す。TivaWareライブラリ @TivaWare を用いて、ポートの割り込み設定およびハンドラの登録を行っている。`main`関数内の`IntMasterEnable()`で最終的に割り込みが有効化される。
本実装により、SW1を押すと割り込みハンドラが呼び出され、コンソールにスイッチが押された回数（Count）が表示されることを確認した。また、後述の【発展課題1】の実装を含んでいるため、同時にLEDの色が変化する挙動も確認された。

#figure(
  caption: "【課題2】blinkyにおけるinitInterruptPins関数およびSW1PinIntHandler",
  sourcefile(file: "codes/blinky/blinky_main_課題2_発展課題1.c", showrange: (58, 161), highlighted: (59, 99, 161), read("codes/blinky/blinky_main_課題2_発展課題1.c"))
)<GithubBlinky>

== 【課題3】`toneBuzzer`, `restBuzzer`および`SW1PinIntHandler`
ブザーを鳴らす`toneBuzzer`関数、止める`restBuzzer`関数を @BuzzerFunc に、それらを利用した割り込みハンドラ`SW1PinIntHandler`を @BuzzerHandler に示す。
SW1を押すたびにブザーの鳴動（ON）と停止（OFF）が交互に切り替わる動作を確認した。鳴動時には、スイッチを押した時のTフリップフロップの立ち上がりの回数（`count % 5`）に応じて、C（ド）→D（レ）→E（ミ）→F（ファ）→G（ソ）と音階が順に変化することを確認できた。

#figure(
  caption: "【課題3】toneBuzzerおよびrestBuzzer関数",
  sourcefile(file: "codes/buzzer/buzzer.c", showrange: (29, 38), highlighted: (30, 36), read("codes/buzzer/buzzer.c"))
)<BuzzerFunc>

#figure(
  caption: "【課題3】SW1PinIntHandler",
  sourcefile(file: "codes/buzzer/buzzer_main.c", showrange: (95, 136), highlighted: (96,), read("codes/buzzer/buzzer_main.c"))
)<BuzzerHandler>

また、ブザーの初期化を行う`initBuzzer`関数に関しても、PWMの初期設定として重要であるため @InitBuzzer に示す。PWMモジュールの設定や周期の設定は、TivaWare Driver Guide @TivaWare のAPI仕様に従っている。

#figure(
  caption: "【課題3】initBuzzer関数",
  sourcefile(file: "codes/buzzer/buzzer.c", showrange: (12, 27), highlighted: (13, 22), read("codes/buzzer/buzzer.c"))
)<InitBuzzer>

== 【課題4】`setAddressLCD`および`writeTextLCD`
LCDのアドレスを設定する`setAddressLCD`関数、文字列を表示する`writeTextLCD`関数を @LCDFunc に示す。
`setAddressLCD`関数でDDRAMアドレスを指定し（例：`0x80 | 0x40`で2行目へ移動）、`writeTextLCD`関数でデータを送信することで、LCDの任意の位置に文字列を表示できることを確認した。

#figure(
  image("figs/st7032-fig11-ddram-position.png"),
  caption: "ST7032のDDRAMアドレスと16*2のLCDの位置"
)<ST7032Position>

この時 @ST7032 より、DDRAMは `0x00 ~ 0x7F` まで書き込め、アドレスと位置は @ST7032Position のようになる。

#figure(
  caption: "【課題4】setAddressLCDおよび`writeTextLCD`関数",
  sourcefile(file: "codes/lcd/lcd_SB1602.c", showrange: (37, 84), highlighted: (40, 60), read("codes/lcd/lcd_SB1602.c"))
)
<LCDFunc>

LCDの初期化を行う`initLCD`関数を @InitLCD に示す。ST7032のデータシート @ST7032 に記載されたコマンド詳細に基づき、`Function Set`や`Contrast Set`などのコマンドをI2C経由で送信してLCDの初期設定を行っている。

#figure(
  caption: "【課題4】initLCD関数",
  sourcefile(file: "codes/lcd/lcd_SB1602.c", showrange: (13, 25), highlighted: (19, 21, 23), read("codes/lcd/lcd_SB1602.c"))
)<InitLCD>

また、`SysTick`タイマ割り込みを利用して一定時間ごとに表示内容（顔文字とメッセージ）を切り替えることで、アニメーション表示を実現した。その実装を @LCDTask4SysTick に示す。

#figure(
  caption: "【課題4】SysTickIntHandler（アニメーション制御）",
  sourcefile(file: "codes/lcd/lcd_main_課題4.c", showrange: (113, 138), highlighted: (124, 134, 143), read("codes/lcd/lcd_main_課題4.c"), lang: "c")
)<LCDTask4SysTick>

動作確認として、以下の2種類の顔文字とメッセージが交互に表示されることを確認した。

#figure(
  caption: "【課題4】LCD表示（ｼｮｷｰﾝ / ｼｮﾎﾞ-ﾝ）",
  grid(
    columns: (1fr, 1fr),
    gutter: 1em,
    lcd_screen(
      "    (｀・ω・´)   ",
      "       ｼｬｷｰﾝ!     "
    ),
    lcd_screen(
      "    (´・ω・｀)   ",
      "       ｼｮﾎﾞ-ﾝ     "
    )
  )
)<LCDTask4Fig>

== 【課題5】`SW1PinIntHandler`  
LCDにカウント値を表示する割り込みハンドラ`SW1PinIntHandler`を @LCDHandler に示す。
SW1を押すたびに割り込みが発生して`count`変数がインクリメントされ、その値が`itoa`関数で文字列に変換された後、LCDの1行目左端（アドレス0x00）に即座に表示されることを確認した。

#figure(
  caption: "【課題5】SW1PinIntHandler",
  sourcefile(file: "codes/lcd/lcd_main_課題5.c", showrange: (149, 163), highlighted: (150,), read("codes/lcd/lcd_main_課題5.c"), lang: "c")
)<LCDHandler>

本課題においても、割り込みを有効化するために`initInterruptPins`関数を使用している。その実装を @LCDTask5Init に示す。

#figure(
  caption: "【課題5】initInterruptPins関数",
  sourcefile(file: "codes/lcd/lcd_main_課題5.c", showrange: (74, 84), highlighted: (77, 83), read("codes/lcd/lcd_main_課題5.c"), lang: "c")
)<LCDTask5Init>

さらに、本課題では【課題4】と同様の`SysTickIntHandler`を用いて、カウンタ表示と並行して顔文字のアニメーションを行っている（@LCDTask5SysTick）。`SysTick`割り込みによる定期的な画面更新（顔文字）と、スイッチ割り込みによるイベント駆動の画面更新（カウンタ）が共存している。

#figure(
  caption: "【課題5】SysTickIntHandler（アニメーション制御）",
  sourcefile(file: "codes/lcd/lcd_main_課題5.c", showrange: (122, 147), highlighted: (131, 137), read("codes/lcd/lcd_main_課題5.c"), lang: "c")
)<LCDTask5SysTick>

SW1を押すたびに、LCD左上（アドレス0x00）のカウンタ値が増加することを確認した。

#figure(
  caption: "【課題5】LCD表示（カウンタ）",
block(
block(
  width: 50%,
      lcd_screen(
      "  5 (｀・ω・´)   ",
      "       ｼｬｷｰﾝ!     "
    ),
)
)
)<LCDTask5Fig>

割り込み駆動とSysTick駆動を組み合わせた実装により、カウンタ表示と並行して顔文字のアニメーションが実現された。

== 【発展課題1】スイッチ押下によるLED色の切り替え

スイッチ割り込みハンドラ（@AdvTask1）において、カウンタの値に応じてLEDの色を変更する処理が実装されている。
コンソール出力とともに、SW1を押すたびにLEDの色が 青（Blue）→ 赤（Red）→ 緑（Green）→ 白（White） の順で循環して切り替わる動作を確認した。`switch`文による分岐が正しく機能していることが確認できた。

#figure(
  caption: "【発展課題1】SW1PinIntHandler",
  sourcefile(file: "codes/blinky/blinky_main_課題2_発展課題1.c", showrange: (99, 135), highlighted: (109,), read("codes/blinky/blinky_main_課題2_発展課題1.c"))
)<AdvTask1>

== 【発展課題2】PWMによるLEDの輝度制御
SysTick割り込みハンドラ（@AdvTask2）において、正弦波を計算しPWMパルス幅を設定している。
SysTick割り込みによって定期的に計算される位相のずれた3つの正弦波（`wave1`〜`wave3`）に基づいて、赤・青・緑のLEDの輝度が滑らかに変化することを確認した。各色が混ざり合いながら明滅する、蛍の光のような視覚効果が得られた。

#figure(
  caption: "【発展課題2】SysTickIntHandler",
  sourcefile(file: "codes/blinky/blinky_main_発展課題2.c", showrange: (78, 95), highlighted: (84, 85, 86, 91, 92, 93), read("codes/blinky/blinky_main_発展課題2.c"))
)<AdvTask2>

== 【発展課題3】長押しによるカウンタリセット
LCDカウンタにおいて、スイッチSW1を1秒以上長押しするとカウンタをリセットする機能を実装した。

=== 実装方法
時間の計測には、64ビットワイドタイマ（WTIMER0）を使用した。`TimestampInit`関数でWTIMER0を初期化し、`TimestampMs`関数でシステムクロックに基づいてミリ秒単位の経過時間を取得するようにした（@AdvTask3Timer）。

#figure(
  caption: "【発展課題3】Timerモジュール",
  sourcefile(file: "codes/lcd/lcd_main_発展課題3.c", showrange: (79, 98), highlighted: (84, 91, 97), read("codes/lcd/lcd_main_発展課題3.c"), lang: "c")
)<AdvTask3Timer>

SysTick割り込みハンドラ内で、`GPIOPinRead`を用いてスイッチの状態を確認する。スイッチが押されている場合、押下開始時刻（`SW1_push_timestamp_ms`）と現在時刻の差分を計算し、1000msを超えていればカウンタをリセットする（@AdvTask3SysTick）。
SW1を押し続けると、押下時間が1秒を超えた時点でLCD上の数値を0にリセットする動作が確認できた。SysTick割り込み内でポーリング的にスイッチ状態を監視し、`TimestampMs`を用いた時間計測が正しく行われていることが実証された。

#figure(
  caption: "【発展課題3】SysTickIntHandler（長押し判定）",
  sourcefile(file: "codes/lcd/lcd_main_発展課題3.c", showrange: (148, 157), highlighted: (150, 151, 152), read("codes/lcd/lcd_main_発展課題3.c"), lang: "c")
)<AdvTask3SysTick>

本課題では、左上にカウンタを表示しつつ、中央部分で【課題4】と同様の顔文字アニメーションを表示することを確認した。

#figure(
  caption: "【発展課題3】LCD表示（カウンタ＋顔文字）",
  grid(
    columns: (1fr, 1fr),
    gutter: 1em,
    lcd_screen(
      " 12 (｀・ω・´)   ",
      "       ｼｬｷｰﾝ!     "
    ),
    lcd_screen(
      "456 (´・ω・｀)   ",
      "       ｼｮﾎﾞ-ﾝ     "
    )
  )
)<AdvTask3Fig>

== 【発展課題4】ストップウォッチ
スイッチSW1を押して計測開始、もう一度押して計測終了とし、経過時間をミリ秒単位でLCDに表示するストップウォッチを作成した。
時間計測には【発展課題3】と同様のTimerモジュールを使用している。

=== 実装方法
スイッチ割り込みハンドラとSysTick割り込みハンドラ、およびそれらで共有されるグローバル変数と時間計測ロジックを @AdvTask4Code に示す。
`is_measuring`フラグを用いて計測状態を管理し、`SW1PinIntHandler`で開始・停止を切り替えている。計測中は`SysTickIntHandler`内で経過時間を計算し、LCD表示を更新している。

#figure(
  caption: "【発展課題4】ストップウォッチの実装（グローバル変数・タイマ・割り込みハンドラ）",
  sourcefile(file: "codes/lcd/lcd_main_発展課題4.c", showrange: (47, 170), highlighted: (47, 49, 50, 91, 147, 149, 160, 161, 163, 164), read("codes/lcd/lcd_main_発展課題4.c"))
)<AdvTask4Code>

上段に顔文字とメッセージ、下段に経過時間（右寄せミリ秒）が表示されることを確認した。

#figure(
  caption: "【発展課題4】LCD表示（ストップウォッチ）",
  grid(
    columns: (1fr, 1fr),
    gutter: 1em,
    lcd_screen(
      "(｀・ω・´) ｼｬｷｰﾝ!  ",
      "         1234 ms"
    ),
    lcd_screen(
      "(´・ω・｀) ｼｮﾎﾞ-ﾝ  ",
      "          1234 ms"
    )
  )
)<AdvTask4Fig>

実際の動作の様子を @StopwatchPhoto に示す。

#figure(
  caption: "【発展課題4】ストップウォッチの動作実演",
  image("figs/stopwatch.jpeg", width: 60%)
)<StopwatchPhoto>

= 考察

本実験を通じて、マイコンにおける基本的な入出力（GPIO）、割り込み処理、PWM制御、I2C通信による周辺機器制御について理解を深めることができた。特に、ポーリング処理と割り込み処理の違いや、各種通信プロトコルの特性について実践的に学ぶことができた。

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察1】の課題* \
  プロジェクトblinkyにおいてはGPIO割り込みとSystick割り込みの2種類の割り込みを利用しています．それぞれの割り込みがプログラムの目的においてどのような役割を果たしているのか考察しなさい．
]

【考察1】
GPIO割り込みは、ユーザによるスイッチ操作（SW1の押下）という非同期なイベントを検知し、即座に処理（カウントアップや表示）を行うために利用されている。これにより、CPUは常にスイッチの状態を監視する必要がなく、効率的な処理が可能となる。
一方、SysTick割り込みは、一定時間ごとの定期的な処理（LEDの点滅パターン生成やPWM制御の更新）を行うために利用されている。これにより、正確なタイミングでの制御が実現されている。
これら2つの割り込みを組み合わせることで、ユーザ入力への応答性と、バックグラウンドでの定期的な処理を両立させている。

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察2】の課題* \
  周辺機器の接続にI2Cを用いることの利点について考察しなさい．
]

【考察2】
I2Cを用いる利点は、少ない信号線（SDAとSCLの2本）で複数のデバイスを接続できる点にある。各デバイスはアドレスによって識別されるため、バス上に並列に接続することができ、配線の複雑さを低減できる。また、標準化されたプロトコルであるため、多様なセンサやディスプレイなどが利用可能であることも利点である。
一方で、通信速度はSPIなどに比べて遅く、プルアップ抵抗が必要であること、アドレスの衝突に注意が必要であることなどが考慮点として挙げられる。

#block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
)[
  *【考察3】の課題* \
  割り込みが発生した時だけセンサを読み込む形での実装はどういう面で利点があるのかについて考察しなさい．
]

【考察3】
割り込みが発生した時だけセンサを読み込む実装（イベント駆動型）の利点は、CPUの負荷軽減と低消費電力化にある。
ポーリング方式では、変化がない場合でも常にセンサの値を読みに行くため、CPUリソースを無駄に消費し、電力も消費する。一方、割り込み方式であれば、値の変化や測定完了といったイベント発生時のみCPUがアクティブになり処理を行うため、待機中はスリープモードに移行するなどして消費電力を大幅に抑えることができる。また、イベント発生に対して即座に応答できるため、リアルタイム性も向上する。

= 問題回答

#quoteblock[
  *【問1】* \
  カラーLEDは3色のLEDで色を表現します．点灯のon,offだけの制御で表現できる色は何色ありますか(但し，いずれの色も点灯していない状態は含めない)．
]

3色のLED（赤、緑、青）それぞれについてON/OFFの2通りがあるため、組み合わせは $2^3 = 8$ 通りである。ここから、いずれも点灯していない状態（OFF, OFF, OFF）の1通りを除くと、表現できる色は *7色* である。

#quoteblock[
  *【問2】* \
  カラーLEDをPWM制御によって，各色を$2^8$ の段階で変化させることにすると，表現できる色は何色になりますか(但し，いずれの色も点灯していない状態は含めない)．
]

各色が$2^8 = 256$段階で変化するため、全組み合わせは $256 times 256 times 256 = 256^3 = 16,777,216$ 通りである。ここから、いずれも点灯していない状態（0, 0, 0）の1通りを除くと、表現できる色は 16,777,215色である。

#quoteblock[
  *【問3】* \
  ブザーで1オクターブ高い音を鳴らすためには，周期を何倍すれば良いか答えなさい．
]

音の高さは周波数によって決まり、1オクターブ高い音は周波数が2倍となる。周期 $T$ は周波数 $f$ の逆数 ($T = 1/f$) であるため、周波数が2倍になると周期は$1/2$倍となる。

#quoteblock[
  *【問4】* \
  割り込みの初期設定において，GPIOPadConfigSet()関数の第四引数にGPIO_PIN_TYPE_STD_WPUという値を渡しています．これは，弱いプルアップ抵抗に接続する，という意味です．なぜ割込みを受けるピンにおいてプルアップしなければならないのかを答えなさい．
]

スイッチが接続されているピンがオープン（何も接続されていない状態）になった場合、電圧が不定（フローティング状態）となり、ノイズ等によって誤ってHighやLowと認識され、予期しない割り込みが発生する可能性がある。
プルアップ抵抗を接続することで、スイッチが押されていない（オープンの）状態では常にHighレベルに固定され、スイッチが押されてグランドに接続された時のみLowレベルになるという確実な電位変化を保証できるためである。

#quoteblock[
  *【問5】* \
  1つのI2Cバスに接続できるI2C機器の理論的な数はアドレスの観点から見ていくつか答えなさい(但し，予約領域は省くものとする．無限に接続できるという答えは無しとする)．
]

I2Cのアドレスは通常7ビットであり、表現できるアドレス空間は $2^7 = 128$ 個である。
このうち、いくつかのアドレス（0x00: General Call, 0x78-0x7B: 10bit address formattingなど）はI2C仕様によって予約されている。予約領域は一般的に16個（0000XXXと1111XXX）とされることが多い。
したがって、理論的に接続可能な機器の数は $128 - 16 = 112$ 個程度となる。

#quoteblock[
  *【問6】* \
  myutil.cで実装されている関数がそれぞれ何をするためのものかを答えなさい．
]

`myutil.c`には以下の関数が実装されている。

- `void delay_ms(uint32_t ms)`
  - 指定されたミリ秒(ms)だけ処理を待機（遅延）させる関数。`SysCtlDelay`を用いてCPUサイクルを消費することで待機を行う。10ms未満と以上で処理を分けているが、基本的には指定時間のループ待機を行う。

- `uint8_t *itoh(uint32_t num, uint8_t length)`
  - 整数(`num`)を16進数の文字列に変換する関数。`length`で指定された桁数分の16進数表記文字列を生成して返す。

- `uint8_t *itoa(int32_t num, uint8_t length)`
  - 整数(`num`)を10進数の文字列に変換する関数。正負の判定を行い、指定された`length`の幅に合わせて右詰め（左側スペース埋め）で数値を文字列化して返す。

#bibliography("references.bib", title: "参考文献")
