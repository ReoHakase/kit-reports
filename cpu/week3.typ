#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "CPU 第3週・第4週レポート",
  // dates: ("2025年5月16日 (金)"),
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

#h(1em)単純な構成の 8 ビット・コンピュータを搭載した教育用 CPU ボードを題材に（ただし、実際にはこのボード自体は使用しない）、CPU の基本的な動作を理解する。また、各マシン命令の機能、アセンブリ言語とマシン語の関係、および、アドレス方式（アドレッシングモード）などについても、演習や実習を通して理解を深
める。

= 第 3～4 週目の実習課題

== 【実習 2】

#h(1em)実習 1 に引き続き、シミュレータを作成（完成）せよ。少なくとも、図 3 のサンプルプログラムで使用している命令については、アドレス方式やフラグ機能も含めて完全に実装すること。　実習レポートでは、`cpuboard.h` と `cpuboard.c` の内容について解説すること（ただし、`cpuboard.h` については、内容に追加や変更を行わなかった場合は省略してよい）。命令処理において工夫した点などがあれば、必ずアピールすること。

=== ソースコード`cpuboard.h`

#h(1em)変更がないため省略する。

=== ソースコード`cpuboard.c`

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

#define SM_RA 0b00000000
#define SM_LA 0b00000001
#define SM_RL 0b00000010
#define SM_LL 0b00000011

#define BC_A 0b0000
#define BC_VF 0b1000
#define BC_NZ 0b0001
#define BC_Z 0b1001
#define BC_ZP 0b0010
#define BC_N 0b1010
#define BC_P 0b0011
#define BC_ZN 0b1011
#define BC_NI 0b0100
#define BC_NO 0b1100
#define BC_NC 0b0101
#define BC_C 0b1101
#define BC_GE 0b0110
#define BC_LT 0b1110
#define BC_GT 0b0111
#define BC_LE 0b1111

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

  // ========== NOP, HLT, OUT, IN, RCF, SCF ==========

  // NOP: do nothing
  if ((*ir1 & 0b11111000) == 0b00000000) {
    return RUN_STEP;
  }

  // HLT: halt
  if ((*ir1 & 0b11111100) == 0b00001100) {
    return RUN_HALT;
  }

  // OUT: ACC -> OBUF
  if ((*ir1 & 0b11111000) == 0b00010000) {
    cpub->obuf.buf = cpub->acc;
    cpub->obuf.flag = 1;
    return RUN_STEP;
  }

  // IN: IBUF -> ACC
  if ((*ir1 & 0b11111000) == 0b00011000) {
    cpub->acc = cpub->ibuf->buf;
    cpub->ibuf->flag = 0;
    return RUN_STEP;
  }

  // RCF: CF = 0
  if ((*ir1 & 0b11111000) == 0b00100000) {
    cpub->cf = 0;
    return RUN_STEP;
  }

  // SCF: CF = 1
  if ((*ir1 & 0b11111000) == 0b00101000) {
    cpub->cf = 1;
    return RUN_STEP;
  }

  // ========== Ssm, Rsm, Bbc, JAL, JR ==========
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
  if (A_ptr == NULL) {
    fprintf(stderr, "Resolving address for A failed. A: %p\n", A_ptr);
    return RUN_HALT;
  }
  Uword shift_mode = (*ir1 & 0b00000011);

  // Ssm: A -> Shift -> A
  if ((*ir1 & 0b11110000) == 0b01000000 && (*ir1 & 0b00000100) == 0b00000000) {
    switch (shift_mode) {
      case SM_RA:
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1;
        *A_ptr = *A_ptr | ((*A_ptr & 0b01000000) << 1);
        break;
      case SM_LA:
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1;
        break;
      case SM_RL:
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1;
        break;
      case SM_LL:
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1;
        break;
      default:
        break;
    }
    return RUN_STEP;
  }

  // Rsm: A -> Shift -> A
  if ((*ir1 & 0b11110000) == 0b01000000 && (*ir1 & 0b00000100) == 0b00000100) {
    Bit prev_cf = cpub->cf, temp = 0;
    switch (shift_mode) {
      case SM_RA:
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1;
        *A_ptr = *A_ptr | (prev_cf << 7);
        break;
      case SM_LA:
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1 | (prev_cf << 7);
        break;
      case SM_RL:
        temp = *A_ptr & 0b00000001;
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1 | (temp << 7);
        break;
      case SM_LL:
        temp = (*A_ptr & 0b10000000) >> 7;
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1 | temp;
        break;
      default:
        break;
    }
    return RUN_STEP;
  }

  // Bbc: B' -> PC
  if ((*ir1 & 0b11110000) == 0b00110000) {
    Uword bc = (*ir1 & 0b00001111);
    Bit flag =
        (bc == BC_A) || (bc == BC_VF && cpub->vf == 1) ||
        (bc == BC_NZ && cpub->zf == 0) || (bc == BC_Z && cpub->zf == 1) ||
        (bc == BC_ZP && cpub->nf == 0) || (bc == BC_N && cpub->nf == 1) ||
        (bc == BC_P && (cpub->nf == 0 && cpub->zf == 0)) ||
        (bc == BC_ZN && (cpub->nf == 1 || cpub->zf == 1)) ||
        (bc == BC_NI && cpub->ibuf->flag == 0) ||
        (bc == BC_NO && cpub->obuf.flag == 0) ||
        (bc == BC_NC && cpub->cf == 0) || (bc == BC_C && cpub->cf == 1) ||
        (bc == BC_GE && (cpub->vf ^ cpub->nf) == 0) ||
        (bc == BC_LT && (cpub->vf ^ cpub->nf) == 1) ||
        (bc == BC_GT && ((cpub->vf ^ cpub->nf) == 0 && cpub->zf == 0)) ||
        (bc == BC_LE && ((cpub->vf ^ cpub->nf) == 1 || cpub->zf == 1));
    Uword b_prime = cpub->mem[cpub->pc++];
    if (flag) {
      cpub->pc = b_prime;
    }
    return RUN_STEP;
  }

  // JAL: PC+2 -> ACC; B' -> PC
  if (*ir1 == 0b00001010) {
    cpub->acc = cpub->pc + 2;
    Uword b_prime = cpub->mem[cpub->pc++];
    cpub->pc = b_prime;
    return RUN_STEP;
  }

  // JR: ACC -> PC
  if (*ir1 == 0b00001011) {
    cpub->pc = cpub->acc;
    return RUN_STEP;
  }

  // ========== LD, ST, ADD, ADC, SUB, SBC, CMP, AND, OR, EOR
  Uword *B_ptr = NULL, *ir2 = NULL;
  switch (B) {
    case B_ACC:
      B_ptr = &cpub->acc;
      break;
    case B_IX:
      B_ptr = &cpub->ix;
      break;
    case B_LITERAL_D:
    case B_LITERAL_D | 0b00000001:
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = ir2;
      break;
    case B_ABS_PROG_D: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2];
    } break;
    case B_ABS_DATA_D: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + 0x100];
    } break;
    case B_REL_PROG_IXD: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + cpub->ix];
    } break;
    case B_REL_DATA_IXD: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + cpub->ix + 0x100];
    } break;
    default:
      break;
  }
  if (B_ptr == NULL) {
    fprintf(stderr, "Resolving address for B failed. B: %p\n", B_ptr);
    return RUN_HALT;
  }

  // LD: B -> A
  if ((*ir1 & 0b11110000) == 0b01100000) {
    *A_ptr = *B_ptr;
    return RUN_STEP;
  }

  // ST: A -> B
  if ((*ir1 & 0b11110000) == 0b01110000) {
    *B_ptr = *A_ptr;
    return RUN_STEP;
  }

  // ADD: A + B -> A
  if ((*ir1 & 0b11110000) == 0b10110000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A + B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // ADC: A + B + CF -> A
  if ((*ir1 & 0b11110000) == 0b10010000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A + B + cpub->cf);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->cf = ((Am & Bm) | ((Am | Bm) & (~Sm & 0x80))) ? 1 : 0;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // SUB: A - B -> A
  if ((*ir1 & 0b11110000) == 0b10100000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A - B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // SBC: A - B - CF -> A
  if ((*ir1 & 0b11110000) == 0b10000000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A - B - cpub->cf);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->cf = ((Am & Bm) | ((Am | Bm) & (~Sm & 0x80))) ? 1 : 0;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // CMP: A - B
  if ((*ir1 & 0b11110000) == 0b11110000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A - B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    return RUN_STEP;
  }

  // AND: A & B -> A
  if ((*ir1 & 0b11110000) == 0b11100000) {
    Uword S = *A_ptr & *B_ptr;
    cpub->nf = (S & 0x80) != 0;
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // OR: A | B -> A
  if ((*ir1 & 0b11110000) == 0b11010000) {
    Uword S = *A_ptr | *B_ptr;
    cpub->nf = (S & 0x80) != 0;
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // EOR: A ^ B -> A
  if ((*ir1 & 0b11110000) == 0b11000000) {
    Uword S = *A_ptr ^ *B_ptr;
    cpub->nf = (S & 0x80) != 0;
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  return RUN_HALT;
}
```]

=== 実装の解説

==== 命令の実装方針

命令をオペランドの複雑さに応じて以下の3つに分類し、それぞれに対して効率的な処理フローを設計した。また、ネストを浅くするために全体的に早期returnを重視した。

- *単純な命令（NOP, HLT, OUT, IN, RCF, SCF）:*
  オペコードのみで動作が決定する命令群。これらは命令フェッチ後、オペコードを判別し即座に対応する処理を実行する。
  例：`NOP (0b00000000)`, `HLT (0b00001100)`

- *レジスタ指定が必要な命令（Ssm, Rsm, Bbc, JAL, JR）:*
  オペコードに加え、操作対象のレジスタ（Aオペランド）を指定する必要がある命令群。Aオペランドデコーダにより対象レジスタへのポインタを取得し、処理を行う。
  例：`Ssm (0b01000000)`, `Bbc (0b00110000)`

- *アドレッシングモードが必要な命令（LD, ST, ADD, ADC, SUB, SBC, CMP, AND, OR, EOR）:*
  オペコード、レジスタ指定（Aオペランド）、さらにメモリアクセスや即値のためのアドレッシングモード（Bオペランド）を指定する、最も複雑な命令群。Bオペランドデコーダにより、メモリアドレスや即値へのポインタを解決してから処理を実行する。
  例：`LD (0b01100000)`, `ADD (0b10110000)`

==== 工夫した点

命令処理の実装において、以下の点に特に注力した。

- *アドレッシングモードの効率的な解決*
  Bオペランドが示す多様なアドレッシングモード（即値、絶対アドレス、インデックス相対アドレスなど）を解決するため、`switch`文を用いたデコーダを実装した。これにより、各アドレッシングモードに対応するメモリアドレスやデータへのポインタ（`B_ptr`）を一元的に取得できる。
  #sourcecode(numbers-start: 207, ```c
  // ========== LD, ST, ADD, ADC, SUB, SBC, CMP, AND, OR, EOR
  Uword *B_ptr = NULL, *ir2 = NULL;
  switch (B) {
    case B_ACC:
      B_ptr = &cpub->acc;
      break;
    case B_IX:
      B_ptr = &cpub->ix;
      break;
    case B_LITERAL_D:
    case B_LITERAL_D | 0b00000001:
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = ir2;
      break;
    case B_ABS_PROG_D: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2];
    } break;
    case B_ABS_DATA_D: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + 0x100];
    } break;
    case B_REL_PROG_IXD: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + cpub->ix];
    } break;
    case B_REL_DATA_IXD: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + cpub->ix + 0x100];
    } break;
    default:
      break;
  }
  if (B_ptr == NULL) {
    fprintf(stderr, "Resolving address for B failed. B: %p\n", B_ptr);
    return RUN_HALT;
  }
  ```)

  特に、プログラムメモリ領域（`0x000-0x0FF`）とデータメモリ領域（`0x100-0x1FF`）の区別を明確にし、アドレッシングモードに応じて適切にオフセット（データメモリの場合 `+ 0x100`）を適用している。

- *フラグ演算の正確性と可読性*
  `Uword` (`unsigned char`)のビット演算のみで実装した。
  #sourcecode(numbers-start: 257, ```c
  // ADD: A + B -> A
  if ((*ir1 & 0b11110000) == 0b10110000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A + B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }
  ```)

- *条件分岐命令（Bbc）の判定ロジック集約*
  16種類存在する分岐条件の判定を、`Bit flag = (条件1) || (条件2) || ... ;` の形式で単一の論理式に集約した。これにより、多数の `if-else if` を避けてコードを簡潔に保ち、各分岐条件マクロ（`BC_VF`, `BC_NZ` など）との対応も明確にした。
  #sourcecode(numbers-start: 170, ```c
  // Bbc: B' -> PC
  if ((*ir1 & 0b11110000) == 0b00110000) {
    Uword bc = (*ir1 & 0b00001111);
    Bit flag =
        (bc == BC_A) || (bc == BC_VF && cpub->vf == 1) ||
        (bc == BC_NZ && cpub->zf == 0) || (bc == BC_Z && cpub->zf == 1) ||
        (bc == BC_ZP && cpub->nf == 0) || (bc == BC_N && cpub->nf == 1) ||
        (bc == BC_P && (cpub->nf == 0 && cpub->zf == 0)) ||
        (bc == BC_ZN && (cpub->nf == 1 || cpub->zf == 1)) ||
        (bc == BC_NI && cpub->ibuf->flag == 0) ||
        (bc == BC_NO && cpub->obuf.flag == 0) ||
        (bc == BC_NC && cpub->cf == 0) || (bc == BC_C && cpub->cf == 1) ||
        (bc == BC_GE && (cpub->vf ^ cpub->nf) == 0) ||
        (bc == BC_LT && (cpub->vf ^ cpub->nf) == 1) ||
        (bc == BC_GT && ((cpub->vf ^ cpub->nf) == 0 && cpub->zf == 0)) ||
        (bc == BC_LE && ((cpub->vf ^ cpub->nf) == 1 || cpub->zf == 1));
    Uword b_prime = cpub->mem[cpub->pc++];
    if (flag) {
      cpub->pc = b_prime;
    }
    return RUN_STEP;
  }
  ```)

- *エラーハンドリング*
  `cpuboard.c` の `step` 関数において、不正なオペランド（例：未定義のAオペランドやBオペランドの組み合わせ）が検出された場合に、エラーメッセージを標準エラー出力 (`stderr`) に表示し、`RUN_HALT` を返してシミュレータの実行を安全に停止させるようにしました。これにより、予期せぬ命令コードによるクラッシュや無限ループを避け、問題箇所を特定しやすくしました。

  #sourcecode[```c
    if (B_ptr == NULL) {
    fprintf(stderr, "Resolving address for B failed. B: %p\n", B_ptr);
    return RUN_HALT;
  }
  ```]

- *マクロ*
  命令コードのビット列をマクロで定義した。これにより、コードの可読性が上がる。
  #sourcecode[```c
  #define B_ACC 0b00000000
  #define B_IX 0b00000001
  #define B_LITERAL_D 0b00000010
  #define B_ABS_PROG_D 0b00000100
  #define B_ABS_DATA_D 0b00000101
  #define B_REL_PROG_IXD 0b00000110
  #define B_REL_DATA_IXD 0b00000111
```]

上記の実装により、教育用CPUボードの命令セットシミュレータとして、課題で要求される仕様に沿った正確な動作と、ソースコードの可読性・保守性の両立を目指した。

== 【実習 3】

#h(1em)実習 2 で作成したシミュレータを用いて図 3のサンプルプログラムを実行し、正しくシミュレータが動作することを確認せよ注）。シミュレータのコンソールにおいて 1 命令ずつ実行し、命令単位で正しく動作していることを示すこと。

=== 機械語プログラム `sample.txt`

実験テキストより、サンプルプログラムを引用した。これは、$"ACC" times "IX" -> "ACC"$を計算するものである。一時的にメモリ$(03H)$を用いている。

#sourcecode[```
75 03
C0
B5 03
AA 01
31 03
0F
```]

これをアセンブリ風に解説すると下記のようになる。

#sourcecode[```
START:ST ACC,(03H) ; ACCの値を(03H)に格納 ACC -> (03H)
      EOR ACC,ACC ; ACCを0にする
LOOP: ADD ACC,(03H) ; ACCに(03H)の値を加算 ACC + (03H) -> ACC
      SUB IX,1 ; IXをデクリメント IX - 1 -> IX
      BNZ LOOP ; IXが0でない場合(ZF=0)はLOOPに分岐
      HLT ; プログラムを停止
      END
```]

=== 実行結果

#h(1em)シミュレータのコンソールにおいて 1 命令ずつ実行し、命令単位で正しく動作していることを示す。まず、`r sample.txt`で上記のプログラムを`[00H]`を先頭に読み込んだ。次に、`s acc 1f`で`ACC`を$"1F"_16$に設定し、`s ix 06`で`IX`を$06_16$に設定した。

$
"1F"_16 times "06"_16 = "BA"_16\ <=> 31_10 times 6_10 = 186_10 "(符号なしの場合)"
$

その後、`i`で1命令ずつ実行し、`d`でレジスタとフラグの値を表示した。
その出力から、以下のように正しく動作していることが示せた。特に、加算終了後のレジスタの値が、$"ACC"="BA"_16, "IX"=0$になっていることがわかる。

#figure(
  caption: "サンプルプログラムの動作確認の説明",
  table(
    columns: (1fr,1fr,1fr),
    [出力の行], [命令], [正しく動作している根拠],
    [11], [`START:ST ACC,(03H)`], [#lineref(<mem>)で1Fが(03H)に格納されている。],
    [16], [`EOR ACC,ACC`], [ACCが0になっている。],
    [22], [`LOOP:ADD ACC,(03H)`], [ACCが0から1Fになっている。],
    [26], [`SUB IX,1`], [IXが6から5になっている。ZF=0になっている。],
    [30], [`BNZ LOOP`], [ZF=0でLOOPに分岐している。PCが0x3になっている。],
    table.hline(stroke: 0.5pt),
    [省略],[-],[IXのデクリメント後の値が0になるまでは同様の動作であるため。],
    table.hline(stroke: 0.5pt),
    [86], [`SUB IX,1`], [IXが1から0になっている。ZF=1になっている。],
    [90], [`BNZ LOOP`], [ZF=0でLOOPに分岐していない。ACCの値がBAになっている。],
    [93], [`HLT`], [プログラムが停止している。],
  )
)

#sourcecode(highlighted: (19,22,34,46,58,70,82,93), ```
 ReoHakase in  project2/cpu/src on   main  🤷5 
❯ ./main
CPU0,PC=0x0> r sample.txt
CPU0,PC=0x0> s acc 1f
        acc=0x1f(31,31)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> s ix 06
        acc=0x1f(31,31)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> i
CPU0,PC=0x2> d
        acc=0x1f(31,31)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x2> i
CPU0,PC=0x3> d
        acc=0x00(0,0)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=1
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> m 103
    | 100:  00 00 00 1f 00 00 00 00    | 108:  00 00 00 00 00 00 00 00 // <mem>
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0x1f(31,31)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x5> i
CPU0,PC=0x7> d
        acc=0x1f(31,31)    ix=0x05(5,5)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x7> i
CPU0,PC=0x3> d
        acc=0x1f(31,31)    ix=0x05(5,5)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0x3e(62,62)    ix=0x05(5,5)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x5> i
CPU0,PC=0x7> d
        acc=0x3e(62,62)    ix=0x04(4,4)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x7> i
CPU0,PC=0x3> d
        acc=0x3e(62,62)    ix=0x04(4,4)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0x5d(93,93)    ix=0x04(4,4)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x5> i
CPU0,PC=0x7> d
        acc=0x5d(93,93)    ix=0x03(3,3)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x7> i
CPU0,PC=0x3> d
        acc=0x5d(93,93)    ix=0x03(3,3)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0x7c(124,124)    ix=0x03(3,3)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x5> i
CPU0,PC=0x7> d
        acc=0x7c(124,124)    ix=0x02(2,2)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x7> i
CPU0,PC=0x3> d
        acc=0x7c(124,124)    ix=0x02(2,2)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0x9b(-101,155)    ix=0x02(2,2)   cf=0 vf=1 nf=1 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x5> i
CPU0,PC=0x7> d
        acc=0x9b(-101,155)    ix=0x01(1,1)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x7> i
CPU0,PC=0x3> d
        acc=0x9b(-101,155)    ix=0x01(1,1)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0xba(-70,186)    ix=0x01(1,1)   cf=0 vf=0 nf=1 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x5> i
CPU0,PC=0x7> d
        acc=0xba(-70,186)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=1
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x7> i
CPU0,PC=0x9> d
        acc=0xba(-70,186)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=1
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x9> i
Program Halted.
CPU0,PC=0xa>  
```)