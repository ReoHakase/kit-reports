#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "CPU 第1週・第2週レポート",
  // dates: ("2025年5月16日 (金)"),
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

#h(1em)単純な構成の 8 ビット・コンピュータを搭載した教育用 CPU ボードを題材に（ただし、実際にはこのボード自体は使用しない）、CPU の基本的な動作を理解する。また、各マシン命令の機能、アセンブリ言語とマシン語の関係、および、アドレス方式（アドレッシングモード）などについても、演習や実習を通して理解を深
める。

= 第 1～2 週目の演習・実習課題

== 【演習 1】

#h(1em)表 4 の命令セット表に示された各命令を、固定長命令と可変長命令に分類せよ。

@OpLength の通りに分類をまとめた。

#align(center)[
  #figure(
    caption: "命令と命令長の対応",
    table(
  columns: 5,
  align: (center, center, center, left, center),
  [*略記号*], [*命令コード（1語目）*], [*B'（2語目）*], [*命令機能の概略*], [*種類*],

  [NOP], [`0 0 0 0 0 - - -`], [×], [何もしない], [固定長],
  [HLT], [`0 0 0 0 0 1 1 -`], [×], [停止], [固定長],
  [OUT], [`0 0 0 1 0 - - -`], [×], [$text("ACC") -> text("OBUF")$], [固定長],
  [IN],  [`0 0 0 1 1 - - -`], [×], [$text("IBUF") -> text("ACC")$], [固定長],
  [RCF], [`0 0 1 0 0 - - -`], [×], [$0 -> text("CF")$], [固定長],
  [SCF], [`0 0 1 0 1 - - -`], [×], [$1 -> text("CF")$], [固定長],
  [LD],  [`0 1 1 0 A B    `], [○], [$B -> A$], [可変長],
  [ST],  [`0 1 1 1 A B    `], [◎], [$A -> B$], [固定長 (2語目が必須)],
  [ADD], [`1 0 1 1 A B    `], [○], [$A + B -> A$], [可変長],
  [ADC], [`1 0 0 1 A B    `], [○], [$A + B + text("CF") -> A$], [可変長],
  [SUB], [`1 0 1 0 A B    `], [○], [$A - B -> A$], [可変長],
  [SBC], [`1 0 0 0 A B    `], [○], [$A - B - text("CF") -> A$], [可変長],
  [CMP], [`1 1 1 1 A B    `], [○], [$A - B$], [可変長],
  [AND], [`1 1 1 0 A B    `], [○], [$A and B -> A$], [可変長],
  [OR],  [`1 1 0 1 A B    `], [○], [$A or B -> A$], [可変長],
  [EOR], [`1 1 0 0 A B    `], [○], [$A ⊕ B -> A$], [可変長],
  [Ssm^†], [`0 1 0 0 A 0 sm†`], [×], [$A -> "shift"* -> A$], [固定長],
  [Rsm^†], [`0 1 0 0 A 1 sm†`], [×], [$A -> "rotate"* -> A$], [固定長],
  [Bbc^‡], [`0 0 1 1 bc^‡   `], [◎], [条件成立時は $B' -> text("PC")$], [固定長 (2語目が必須)],
  [JAL], [`0 0 0 0 1 0 1 0`], [◎], [$text("PC") + 2 -> text("ACC"), B' -> text("PC")$], [固定長  (2語目が必須)],
  [JR],  [`0 0 0 0 1 0 1 1`], [×], [$text("ACC") -> text("PC")$], [固定長],
)
  )<OpLength>
]

== 【演習 2】

#h(1em)ADC 命令 $A + B + text("CF") -> A$ ではキャリーフラグ（CF）やオーバフローフラグ（V F）をセットしなければならないが、キャリーやオーバフローが生じたことをどのようにして検出するか、その条件をそれぞれ示せ。注） 符号あり整数と符号なし整数のどちらの加算にも ADC 命令が使用できることに注意し、本問の意図を理解した上で解答すること。

=== キャリーフラグ（CF）の検出

#h(1em)キャリーフラグ（CF）は、符号なし整数の加算において、桁上がりが生じた場合にセットされる。

$
S = A + B + "CF"\
"CF" = (A_"MSB" and B_"MSB") or ((A_"MSB" or B_"MSB") and overline(S_"MSB"))
$

=== オーバフローフラグ（VF）の検出

#h(1em)オーバフローフラグ（VF）は、符号あり整数の加算において、範囲外に溢れる場合にセットされる。つまり、正+正=負、負+負=正になった場合にセットされる。

$
S = A + B + "CF"\
"VF" = (A_"MSB" xor S_"MSB") and (B_"MSB" xor S_"MSB")
$

== 【演習 3】

#h(1em)図 4 の「命令実行フェーズ」と図 5 の「ブロック構成」とを比較対照しながら、“LD”、“ST”、“ADD”、“BA” の 4 つの命令のそれぞれ（アドレス方式は「絶対アドレス」とする）について CPU 内部の動作追跡し、ブロック構成図中の ⊗ で示されたスイッチの開閉（on/off）を、各命令実行フェーズにおいてどのように制御すればよいか答えよ。なお、ALU の左/右入力と、命令語の A/B オペランドとの関係に留意せよ。また、あるフェーズにおいてスイッチを「開ける/閉める」とは、そのフェーズの間中、スイッチが「開いている/閉まっている」状態にすることを指す。

=== `LD` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`LD`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [×], [○],
  [P4], [$"Mem" arrow "ALU" arrow "A"$], [×], [×], [×], [○],
)
  )<LD>
]


=== `ST` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`ST`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [×], [○],
  [P4], [$"A" arrow "ALU" arrow "Mem"$], [×], [×], [×], [×],
)
  )<ST>
]

=== `ADD` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`ADD`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [×], [○],
  [P4], [$"Mem" arrow "ALU" arrow "A"$], [×], [×], [×], [○],
)
  )<ADD>
]

=== `BA` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`BA`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [×], [○],
)
  )<BA>
]


== 【実習 1】

#h(1em)シミュレータに ST 命令の機能を実装せよ。アドレス方式は少なくとも「絶対アドレス」をサポートすること。ST 命令だけのプログラムを入力して実行し、その動作を確認せよ。レポートでは`cpuboard.h` と `cpuboard.c` の内容について解説すること（ただし、`cpuboard.h` については、内容に追加や変更を行わなかった場合は省略してよい）。また、動作の様子が確認できる実行結果も報告すること。

=== ソースコード

#h(1em) Moodle配布の`main.c`、 `cpuboard.h`には改変を加えなかったので、以下に`cpuboard.c`のみを示す。今回は、ST命令の読み込み元として、ACC, IX、格納先として$"ACC", "IX", [d], (d), ["IX"+d], ("IX"+d)$を対応させた。

#sourcecode[```c
/*
 *	Project-based Learning II (CPU)
 *
 *	Program:	instruction set simulator of the Educational CPU Board
 *	File Name:	cpuboard.c
 *	Descrioption:	simulation(emulation) of an instruction
 */

#include "cpuboard.h"

#include <stdio.h>

#define A_ACC 0b00000000
#define A_IX 0b00000001
#define B_ACC 0b00000000
#define B_IX 0b00000001
#define B_LITERAL_D 0b00000010
#define B_ABS_PROG_D 0b00000100
#define B_ABS_DATA_D 0b00000101
#define B_REL_PROG_IXD 0b00000110
#define B_REL_DATA_IXD 0b00000111

/*=============================================================================
 *   Simulation of a Single Instruction
 *===========================================================================*/
int step(Cpub *cpub) {
  /*
   *   [ add codes here for the simulation of an instruction ]
   *   [ return RUN_STEP or RUN_HALT ]
   */

  Uword *ir1 = &cpub->mem[cpub->pc++];
  Uword A = (*ir1 & 0b00001000) >> 3;  // 0000000A
  Uword B = (*ir1 & 0b00000111);       // 00000BBB

  // NOP
  if ((*ir1 & 0b11111000) == 0b00000000) {
    return RUN_STEP;
  }

  // ST 0111ABBB
  if ((*ir1 & 0b11110000) == 0b01110000) {
    Uword *A_ptr = NULL;
    switch (A) {
      case A_ACC:
        A_ptr = &cpub->acc;
        break;
      case A_IX:
        A_ptr = &cpub->ix;
        break;
      default:
        break;
    }
    Uword *B_ptr = NULL;
    switch (B) {
      case B_ACC:
        B_ptr = &cpub->acc;
        break;
      case B_IX:
        B_ptr = &cpub->ix;
        break;
      case B_LITERAL_D:
      case B_LITERAL_D | 0b00000001:
        fprintf(stderr,
                "A ST instruction with literal target is not supported.\n");
        return RUN_HALT;
        break;
      case B_ABS_PROG_D: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2];
      } break;
      case B_ABS_DATA_D: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2 + 0x100];
      } break;
      case B_REL_PROG_IXD: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2 + cpub->ix];
      } break;
      case B_REL_DATA_IXD: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2 + cpub->ix + 0x100];
      } break;
      default:
        break;
    }

    if (A_ptr != NULL && B_ptr != NULL) {
      *B_ptr = *A_ptr;
    } else {
      fprintf(stderr,
              "Resolving address for either A or B failed. A: %p, B: %p\n",
              A_ptr, B_ptr);
      return RUN_HALT;
    }
    return RUN_STEP;
  }

  return RUN_HALT;
}
```]

=== 実行結果

#h(1em)コンパイルは`gcc main.c cpuboard.c -o main`で行った。

==== ST: $"ACC" arrow [d]$

#h(1em)実行する機械語プログラムとして、以下の`prog.txt`を用意した。
この機械語プログラムは、ST命令$A arrow B$のAを*ACC*、Bを*プログラム領域の絶対アドレス指定 [d]*として実行するものである。つまり、ACCの値を主記憶装置のプログラム領域のFFH番地(0FFH番地)に格納するものである。

#sourcecode[```
74 ff
```]

$
(74 space "ff")_16 = (01110100 space 11111111)_2
$


#h(1em)以下に実行結果を示す。まず、`r prog.txt`で上記プログラムを主記憶装置のプログラム領域の00H番地(000H番地)以降に読み込んだ。そして、`s acc 83`でACCの値に83Hを格納した。次に、`i`でPCの命令を実行した。結果、0FFH番地に83Hが正しく格納されていることが確認できた。

#sourcecode[```
 ReoHakase in  project2/cpu/src on   main  🤷5 
❯ ./main
CPU0,PC=0x0> r prog.txt
CPU0,PC=0x0> s acc 83
        acc=0x83(-125,131)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> i
CPU0,PC=0x2> m 0ff
    | 0f0:  00 00 00 00 00 00 00 00    | 0f8:  00 00 00 00 00 00 00 83
CPU0,PC=0x2> 
```]

==== ST: $"ACC" arrow (d)$

#h(1em)実行する機械語プログラムとして、以下の`prog.txt`を用意した。
この機械語プログラムは、ST命令$A arrow B$のAを*ACC*、Bを*データ領域の絶対アドレス指定 (d)*として実行するものである。つまり、ACCの値を主記憶装置のデータ領域のCCH番地(1CCH番地)に格納するものである。

#sourcecode[```
75 cc
```]

$
(75 space "cc")_16 = (01110101 space 11001100)_2
$


#h(1em)以下に実行結果を示す。まず、`r prog.txt`で上記プログラムを主記憶装置のプログラム領域の00H番地(000H番地)以降に読み込んだ。そして、`s acc 77`でACCの値に77Hを格納した。次に、`i`でPCの命令を実行した。結果、1CCH番地に77Hが正しく格納されていることが確認できた。

#sourcecode[```
 ReoHakase in  project2/cpu/src on   main  🤷5 
❯ ./main                       
CPU0,PC=0x0> r prog.txt
CPU0,PC=0x0> s acc 77
        acc=0x77(119,119)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> i
CPU0,PC=0x2> m 1cc
    | 1c0:  00 00 00 00 00 00 00 00    | 1c8:  00 00 00 00 77 00 00 00
CPU0,PC=0x2> 
```]

==== ST: $"ACC" arrow ["IX"+d]$

#h(1em)実行する機械語プログラムとして、以下の`prog.txt`を用意した。
この機械語プログラムは、ST命令$A arrow B$のAを*ACC*、Bを*プログラム領域のIXに対する相対アドレス指定*として実行するものである。つまり、ACCの値を主記憶装置のIX+01H番地に格納するものである。

#sourcecode[```
76 01
```]

$
(76 space "01")_16 = (01110110 space 00000001)_2
$

#h(1em)以下に実行結果を示す。まず、`r prog.txt`で上記プログラムを主記憶装置のプログラム領域の00H番地(000H番地)以降に読み込んだ。そして、`s acc 70`でACCの値に70Hを格納した。次に、`s ix d0`でIXにD0Hを格納した。次に、`i`でPCの命令を実行した。結果、IX+01H=0D1H番地に70Hが正しく格納されていることが確認できた。

#sourcecode[```
 ReoHakase in  project2/cpu/src on   main  🤷5 
❯ ./main
CPU0,PC=0x0> r prog.txt
CPU0,PC=0x0> s acc 70
        acc=0x70(112,112)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> s ix d0
        acc=0x70(112,112)    ix=0xd0(-48,208)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> i
CPU0,PC=0x2> m d1
    | 0d0:  00 70 00 00 00 00 00 00    | 0d8:  00 00 00 00 00 00 00 00
CPU0,PC=0x2> 
```]

==== ST: $"ACC" arrow ("IX"+d)$

#h(1em)実行する機械語プログラムとして、以下の`prog.txt`を用意した。
この機械語プログラムは、ST命令$A arrow B$のAを*ACC*、Bを*データ領域のIXに対する相対アドレス指定*として実行するものである。つまり、ACCの値を主記憶装置のIX+02H番地に格納するものである。

#sourcecode[```
77 02
```]

$
(77 space "02")_16 = (01110111 space 00000010)_2
$

#h(1em)以下に実行結果を示す。まず、`r prog.txt`で上記プログラムを主記憶装置のプログラム領域の00H番地(000H番地)以降に読み込んだ。そして、`s acc 69`でACCの値に69Hを格納した。次に、`s ix e0`でIXにE0Hを格納した。次に、`i`でPCの命令を実行した。結果、IX+02H+100H=1E2H番地に69Hが正しく格納されていることが確認できた。

#sourcecode[```
❯ ./main
CPU0,PC=0x0> r prog.txt
CPU0,PC=0x0> s acc 69
        acc=0x69(105,105)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> s ix e0
        acc=0x69(105,105)    ix=0xe0(-32,224)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> i
CPU0,PC=0x2> m 1e0
    | 1e0:  00 00 69 00 00 00 00 00    | 1e8:  00 00 00 00 00 00 00 00
CPU0,PC=0x2> x
```]

#pagebreak()

== 【演習 3】 再提出

#h(1em)図 4 の「命令実行フェーズ」と図 5 の「ブロック構成」とを比較対照しながら、“LD”、“ST”、“ADD”、“BA” の 4 つの命令のそれぞれ（アドレス方式は「絶対アドレス」とする）について CPU 内部の動作追跡し、ブロック構成図中の ⊗ で示されたスイッチの開閉（on/off）を、各命令実行フェーズにおいてどのように制御すればよいか答えよ。なお、ALU の左/右入力と、命令語の A/B オペランドとの関係に留意せよ。また、あるフェーズにおいてスイッチを「開ける/閉める」とは、そのフェーズの間中、スイッチが「開いている/閉まっている」状態にすることを指す。

=== `LD` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`LD`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [○], [○],
  [P4], [$"Mem" arrow "ALU" arrow "A"$], [×], [×], [○], [○],
)
  )<LD>
]


=== `ST` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`ST`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [○], [○],
  [P4], [$"A" arrow "ALU" arrow "Mem"$], [×], [×], [○], [×],
)
  )<ST>
]

=== `ADD` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`ADD`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [○], [○],
  [P4], [$"Mem" arrow "ALU" arrow "A"$], [×], [×], [○], [○],
)
  )<ADD>
]

=== `BA` 命令 (絶対アドレス)

#align(center)[
  #figure(
    caption: [`BA`命令(絶対アドレス)の各フェーズごとのブロック構成上の操作],
    table(
  columns: 6,
  [*命令実行フェーズ*], [*処理*], [Sw.\#1], [Sw.\#2], [Sw.\#3], [Sw.\#4],
  [P0], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P1], [$"Mem" arrow "IR"$], [×], [×], [○], [○],
  [P2], [$"PC" arrow "MAR"\ "PC++"$], [×], [×], [×], [×],
  [P3], [$"Mem" arrow "ALU" arrow "MAR"$], [×], [×], [○], [○],
)
  )<BA>
]