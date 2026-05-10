#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習III",
  title: "論理設計 第2週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
  version: "2",
)

#set par(first-line-indent: (amount: 1em, all: true))

#outline(depth: 1)

= 実験目的

本実習では、演算回路の設計手法を学ぶ。具体的には、Verilog HDLを用いて符号付き加減算器を設計し、リプルキャリ方式による加減算回路の動作を理解する。また、論理合成ツールのTiming Analyzerを用いて最大動作周波数を求め、タイミング解析の方法を習得する。さらに、アレイ乗算器の設計を通じて、乗算回路の動作原理を理解する。

= 実験方法と実験器具・実験環境

== 実験器具

- FPGAボード: Terasic社製 DE1-SoC（Cyclone V）
- 開発環境: Quartus Prime Lite Edition 20.1.1
- シミュレータ: ModelSim Intel FPGA Starter Edition

== 実験環境

以下の2つの環境を使用した。

- 貸出のノートPC: Windows 11環境
- 個人のM4 Pro MacBook Pro + Windows 11 ARM on Parallels Desktop

== 実験方法

各実習では以下の手順で進める。

1. Verilog HDLで回路を記述する
2. 論理合成ツールで論理合成を行う
3. 機能シミュレーションで動作を確認する
4. Timing Analyzerで最大動作周波数を評価する（実習2、4）
5. RTL Viewerで回路構造を確認する（実習3）


= 演習1: 1ビット全加算器

#quoteblock[
【演習１】 1ビットの全加算器を論理ゲートを用いて構成せよ。表7の出力変数を入力変数の論理式として示し，回路図も示せ。結果だけでなく，導出過程も説明すること。
]

#figure(
  caption: [1ビット全加算器の真理値表],
  table(
    columns: 5,
    table.header([A], [B], [$C_("in")$], [$S$], [$C_("out")$]),
    [0], [0], [0], [0], [0],
    [0], [0], [1], [1], [0],
    [0], [1], [0], [1], [0],
    [0], [1], [1], [0], [1],
    [1], [0], [0], [1], [0],
    [1], [0], [1], [0], [1],
    [1], [1], [0], [0], [1],
    [1], [1], [1], [1], [1],
  )
)<FaTruthTable>

@FaTruthTable の通りに、和ビット$S$が1になるのは$ (A, B, C_("in")) = (0,0,1), (0,1,0), (1,0,0), (1,1,1) $のときである。よって積和形は

$
S = overline(A) overline(B) C_("in")
 + overline(A) B overline(C_("in"))
 + A overline(B) overline(C_("in"))
 + A B C_("in")
$

カルノー図等で整理すると，排他的論理和に簡約できる。

$
S = A xor B xor C_("in")
$

桁上がり$C_("out")$が1になるのは$ (A, B, C_("in")) = (0,1,1), (1,0,1), (1,1,0), (1,1,1) $のときであり，積和形は

$
C_("out") =
 overline(A) B C_("in")
 + A overline(B) C_("in")
 + A B overline(C_("in"))
 + A B C_("in")
$

共通因子をくくると

$
 C_("out") = C_("in") (A xor B) + A B
$

さらに，多数決関数の形として

$
 C_("out") = A B + A C_("in") + B C_("in")
$

とも書ける。

1つ目の半加算器で $(A, B)$から$S_1 = A xor B$，$C_1 = A B$を得る。2つ目の半加算器で$(S_1, C_("in"))$から$S = S_1 xor C_("in") = A xor B xor C_("in")$，$C_2 = S_1 C_("in") = (A xor B) C_("in")$を得る。最後に$C_("out") = C_1 + C_2 = A B + (A xor B) C_("in")$をORで求める。これにより，真理値表どおりの1ビット全加算器が半加算器2個の論理ゲートで実現できる。回路図を @AdderLogic に示す。

#figure(
  caption: "1ビット全加算器の論理回路",
  image("figs/week2/fa.png", width: 60%),
)<AdderLogic>

= 実習1: 符号付き加減算器

== 目的

8ビットの符号付き加減算器を設計し、リプルキャリ方式による加減算回路の動作を理解する。また、2の補数表現を用いた符号付き数の演算と、オーバーフローの検出方法を習得する。

== 設計

実習1では、8ビットの符号付き加減算器を設計した。この回路は、前回の出力Sに対して入力Aを加算または減算する機能を持つ。演算モードは1ビット入力`MODE`で制御し、`MODE=0`のとき加算（$S + A$）、`MODE=1`のとき減算（$S - A$）を行う。

回路は以下のモジュールで構成される。

- `register`: パラメータ化されたレジスタモジュール（ビット幅を`parameter`で指定可能）
- `full_adder`: 1ビット全加算器
- `ripple_carry_addsub`: リプルキャリ方式による加減算器
- `week2adder`: トップモジュール（レジスタと加減算器を接続）

Verilog HDLの記述を以下に示す。

#figure(
  caption: "符号付き加減算器のVerilog HDL記述",
  sourcecode(```verilog
// adder

module register(Clk, D, Q, Reset);
  parameter N = 1; // D, Qのビット幅
  input Clk, Reset;
  input [N-1:0] D;
  output reg [N-1:0] Q;
  always @(posedge Clk)
    if(Reset)
      Q <= 0;
    else
      Q <= D;
endmodule

module full_adder(A, B, Cin, S, Cout);
  input A, B, Cin;
  output S, Cout;
  assign S = A ^ B ^ Cin;
  assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule

/**
* Mode=0: S = A + B
* Mode=1: S = A - B
*/
module ripple_carry_addsub(A, B, S, OF, Mode);
  parameter N = 8; // A, B, Sのビット幅
  input [N-1:0] A, B;
  input Mode;
  output [N-1:0] S;
  output OF;
  wire [N:0] C;
  assign C[0] = Mode ? 1'b1 : 1'b0;
  genvar i;
  generate
    for(i = 0; i < N; i = i + 1) begin : gen_adders
      full_adder full_adder_inst(A[i], Mode ? ~B[i] : B[i], C[i], S[i], C[i+1]);
    end
  endgenerate
  assign OF = C[N] ^ C[N-1];
endmodule

/**
* Mode=0: S <= S + A
* Mode=1: S <= S - A
*/
module week2adder(Clk, S, A, OF, Mode, Resetn);
  parameter N = 8; // S, Aのビット幅
  input Clk, Resetn;
  input [N-1:0] A;
  input Mode;
  output [N-1:0] S;
  output OF;

  wire [N-1:0] reg_S_in;
  wire [N-1:0] reg_A_out;
  wire reg_OF_in;
  register #(N) reg_A(Clk, A, reg_A_out, !Resetn);
  ripple_carry_addsub #(N) addsub(S, reg_A_out, reg_S_in, reg_OF_in, Mode);
  register #(N) reg_S(Clk, reg_S_in, S, !Resetn);
  register #(1) reg_OF(Clk, reg_OF_in, OF, !Resetn);
endmodule
```)
)<AdderCode>

`ripple_carry_addsub`モジュールでは、`Mode`信号に応じて減算時には`B`の各ビットを反転し、最下位ビットのキャリイン`C[0]`に1を設定することで、2の補数による減算を実現している。オーバーフロー`OF`は、最上位ビットのキャリ`C[N]`とその1つ下のビットのキャリ`C[N-1]`の排他的論理和で検出している。

`week2adder`モジュールでは、入力Aを保持する`RegA`、前回の結果Sを保持する`RegS`、オーバーフローを保持する`RegOF`の3つのレジスタを配置している。`RegA`と`RegS`は8ビット幅、`RegOF`は1ビット幅であるが、`parameter`を用いて同じ`register`モジュールから生成している。

== シミュレーション結果

機能シミュレーションにより動作を確認した。波形を @AdderSim に示す。

#figure(
  caption: "符号付き加減算器の機能シミュレーション結果",
  image("figs/week2/adder-sim.png", width: 100%),
)<AdderSim>

シミュレーション結果から、以下の動作を確認した。
- Resetn が 0 のとき、RegA、RegS、OF がすべて 0 にリセットされる
- Resetn が 1 になり、MODE=0（加算モード）のとき、S に A の値が加算される
- MODE=1（減算モード）のとき、S から A の値が減算される
- オーバーフローが発生した場合、OF が 1 になる

== RTL Viewerによる確認

論理合成後の回路構造をRTL Viewerで確認した。構成の概要を図 @AdderRtl に示す。

#figure(
  caption: "符号付き加減算器のRTL Viewerによる回路構造",
  image("figs/week2/adder-rtl.png", width: 100%),
)<AdderRtl>

RTL Viewerの結果から、レジスタと加減算器が正しく接続されていることを確認した。`ripple_carry_addsub`モジュール内では、8個の全加算器がリプルキャリ方式で接続されている。

== 考察

符号付き加減算器は、2の補数表現を用いることで、加算と減算を同一の回路で実現できる。リプルキャリ方式では、下位ビットから順にキャリが伝搬していくため、ビット幅が大きくなるほど遅延時間が増加する。オーバーフローの検出は、符号付き数の演算において重要であり、最上位ビットのキャリとその1つ下のビットのキャリの排他的論理和で検出できることを確認した。

= 実習2: 最大動作周波数を求める

== 目的

Timing Analyzerを用いて、実習1で設計した符号付き加減算器の最大動作周波数を求め、タイミング解析の方法を習得する。また、セットアップ時間とホールド時間の余裕（slack）を確認し、クリティカルパスを特定する。

== 動作要求周波数の設定

FPGAボードのクロック周波数は50 MHzである。50 MHz（メガヘルツ）は「1秒間に$50 times 10^6$回の周期がある」という意味であるため、1周期の時間$T$は周波数の逆数で求める。

$
T = frac(1, f) = frac(1, 50 times 10^6) = 2.0 times 10^(-8) ["s"]
$

したがって、$T = 20 ["ns"]$である。

== Timing Analyzerによる解析結果

Timing Analyzerでタイミング解析を行った結果を図 @AdderFmax に示す。

#figure(
  caption: "符号付き加減算器の最大動作周波数",
  image("figs/week2/adder-fmax.png", width: 100%),
)<AdderFmax>

最大動作周波数は約$f_("max") = 261.16 ["MHz"]$であり、動作要求周波数50 MHzを十分に満たしている。

== Slackの確認

セットアップ時間とホールド時間の余裕（slack）を確認した。セットアップ結果は図 @AdderSlackSetup，ホールド結果は図 @AdderSlackHold を参照する。詳細なレポートは図 @AdderSlack に示す。

#figure(
  caption: "符号付き加減算器のセットアップ時間のslack",
  image("figs/week2/adder-slack-setup.png", width: 50%),
)<AdderSlackSetup>

#figure(
  caption: "符号付き加減算器のホールド時間のslack",
  image("figs/week2/adder-slack-hold.png", width: 50%),
)<AdderSlackHold>

#figure(
  caption: "符号付き加減算器のslackの詳細",
  image("figs/week2/adder-slack.png", width: 100%),
)<AdderSlack>

セットアップ時間のslackは$16.171 ["ns"]$、ホールド時間のslackは$0.361 ["ns"]$であり、どちらも正の値であるため、タイミング制約を満たしている。

== クリティカルパス

クリティカルパスは、レジスタ間を伝搬する信号の経路のうち、遅延時間が最も大きい経路である。 @AdderSlack の Timing Analyzerと @AdderCriticalPath の結果から、クリティカルパスは加減算対象の値の最も小さい桁`register:reg_A|Q[0]`から複数桁の全加算器(8個)の桁上りを経由してオーバーフロー`register:reg_OF|Q[0]`に至る経路であることが確認できる。

#figure(
  caption: "符号付き加減算器のクリティカルパス (Technology Map Viewerより確認)",
  image("figs/week2/adder-critical-path.png", width: 100%),
)<AdderCriticalPath>

== 考察

Timing Analyzerを用いることで、設計した回路の最大動作周波数を定量的に評価できる。実習1で設計した符号付き加減算器は、動作要求周波数50 MHzに対して最大動作周波数が約261.16 MHzであり、十分な余裕があることが確認できた。セットアップ時間とホールド時間のslackも正の値であり、タイミング制約を満たしている。

クリティカルパスは、リプルキャリ方式による加減算器の経路である。リプルキャリ方式では、下位ビットから順にキャリが伝搬していくため、ビット幅が大きくなるほど遅延時間が増加する。より高速な動作を実現するには、キャリルックアヘッド加算器（CLA）などの高速化手法を検討する必要がある。


= 演習2: 最大動作周波数を高める工夫

#quoteblock[
論理回路一般において、最大動作周波数を高める工夫として考えられる手法を調べよ。
]

最大動作周波数を高めるためには、クリティカルパスの遅延時間を短縮することが重要である。クリティカルパスは、レジスタ間を伝搬する信号の経路のうち、遅延時間が最も大きい経路である。

1. クリティカルパスの遅延時間を短縮することで、最大動作周波数を向上させることができる。主な手法として、パイプライン化、並列化、論理段数の削減がある。

2. パイプライン化は、組み合わせ回路を複数の段に分割し、各段の間にレジスタを挿入する手法である。これにより、1サイクルで処理する論理段数を減らし、クリティカルパスを短縮できる。例えば、8ビットの加減算器を2段のパイプラインに分割すると、各段は4ビットの加減算器となり、遅延時間が約半分になる。ただし、パイプライン化により、結果が得られるまでのレイテンシは増加する。

3. 並列化は、複数の処理を同時に実行することで、全体の処理時間を短縮する手法である。例えば、複数の加算器を並列に配置し、それぞれが独立に動作するようにすることで、全体のスループットを向上させることができる。

4. 論理段数（ゲート段数）を削減することで、信号の伝搬遅延を短縮できる。論理合成ツールによる最適化や、論理式の簡略化により、論理段数を減らすことができる。

= 実習3: 8ビットアレイ乗算器

実習3では、4ビットアレイ乗算器を拡張して8×8ビットのアレイ乗算器を設計した。アレイ乗算器は、部分積を生成し、それらを全加算器の配列によって加算していく構成である。

乗算器は以下のモジュールで構成される。

- `register`: パラメータ化されたレジスタモジュール
- `full_adder`: 1ビット全加算器
- `ripple_carry_addsub`: リプルキャリ方式による加減算器（加算モードで使用）
- `multiplier`: 8×8ビットアレイ乗算器
- `week2multiplier`: トップモジュール（レジスタと乗算器を接続）

Verilog HDLの記述を以下に示す。

#figure(
  caption: "8×8ビットアレイ乗算器のVerilog HDL記述",
  sourcecode(```verilog
// multiplier

module register(Clk, D, Q, Reset);
  parameter N = 1; // D, Qのビット幅
  input Clk, Reset;
  input [N-1:0] D;
  output reg [N-1:0] Q;
  always @(posedge Clk)
    if(Reset)
      Q <= 0;
    else
      Q <= D;
endmodule

module full_adder(A, B, Cin, S, Cout);
  input A, B, Cin;
  output S, Cout;
  assign S = A ^ B ^ Cin;
  assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule

/**
* Mode=0: S = A + B
* Mode=1: S = A - B
*/
module ripple_carry_addsub(A, B, S, Cout, Mode);
  parameter N = 8; // A, B, Sのビット幅
  input [N-1:0] A, B;
  input Mode;
  output [N-1:0] S;
  output Cout;
  wire [N:0] C;
  assign C[0] = Mode ? 1'b1 : 1'b0;
  genvar i;
  generate
    for(i = 0; i < N; i = i + 1) begin : gen_adders
      full_adder full_adder_inst(A[i], Mode ? ~B[i] : B[i], C[i], S[i], C[i+1]);
    end
  endgenerate
  assign Cout = C[N]; // 符号なし整数
endmodule

module multiplier(A, B, P);
  parameter N = 8; // A, Bのビット幅
  input [N-1:0] A, B;
  output [2*N-1:0] P;
  
  // 部分積: pp[i] = A & {N{B[i]}}
  wire [N-1:0] pp [0:N-1];
  
  // sum[i]: i段目の加算結果（Nビット和 + 1ビットキャリー = N+1ビット）
  wire [N:0] sum [0:N-1];
  
  genvar i;
  
  // 部分積の生成
  generate
    for(i = 0; i < N; i = i + 1) begin : gen_pp
      assign pp[i] = A & {N{B[i]}};
    end
  endgenerate
  
  // 段0: 最初の部分積をそのまま格納（加算なし）
  assign sum[0] = {1'b0, pp[0]};
  assign P[0] = sum[0][0];
  
  // 段1〜N-1: 前段の結果の上位Nビットと現在の部分積を加算
  generate
    for(i = 1; i < N; i = i + 1) begin : gen_adders
      wire [N-1:0] S;
      wire Cout;
      
      // pp[i] + sum[i-1]の上位Nビット（右シフトして1ビット揃える）
      ripple_carry_addsub #(N) adder(
        .A(pp[i]),
        .B(sum[i-1][N:1]),  // 前段の結果を右に1ビットシフト
        .S(S),
        .Cout(Cout),
        .Mode(1'b0)  // 加算モード
      );
      
      // 結果を格納: {Cout, S}
      assign sum[i] = {Cout, S};
      
      // 最下位ビットを出力に確定
      assign P[i] = sum[i][0];
    end
  endgenerate
  
  // 最終段の上位ビットを出力
  assign P[2*N-1:N] = sum[N-1][N:1];
endmodule


module week2multiplier(Clk, A, B, P);
  parameter N = 8; // A, Bのビット幅
  input [N-1:0] A, B;
  output [2*N-1:0] P;
  input Clk;

  wire [N-1:0] reg_A_out;
  wire [N-1:0] reg_B_out;
  wire [2*N-1:0] reg_P_in;
  register #(N) reg_A(Clk, A, reg_A_out, 1'b0);
  register #(N) reg_B(Clk, B, reg_B_out, 1'b0);
  register #(2*N) reg_P(Clk, reg_P_in, P, 1'b0);
  multiplier #(N) multiplier(reg_A_out, reg_B_out, reg_P_in);
endmodule
```)
)<MultiplierCode>

`multiplier`モジュールでは、まず各ビット`B[i]`に対して部分積`pp[i] = A & {N{B[i]}}`を生成する。次に、段0では最初の部分積をそのまま格納し、段1から段N-1では、前段の結果の上位Nビットと現在の部分積を加算する。各段の最下位ビットは出力`P`に確定され、最終段の上位ビットが`P`の上位ビットとなる。

`week2multiplier`モジュールでは、入力AとBを保持する`RegA`と`RegB`、乗算結果を保持する`RegP`の3つのレジスタを配置している。これにより、最大動作周波数を測定できるようになる。

== シミュレーション結果

機能シミュレーションにより動作を確認した。波形を図 @MultiplierSim に示す。図中の数値はビット列を符号なし10進数で表したものである。

#figure(
  caption: "8×8ビットアレイ乗算器の機能シミュレーション結果",
  image("figs/week2/multiplier-sim.png", width: 100%),
)<MultiplierSim>

シミュレーション結果から、以下の動作を確認した。
- クロックの立ち上がりエッジで、入力 A と B がレジスタに取り込まれる
- 次のクロックの立ち上がりエッジで、乗算結果 P がレジスタに取り込まれる
- 例えば、 A=0x12（18）、 B=0x34（52） のとき、 P=0x03A8（936） となり、 18 × 52 = 936が正しく計算されている

== RTL Viewerによる確認

論理合成後の回路構造をRTL Viewerで確認した。全体構成は図 @MultiplierRtlOverview，乗算器部の詳細は図 @MultiplierRtlMultiplier に示す。

#figure(
  caption: "8×8ビットアレイ乗算器のRTL Viewerによる回路構造（全体）",
  image("figs/week2/multiplier-rtl-overview.png", width: 100%),
)<MultiplierRtlOverview>

#figure(
  caption: "8×8ビットアレイ乗算器のRTL Viewerによる回路構造（乗算器部）",
  image("figs/week2/multiplier-rtl-multiplier.png", width: 100%),
)<MultiplierRtlMultiplier>

RTL Viewerの結果から、レジスタと乗算器が正しく接続されていることを確認した。`multiplier`モジュール内では、8個の部分積生成回路と7個の加算器が段階的に接続されており、アレイ乗算器の構造が正しく実装されている。

== 考察

アレイ乗算器は、部分積を生成し、それらを段階的に加算していくことで乗算を実現する。8×8ビットのアレイ乗算器では、8個の部分積を7段の加算器で加算する構成となっている。各段では、前段の結果の上位ビットと現在の部分積を加算し、最下位ビットを出力に確定していく。この構成により、筆算での乗算手順をそのままハードウェア化した形となっている。

= 実習4: 乗算器の最大動作周波数

== 目的

実習3で設計した8×8ビットアレイ乗算器の最大動作周波数を求め、タイミング解析の方法を習得する。また、クリティカルパスを特定し、乗算器の性能を評価する。

== Timing Analyzerによる解析結果

Timing Analyzerでタイミング解析を行った結果を図 @MultiplierFmax に示す。

#figure(
  caption: "8×8ビットアレイ乗算器の最大動作周波数",
  image("figs/week2/multiplier-fmax.png", width: 100%),
)<MultiplierFmax>

最大動作周波数は約$f_("max") = 99.83 ["MHz"]$であり、動作要求周波数50 MHzを満たしている。

== Slackの確認

セットアップ時間とホールド時間の余裕（slack）を確認した。セットアップ結果は図 @MultiplierSlackSetup，ホールド結果は図 @MultiplierSlackHold を参照する。詳細なレポートは図 @MultiplierSlack に示す。

#figure(
  caption: "8×8ビットアレイ乗算器のセットアップ時間のslack",
  image("figs/week2/multiplier-slack-setup.png", width: 50%),
)<MultiplierSlackSetup>

#figure(
  caption: "8×8ビットアレイ乗算器のホールド時間のslack",
  image("figs/week2/multiplier-slack-hold.png", width: 50%),
)<MultiplierSlackHold>

#figure(
  caption: "8×8ビットアレイ乗算器のslackの詳細",
  image("figs/week2/multiplier-slack.png", width: 100%),
)<MultiplierSlack>

セットアップ時間のslackとホールド時間のslackはそれぞれ、$9.983 ["ns"], 0.368 ["ns"]$であり、どちらも正の値であり、タイミング制約を満たしている。

== クリティカルパス

クリティカルパスは、レジスタ間を伝搬する信号の経路のうち、遅延時間が最も大きい経路である。 この乗算器では、@MultiplierSlack のTiming Analyzerと @MultiplierCriticalPath のTechnology Map Viewerより、`register:reg_A|Q[3]`から`register:reg_P|Q[13]`までの経路がクリティカルパスであることが確認できる。これは、入力Aの下から4桁目(`reg_A|Q[3]`)がアレイ乗算器の複数の加算器が縦続接続されている数が多くなる桁であるため、遅延時間が累積しているからだと考えられる。

#figure(
  caption: "8×8ビットアレイ乗算器のクリティカルパス (Technology Map Viewerより確認)",
  image("figs/week2/multiplier-critical-path.png", width: 100%),
)<MultiplierCriticalPath>

== 考察

Timing Analyzerを用いることで、設計した乗算器の最大動作周波数を定量的に評価できる。実習3で設計した8×8ビットアレイ乗算器は、動作要求周波数50 MHzに対して最大動作周波数が約125 MHzであり、十分な余裕があることが確認できた。

クリティカルパスは、アレイ乗算器の複数の加算器が縦続接続されている経路である。アレイ乗算器では、部分積を段階的に加算していくため、加算器の段数が増えるほど遅延時間が増加する。より高速な動作を実現するには、高速な加算器を使用するか、パイプライン化によりクリティカルパスを分割することが有効である。

= 演習3: 乗算器の高速化の検討

#quoteblock[
実習4で調べた$f_("max")$をさらに向上させるためには、どのような構成の乗算器を設計したらよいか検討せよ。
]

実習4で調べた8×8ビットアレイ乗算器の最大動作周波数をさらに向上させるためには、以下の手法を検討できる。

== 高速な加算器の使用

アレイ乗算器では、複数の加算器が縦続接続されているため、各加算器の遅延時間が累積する。リプルキャリ方式の加算器の代わりに、キャリルックアヘッド加算器（CLA）やキャリセレクト加算器などの高速な加算器を使用することで、各段の遅延時間を短縮できる。

特に、CLAを使用すると、$n$ビットの加算器のクリティカルパスが約$n$単位遅延から約$log_2 n$単位遅延に短縮されるため、全体の遅延時間を大幅に削減できる。

== 部分積の生成方法の改良

部分積の生成方法を改良することで、加算器の段数を減らすことができる。例えば、Boothエンコーディングを使用すると、部分積の数を減らすことができ、加算器の段数が減少する。

= 再提出 (2025/12/9)

== 実習1: 符号付き加減算器

=== シミュレーション結果

機能シミュレーションにより動作を確認した。波形を @AdderSimRe に示す。

#figure(
  caption: "符号付き加減算器の機能シミュレーション結果 (再提出)",
  image("figs/week2/adder-sim.png", width: 100%),
)<AdderSimRe>

#figure(
  caption: [8bit符号付き加減算器の時刻と入出力とレジスタの値の遷移],
  table(
    columns: 7,
    table.header([時刻\ $["ns"]$], [レジスタOF\ (出力OF)], [レジスタS\ (出力S)], [レジスタA\ (入力A)], [Mode], [加減算器S], [加減算器\ OF]),
    [$40$], [$0$], [$0=00000000_((2))$], [$0=00000000_((2))$], [0 (加算)], [$0=00000000_((2))$], [$0$],
    [$120$], [$0$], [$0=00000000_((2))$], [$1=00000001_((2))$], [0 (加算)], [$1=00000001_((2))$], [$0$],
    [$200$], [$0$], [$1=00000001_((2))$], [$3=00000011_((2))$], [0 (加算)], [$4=00000100_((2))$], [$0$],
    [$280$], [$0$], [$4=00000100_((2))$], [$5=00000101_((2))$], [0 (加算)], [$9=00001001_((2))$], [$0$],
    [$360$], [$0$], [$9=00001001_((2))$], [$7=00000111_((2))$], [0 (加算)], [$16=00010000_((2))$], [$0$],
    [$440$], [$0$], [$16=00010000_((2))$], [$9=00001001_((2))$], [0 → 1\ (減算)], [$25=00011001_((2))$\ $7 = 00000111_((2))$], [$0$],
    [$520$], [$0$], [$7=00000111_((2))$], [$11=00001011_((2))$], [1 (減算)], [$-4=11111100_((2))$], [$0$],
    [$600$], [$0$], [$-4=11111100_((2))$], [$13=00001101_((2))$], [1 (減算)], [$-17=11101111_((2))$], [$0$],
    [$680$], [$0$], [$-17=11101111_((2))$], [$15=00001111_((2))$], [1 (減算)], [$-32=11100000_((2))$], [$0$],
    [$760$], [$0$], [$-32=11100000_((2))$], [$17=00010001_((2))$], [1 (減算)], [$-49=11001111_((2))$], [$0$],
    [$840$], [$0$], [$-49=11001111_((2))$], [$-127=10000001_((2))$], [0 (加算)], [$80=01010000_((2))$], [$1$],
    [$920$], [$1$], [$80=01010000_((2))$], [$85=01010101_((2))$], [0 (加算)], [$-91=10100101_((2))$], [$1$],
    [$960$], [-], [$0=00000000_((2))$\ `(Resetn`=0)], [-], [-], [-], [-],
  )
)<AdderSimTableRe>

@AdderSimTableRe は、クロックの立ち上がりの時刻での各入出力とレジスタと演算結果の値を示している。

1. *加算 ($40 ["ns"] tilde 440 ["ns"]$)*:
  入力Modeが0の間は、加算を行う。
  あるクロックの立ち上がりで、入力Aの値がレジスタAに取り込まれ、レジスタSの値と演算 $S + A$ される。この時、リプルキャリー加減算器はクロックに寄らずに処理を行うため、この時点で内部の加減算器の出力SとOFの値は更新される。しかし、出力S, OFはレジスタS, OFの値を使っており、次のクロックの立ち上がりでレジスタS, OFに加減算器の出力が取り込まれるまで出力S, OFは更新されない。
  実際、$280["ns"]$の演算結果$4 + 5 = 9$は、次のクロックの立ち上がり$360["ns"]$でレジスタSに取り込まれ、出力Sが$9$に更新されていた。

2. *減算 ($440 ["ns"] tilde 840 ["ns"]$)*:
  入力Modeが1の間は、減算を行う。
  あるクロックの立ち上がりで、入力Aの値がレジスタAに取り込まれ、レジスタSの値と演算 $S - A$ される。加算時と同様に、次のクロックの立ち上がりでレジスタS, OFに加減算器の出力が取り込まれるまで出力S, OFは更新されない。
  実際、$600["ns"]$の演算結果$-17 - 15 = -32$は、次のクロックの立ち上がり$680["ns"]$でレジスタSに取り込まれ、出力Sが$-17$に更新されていた。

3. *オーバーフロー検出 ($840 ["ns"] tilde$)*:
  $840 ["ns"]$で`Mode`が0（加算）に戻り、入力`A`に$-127$ ($10000001_((2))$)、現在の`S`は$-49$ ($11001111_((2))$) である。加算結果は $-49 + (-127) = -176$ となり、8ビット符号付き整数の範囲（$-128 tilde 127$）を下回るため、負のオーバーフローが発生する。これにより、演算結果とともにオーバーフローフラグが生成され、次のクロック（$920 ["ns"]$）で`OF`信号がHigh（1）になり、オーバーフローが正しく検出されている。

4. *リセット*:
  $960["ns"]$で`Resetn`が0になり、レジスタS, OFの値が0にリセットされている。

よって、シミュレーション結果から、加算と減算が正常に行われること、オーバーフローが正しく検出されることが確認できた。

== 実習3: 8ビットアレイ乗算器

=== シミュレーション結果

機能シミュレーションにより動作を確認した。波形を図 @MultiplierSimRe に示す。図中の数値はビット列を符号なし10進数で表したものである。

#figure(
  caption: "8×8ビットアレイ乗算器の機能シミュレーション結果",
  image("figs/week2/multiplier-sim.png", width: 100%),
)<MultiplierSimRe>

シミュレーション結果から、以下の動作を確認した。

1. *入力AとBのレジスタへの取り込み ($10 ["ns"]$)*:
  1度目の立ち上がりで、入力$A = 77_((10))$ と $B = 10_((10))$ がレジスタAとBに取り込まれ、アレイ乗算器への入力が更新される。

2. *アレイ乗算器の積のレジスタへの取り込みと次の入力AとBの取り込み ($30 ["ns"]$)*:
  2度目の立ち上がりで、アレイ乗算器の積 $77 times 10 = 770_((10))$ がレジスタPに取り込まれ、出力が$770_((10))$に更新される。同時に、レジスタAとBには新しい入力 $A = 1_((10))$ と $B = 10_((10))$ が取り込まれる。

3. *アレイ乗算器の積のレジスタへの取り込みと次の入力AとBの取り込み ($50 ["ns"]$)*:
  3度目の立ち上がりで、アレイ乗算器の積 $1 times 10 = 10_((10))$ がレジスタPに取り込まれ、出力が$10_((10))$に更新される。同時に、レジスタAとBには新しい入力 $A = 2_((10))$ と $B = 13_((10))$ が取り込まれる。

4. *アレイ乗算器の積のレジスタへの取り込みと次の入力AとBの取り込み ($70 ["ns"]$)*:
  4度目の立ち上がりで、アレイ乗算器の積 $2 times 13 = 26_((10))$ がレジスタPに取り込まれ、出力が$26_((10))$に更新される。同時に、レジスタAとBには新しい入力 $A = 3_((10))$ と $B = 13_((10))$ が取り込まれる。

上記のように、全体を通して、A,Bに数が入力されてから2回目のクロックの立ち上がりで積が出力される。例えば、$450 ["ns"]$のクロックの立ち上がり時の入力$A = 22_((10)), B = 43_((10))$ の積は、その次のクロックの立ち上がり $470 ["ns"]$ で出力 $P = 946_((10))$ されている。
