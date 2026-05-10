#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習III",
  title: "論理設計 第1週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))

= 実験目的

本実習では、ハードウェア記述言語（HDL）を用いた論理回路の設計手法を学ぶ。具体的には、Verilog HDLを用いて組み合わせ回路（マルチプレクサ）と順序回路（フリップフロップ、有限状態機械）を記述し、論理合成ツールによる論理合成とシミュレーションによる動作確認を行う。また、実際にFPGAボード上で動作検証を行うことで、HDLによる設計フローを理解する。

= はじめに

個人のMacBookへのParallels Desktop + Quartus Primeの環境構築に時間がかかってしまい、本実習の進行に影響が出てしまった。実機を使用する箇所が実験時間内に完了しなかったため、このレポートではシミュレーションのみを行った。後日、時間があれば実機でも動作確認を行い再提出をする。

また、USB Blaster IIのドライバーがWindows 11 ARMで動作しない問題について、以下のページを参考に解決できそう(動作報告例がある)なため、第二週の時間を使って確認してみる。\
https://community.altera.com/discussions/fpga-device/solution-usb-blaster-driver-for-windows-11-arm/252265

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
3. 機能シミュレーションで動作を確認する（実習1、2）
4. FPGAボードに転送して動作確認する（実習3、4）

= 実習1: 2ビット4-to-1マルチプレクサ

== 目的

マルチプレクサの動作原理と、それをVerilog HDLで記述する方法（`case`文や条件演算子）を習得する。また、機能シミュレーションの環境設定と実行方法を習得し、設計した回路の動作を検証する。

== 設計

実習1では、各入力が2ビット幅の4入力（I0〜I3）を選択する4-to-1マルチプレクサを設計した。選択信号Sは2ビットで、その値に応じてI0〜I3のいずれかを出力Yに接続する。

Verilog HDLの記述を以下に示す。

#figure(
  caption: "4-to-1マルチプレクサのVerilog HDL記述",
  sourcecode(```verilog
module week1mux4(S, I0, I1, I2, I3, O);
	input [1:0] I0, I1, I2, I3;
	input [1:0] S;
	output [1:0] O;
	assign O = (S == 2'b00) ? I0 :
	           (S == 2'b01) ? I1 :
				  (S == 2'b10) ? I2 :
				  (S == 2'b11) ? I3 : 2'b00;
endmodule
```)
)<Mux4Code>

この記述では、条件演算子（三項演算子）を用いて、選択信号Sの値に応じて適切な入力を出力に接続している。`assign`文を用いることで、組み合わせ回路として記述している。

== シミュレーション結果

機能シミュレーションにより動作を確認した。シミュレーションでは、選択信号Sを変化させるだけでなく、Sを固定した上で、そのSに対応する入力信号を変化させ、出力Yが正しく追従するかを確認した。

#figure(
  caption: "4-to-1マルチプレクサの機能シミュレーション結果",
  image("figs/week1/mux4-sim.png", width: 100%),
)<Mux4Sim>

シミュレーション結果から、以下の動作を確認した。

- S=00のとき、OはI0の値を出力する
- S=01のとき、OはI1の値を出力する
- S=10のとき、OはI2の値を出力する
- S=11のとき、OはI3の値を出力する

また、Sを固定した状態で対応する入力を変化させた場合、出力も正しく追従することを確認した。例えば、S=00に固定してI0を`00`→`01`→`10`→`11`と変化させると、出力Oも同様に変化する。

== 考察

4-to-1マルチプレクサは、条件演算子を用いて簡潔に記述できる。また、`assign`文を用いることで、組み合わせ回路として適切に合成される。シミュレーション結果から、設計した回路が正しく動作することを確認できた。

= 実習2: マスタスレーブ型D-FF

== 目的

Dフリップフロップが、ラッチを組み合わせて構成されていることを理解する。ラッチやフリップフロップの動作（クロック、イネーブル、エッジトリガ）をVerilog HDLで正確に記述する。機能シミュレーションにより、マスタスレーブの動作原理（クロックの立ち上がりでのみ出力が確定するエッジトリガ）を視覚的に確認する。

== 設計

実習2では、ラッチを2つ接続することでマスタスレーブ型D-FFを構成した。まず、ラッチモジュールを定義し、その後、マスタラッチとスレーブラッチの2つのインスタンスを作成して接続した。

Verilog HDLの記述を以下に示す。

#figure(
  caption: "マスタスレーブ型D-FFのVerilog HDL記述",
  sourcecode(```verilog
module d_latch(EN, D, Q);
	input EN, D;
	output Q;
	reg Q;
	always @(EN or D)
		if(EN)
			Q <= D;
endmodule

module week1dff(Clk, D, Q);
	input Clk, D;
	output Q;
	wire Qmaster;
	d_latch master(~Clk, D, Qmaster);
	d_latch slave(Clk, Qmaster, Q);
endmodule
```)
)<DffCode>

ラッチモジュール`d_latch`は、イネーブル信号ENが1の間は入力を通過させ、0で値を保持する。マスタスレーブ型D-FFでは、マスタラッチにはクロックの反転信号（`~Clk`）を、スレーブラッチにはクロック信号（`Clk`）を与えることで、クロックの立ち上がりエッジでのみ出力が確定するエッジトリガ動作を実現している。

== シミュレーション結果

機能シミュレーションにより動作を確認した。

#figure(
  caption: "マスタスレーブ型D-FFの機能シミュレーション結果",
  image("figs/week1/dff-sim.png", width: 100%),
)<DffSim>

シミュレーション結果から、以下の動作を確認した。

- クロックの立ち上がりエッジで、入力Dの値が出力Qに取り込まれる
- クロックがHighの期間中に入力Dが変化しても、出力Qは変化しない
- クロックの立ち上がりエッジでのみ、出力が更新される

この動作は、マスタスレーブ型の構成により、クロックの立ち上がりエッジでのみ入力が取り込まれるエッジトリガ動作を実現していることを示している。

== 考察

マスタスレーブ型D-FFは、ラッチを2段接続することで、エッジトリガ動作を実現している。マスタラッチにはクロックの反転信号を、スレーブラッチにはクロック信号を与えることで、クロックの立ち上がりエッジでのみ出力が確定する。シミュレーション結果から、設計した回路が正しく動作することを確認できた。

= 実習3: ビットパターン検出FSM

== 目的

有限状態機械（FSM）の設計手法（状態定義、状態遷移図、出力決定）を習得する。FSMをVerilog HDLの3つの手続きブロック（次状態決定、状態遷移、出力決定）に分けて記述する方法を習得する。設計したFSMをFPGAに転送し、ハードウェア上での動作を検証する。

== 設計

実習3では、1ビットずつ入力されたビット列の末尾が特定のビットパターン（1010）であるときにLEDを点灯させる回路を設計した。

FSMの状態遷移図を以下に示す。

#figure(
  caption: "ビットパターン検出FSMの状態遷移図",
  image("figs/week1/fsm-diagram.png", width: 80%),
)<FsmDiagram>

状態は以下の5つを定義した。

- S0: 初期状態（パターン未検出）
- S1: 1を検出
- S2: 10を検出
- S3: 101を検出
- S4: 1010を検出（出力LED点灯）

Verilog HDLの記述を以下に示す。

#figure(
  caption: "ビットパターン検出FSMのVerilog HDL記述",
  sourcecode(```verilog
module week1fsm(CLK, I, RSTN, O, S);
	input CLK, I, RSTN;
	output O;
	output [2:0] S;
	parameter S0 = 3'b000,
	          S1 = 3'b001,
				 S2 = 3'b010,
				 S3 = 3'b011,
				 S4 = 3'b100;
	reg [2:0] current_state, next_state;
	assign O = (current_state == S4) ? 1'b1 : 1'b0;
	assign S = current_state;
	always @(posedge CLK)
		if(!RSTN)
			current_state <= S0;
		else
			current_state <= next_state;
	always @(current_state or I)
		case(current_state)
			S0: next_state = (I) ? S1 : S0;
			S1: next_state = (I) ? S1 : S2;
			S2: next_state = (I) ? S3 : S0;
			S3: next_state = (I) ? S1 : S4;
			S4: next_state = (I) ? S3 : S0;
			default: next_state = S0;
		endcase
endmodule
```)
)<FsmCode>

この記述では、`always @(posedge CLK)`文で状態遷移を、`always @(current_state or I)`文で次状態決定を、`assign`文で出力決定を行っている。同期リセット信号（`RSTN`）を0にすることで、初期状態S0へ遷移する。

== State Machine Viewerによる確認

開発環境のState Machine Viewerで状態遷移図を確認した。

#figure(
  caption: "State Machine Viewerで表示された状態遷移図",
  image("figs/week1/fsm-smv.png", width: 100%),
)<FsmSmv>

State Machine Viewerで表示された状態遷移図は、設計した状態遷移図と一致しており、各状態での次状態決定ロジックが正しく実装されていることを確認した。

== シミュレーション

設計したFSMの動作をModelSim Intel FPGA Starter Editionを用いてシミュレーションした。シミュレーション波形は、クロック信号（`CLK`）、入力信号（`I`）、リセット信号（`RSTN`）、出力信号（`O`）、および3ビットの状態信号（`S`）の時間的な変化を示している。

`RSTN`がアサート（LOW）されている間、FSMは初期状態S0（`S=000`）にリセットされ、出力`O`は0となる。`RSTN`がデアサート（HIGH）された後、FSMは`CLK`の立ち上がりエッジと入力`I`の値に基づいて状態遷移を行う。

シミュレーション結果から、以下の状態遷移を確認した。

- 約80ns（`CLK`立ち上がり、`I=1`）: `S`が`000`（S0）から`001`（S1）へ遷移
- 約160ns（`CLK`立ち上がり、`I=1`）: `S`が`001`（S1）から`001`（S1）へ遷移（`I=1`のため状態保持）
- 約240ns（`CLK`立ち上がり、`I=0`）: `S`が`001`（S1）から`010`（S2）へ遷移
- 約320ns（`CLK`立ち上がり、`I=0`）: `S`が`010`（S2）から`011`（S3）へ遷移
- 約400ns（`CLK`立ち上がり、`I=1`）: `S`が`011`（S3）から`001`（S1）へ遷移
- 約480ns（`CLK`立ち上がり、`I=0`）: `S`が`001`（S1）から`010`（S2）へ遷移
- 約560ns（`CLK`立ち上がり、`I=0`、`RSTN=1`）: `S`が`010`（S2）から`000`（S0）へ遷移 → S0にリセット

出力`O`は、状態がS4（`S=100`）のときにHIGHとなる。シミュレーション波形では、約320nsの時点で`S`が`011`から`100`へ遷移し、`O`がHIGHになっていることが確認できる。これは、FSMがビットパターン「1010」を検出したことを示している。その後、`I=1`が入力されると`S`が`100`から`011`へ遷移し、`O`はLOWに戻る。

シミュレーション波形を @FsmSim に示す。

#figure(
  caption: "ビットパターン検出FSMのシミュレーション波形",
  image("figs/week1/fsm-sim.png", width: 100%),
)<FsmSim>

この波形は、FSMが意図したビットパターン検出ロジックに従って動作していることを示している。

== 動作検証

FPGAボード上での動作確認は時間が足りずできなかった。

= 実習4: 任意設定可能な8ビットカウンタ

== 目的

同期カウンタの設計手法を習得する。制御信号（ロードフラグ）を用いて、カウンタの動作（カウントアップ/値の設定）を切り替える設計手法を習得する。

== 設計

実習4では、カウンタ値を任意に設定可能な8ビットカウンタを設計した。カウンタの機能は以下の通りである。

- *カウントアップ*: クロック入力ごとにカウント値を1ずつ加算する
- *設定値のロード（上書き）*: 設定値を読み込むことを指示するフラグ（`Load`）が有効な場合、現在のカウンタ値に8ビットの設定値を上書きする。その後は、その設定値からカウントアップを継続する

Verilog HDLの記述を以下に示す。

#figure(
  caption: "任意設定可能な8ビットカウンタのVerilog HDL記述",
  sourcecode(```verilog
module week1counter(Clk, Load, Set_Value, Count_Out);
	input Clk;
	input Load;
	input [7:0] Set_Value;
	output reg [7:0] Count_Out;
	
	always @(posedge Clk)
		if(Load)
			Count_Out <= Set_Value;
		else
			Count_Out <= Count_Out + 1'b1;
endmodule
```)
)<CounterCode>

この記述では、`always @(posedge Clk)`文を用いて、クロック同期で動作する同期カウンタとして記述している。`Load`フラグの状態に応じて、カウントアップまたは設定値のロードのどちらかを行うように制御ロジックを記述している。

== シミュレーション

#figure(
  caption: "8ビットカウンタのシミュレーション波形",
  image("figs/week1/counter-sim.png", width: 100%),
)<CounterSim>

シミュレーション波形を @CounterSim に示す。

- `Load`信号が0のとき、クロックごとにカウント値が1ずつ増加する
- `Load`信号が1のとき、次のクロックエッジで`Set_Value`の値がカウンタにロードされる
- ロード後は、ロードされた値からカウントアップが継続する
- `11111111`の次は、オーバーフローして`00000000`に戻る。

よって、意図した通り動作していることが確認できた。

== 入出力信号の割り当て

入出力信号とFPGAボード上のデバイスの対応を以下の表に示す。

#figure(
  caption: "8ビットカウンタの入出力信号とデバイスの対応",
  table(
    columns: (1fr, 1fr, 1fr),
    [信号名], [ビット幅], [割り当てデバイス],
    [`Set_Value`], [8ビット], [スライドスイッチ `SW[7:0]`],
    [`Load`], [1ビット], [プッシュスイッチ `KEY[0]`],
    [`Clk`], [1ビット], [プッシュスイッチ `KEY[1]` または `CLOCK_50`],
    [`Count_Out`], [8ビット], [赤色LED `LEDR[7:0]`],
  )
)<CounterPin>

== 動作確認

本実習では、実機での動作確認が時間内に完了しなかったため、設計した回路のVerilog HDL記述のみを提示する。動作確認としては、以下の点を確認する必要がある。

- `Load`信号が0のとき、クロックごとにカウント値が1ずつ増加する
- `Load`信号が1のとき、次のクロックエッジで`Set_Value`の値がカウンタにロードされる
- ロード後は、ロードされた値からカウントアップが継続する

== 考察

同期カウンタは、`always @(posedge Clk)`文を用いて、クロック同期で動作するように記述できる。制御信号（`Load`）を用いることで、カウントアップと値の設定を切り替えることができる。本実習では、実機での動作確認ができなかったが、設計した回路は標準的な同期カウンタの記述方法に従っており、正しく動作すると考えられる。今後、実機での動作確認を行い、設計の妥当性を検証する必要がある。

= 演習1: 7セグメントデコーダ

== 問題

4個のスライドスイッチで入力した4ビットの値を、7セグメントディスプレイ1個に16進数1桁で表示する7セグメントデコーダモジュールをVerilog HDLで記述せよ。また、記述したVerilog HDLモジュールの出力信号をFPGAボードのどのピンに接続すれば良いか検討し、出力信号とピン名の対応を表でまとめよ。

== 解答

7セグメントデコーダのVerilog HDL記述を以下に示す。

#figure(
  caption: "7セグメントデコーダのVerilog HDL記述",
  sourcecode(```verilog
module seg7_decoder(sw, seg);
	input [3:0] sw;
	output reg [6:0] seg;
	always @(sw)
		case(sw)
			4'b0000: seg = 7'b1000000; // 0
			4'b0001: seg = 7'b1111001; // 1
			4'b0010: seg = 7'b0100100; // 2
			4'b0011: seg = 7'b0110000; // 3
			4'b0100: seg = 7'b0011001; // 4
			4'b0101: seg = 7'b0010010; // 5
			4'b0110: seg = 7'b0000010; // 6
			4'b0111: seg = 7'b1111000; // 7
			4'b1000: seg = 7'b0000000; // 8
			4'b1001: seg = 7'b0010000; // 9
			4'b1010: seg = 7'b0001000; // A
			4'b1011: seg = 7'b0000011; // B
			4'b1100: seg = 7'b1000110; // C
			4'b1101: seg = 7'b0100001; // D
			4'b1110: seg = 7'b0000110; // E
			4'b1111: seg = 7'b0001110; // F
			default: seg = 7'b1111111; // 消灯
		endcase
endmodule
```)
)<Seg7Code>

出力信号とFPGAボードのピン名の対応を以下の表に示す。DE1-SoCボード上の7セグメントディスプレイは共通アノード型で、各セグメントは論理LOW（0）で点灯する。

#figure(
  caption: "7セグメントディスプレイのindexと位置の対応 (実験資料より引用)",
  image("figs/week1/7seg.png", width: 70%),
)

#figure(
  caption: "7セグメントデコーダの出力信号とピン名の対応（HEX0用）",
  table(
    columns: (1fr, 1fr, 1fr),
    [出力信号], [セグメント位置], [FPGAピン名],
    [`seg[0]`], [上部横棒], [`HEX0[0]` (PIN_AE26)],
    [`seg[1]`], [右上縦棒], [`HEX0[1]` (PIN_AE27)],
    [`seg[2]`], [右下縦棒], [`HEX0[2]` (PIN_AE28)],
    [`seg[3]`], [下部横棒], [`HEX0[3]` (PIN_AG27)],
    [`seg[4]`], [左下縦棒], [`HEX0[4]` (PIN_AF28)],
    [`seg[5]`], [左上縦棒], [`HEX0[5]` (PIN_AG28)],
    [`seg[6]`], [中央横棒], [`HEX0[6]` (PIN_AH28)],
  )
)<Seg7Pin>

7セグメントディスプレイはアクティブロー（Lで点灯、Hで消灯）であるため、各セグメントの点灯パターンは0を点灯、1を消灯として定義している。HEX0の各セグメントは`HEX0[0]`から`HEX0[6]`まで、それぞれPIN_AE26、PIN_AE27、PIN_AE28、PIN_AG27、PIN_AF28、PIN_AG28、PIN_AH28に割り当てられる。

= 演習2: T-FFおよびJK-FF

== 問題

T-FFおよびJK-FFをVerilog HDLで記述せよ。

== 解答

T-FFとJK-FFのVerilog HDL記述を以下に示す。

=== T-FF

#figure(
  caption: "T-FFのVerilog HDL記述",
  sourcecode(```verilog
module t_ff(Clk, T, Q);
	input Clk, T;
	output Q;
	reg Q;
	always @(posedge Clk)
		if(T)
			Q <= ~Q;
		else
			Q <= Q;
endmodule
```)
)<TffCode>

T-FFは、入力Tが1のとき状態を反転し、0のとき状態を保持する。

=== JK-FF

#figure(
  caption: "JK-FFのVerilog HDL記述",
  sourcecode(```verilog
module jk_ff(Clk, J, K, Q);
	input Clk, J, K;
	output Q;
	reg Q;
	always @(posedge Clk)
		case({J, K})
			2'b00: Q <= Q;    // 保持
			2'b01: Q <= 1'b0;  // リセット
			2'b10: Q <= 1'b1;  // セット
			2'b11: Q <= ~Q;    // 反転
		endcase
endmodule
```)
)<JkffCode>

JK-FFは、JとKの組み合わせに応じて以下の動作を行う。

- J=0, K=0: 状態保持
- J=0, K=1: リセット（Q=0）
- J=1, K=0: セット（Q=1）
- J=1, K=1: 状態反転

= 考察

本実習を通じて、HDLを用いた論理回路の設計手法を学んだ。組み合わせ回路（マルチプレクサ）では、`assign`文や条件演算子を用いて簡潔に記述できることを確認した。順序回路（フリップフロップ、FSM、カウンタ）では、`always`文を用いてクロック同期動作を記述し、状態遷移を実現できることを学んだ。

特に、マスタスレーブ型D-FFの実装では、ラッチを2段接続することでエッジトリガ動作を実現する原理を理解できた。FSMの実装では、次状態決定、状態遷移、出力決定の3つのブロックに分けて記述することで、設計が明確になることを確認した。カウンタの実装では、制御信号（`Load`）を用いてカウントアップと値の設定を切り替える設計手法を学んだ。

機能シミュレーションにより、設計した回路の動作を事前に確認できることもHDL設計の大きな利点である。また、State Machine Viewerを用いることで、設計したFSMの状態遷移図を視覚的に確認でき、設計の妥当性を検証できることを学んだ。

しかし、FPGAボード上での動作確認までは前述した時間的制約から完了できなかった。今後、時間があれば実機でも動作確認を行い再提出をする。