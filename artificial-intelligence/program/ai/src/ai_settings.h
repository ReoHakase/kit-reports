#ifndef _AI_SETTINGS_H_
#define _AI_SETTINGS_H_

#include "./common/ai_rnd.h"

/******************/
/***  実験設定  ***/
/******************/

/*** 基本設定 ***/

/*
  週の番号（1, 2, 3, 4 のいずれか）
*/
#define WEEK 4

/*
  シミュレータのコース定義ファイル名
  シミュレータを起動すると、simulatorフォルダ内にある
  以下の名前のコース定義ファイル（デフォルトでは "course.txt"）が読み込まれる
*/
#define COURSE_FILE "course4.txt"

/*** 1週目《本能的反応》には設定項目は無い． ***/

/*** 2週目《学習反応》の設定 ***/

#define RL_NUM_EPISODES                                                                                                        \
  100 /* エピソード数（変更してもよいが，変更した場合はその旨をレポートに記述すること） \
       */

// #define RL_ALPHA 0.03 /* 学習率 */

// #define RL_GAMMA 0.1 /* 割引率 */

// #define RL_TAU 1.0 /* ソフトマックス法（ボルツマン選択）の温度 */

#define RL_ALPHA 0.7 /* 学習率 */

#define RL_GAMMA 0.4 /* 割引率 */

#define RL_TAU 0.2 /* ソフトマックス法（ボルツマン選択）の温度 */
//

/* Q値を保存する際のCSVファイル名は自動生成されます:
 * qvalues_alpha%.2f_gamma%.2f_tau%.2f.csv */
#define RL_QVALUES_FILE_NAME \
  "qvalues.csv" /* 後方互換性のため定義（実際には使用されない） */

/*** 3週目《熟考》の設定 ***/

#define PS_RULE_BASE_FILE                                                                          \
  "rulebase3.txt" /* ルールベースファイル名（ルールベースファイルは rulebase \
                    フォルダ内に保存すること）*/

#define PS_CONFLICT_RESOLUTION_STRATEGY last /* 競合解消戦略 */

/*
  競合解消戦略は以下の中から選択する．

           first : 最初に定義したルールを選択する
            last : 最後に定義したルールを選択する
    most_complex : 条件が最も厳しい（条件部の要素が最多の）ルールを選択する
   least_complex : 条件が最も緩い（条件部の要素が最少の）ルールを選択する
          newest : 最も最近に使われたルールを選択する
          oldest : 最も過去に使われたルールを選択する
  least_frequent : 選択された回数が最も少ないルールを選択する
   most_frequent : 選択された回数が最も多いルールを選択する
*/

/*** 4週目《内省的思考》の設定 ***/

#define BI_RULE_BASE_FILE                                                                 \
  "rulebase.txt" /* ルールベースファイル名（ルールベースファイルは \
                    rulebase フォルダ内に保存すること）*/

#define BI_CONFLICT_RESOLUTION_STRATEGY \
  {most_complex, most_frequent, last} /* 競合解消戦略 */

#define BI_ALPHA {1, 1, 1} /* ベータ分布のαの値 */

#define BI_BETA {1, 1, 1} /* ベータ分布のβの値 */

#define BI_CRITERION mean /* 信頼度更新基準（mean：平均値，mode：最頻値） */

#define BI_EPSILON 0.1 /* ε-greedy法のεの値 */

#define BI_CERTAINTY_FILE_NAME                                                                                           \
  "certainty.csv" /* 各戦略の信頼度・成功回数・失敗回数の変化を保存する際のCSVファイル名 \
                   */

/*
・競合解消戦略を複数指定する場合は，以下の例のようにC言語の配列の形式で指定する．
  #define BI_CONFLICT_RESOLUTION_STRATEGY {most_complex, newest, most_frequent}

 ・ベータ分布のα，βの値は戦略ごとに指定する．
   上記の例のように3つの競合解消戦略を指定した場合，例えば，
   #define BI_ALPHA {1, 2, 3}
   と定義すると，most_complex のαの値は 1，newest のαの値は 2，most_frequent
のαの値は 3 となる． β（BI_BETA）の指定法も同様である．

   競合解消戦略の数とα，βの値の数は同数にすること．

・BI_CERTAINTY_FILE_NAME
に指定したファイルに，各戦略の信頼度・成功回数・失敗回数の変化がCSV形式で書き出される．
  各戦略の信頼度は，BI_CONFLICT_RESOLUTION_STRATEGY
に指定した順番で１行に書き出される． 信頼度の右隣に，成功・失敗回数(#Success,
#Failure)も書き出される．
  シミュレーション開始後，最初に戦略が使用された時にファイルが作成（既にファイルがある場合は上書き）され，
  ２回目以降の使用時には，信頼度，成功・失敗回数がファイルに追記される．
*/

/*** その他の設定（通常は変更する必要は無い） ***/

/*** 表示に関する設定（表示したくないものはコメントアウトせよ） ***/

/* #define PRINT_PROX_SENSOR_VALUES */ /* 距離センサの値を表示する（実機で使用）
                                        */

#define PRINT_AGENT_ACTIONS /* e-puckの行動を表示する（実機で使用） */

/*
【エネルギーの最大値】（シミュレータでのみ有効）
シミュレータでのエージェントのエネルギーの最大値を設定する．エネルギーの初期値もこの値になる．
実機の場合は，ハードウェアの制約上，この値に関係なくエネルギーの最大値・初期値は6となる．
 */
#define MAX_ENERGY 6

/*
【最大行動可能回数】（シミュレータでのみ有効）
MAX_ACTION_NUM 回行動するとエネルギーが残っていてもエピソードが終了する．
*/
#define MAX_ACTION_NUM 1000

/*
【ポイントマーカから得られる点数の最大値】（シミュレータでのみ有効）
ポイントマーカから得点した後，n
回目の行動で再び同じポイントマーカを認識した場合， そのマーカから得られる点数は
n 点となる． 但し，得点の上限は MAX_POINT_MARKER_SCORE 点とする．
*/
#define MAX_POINT_MARKER_SCORE 10

/*
 【一括実行時のログ表示】（シミュレータのみ有効）
 0 にするとシミュレータで一括表示を選択した時に全てのログが表示される．
 0 以外にすると実験結果（獲得スコア）のみが表示される．
 */
#define LOG_RESULT_ONLY 1

/*** 基本設定 ***/

/* 実機とシミュレータのいずれを使用するか（今年度はシミュレータのみ使用） */
/* #define USE_EPUCK */ /* 実機を使用する */
#define USE_SIMULATOR   /* シミュレータを使用する */

/* COMポート番号（例えば“COM4”であれば 4
 * とする）（実機用設定．今年度は使用しない） */
#define COM_PORT 4

/*** 1週目《サンプルプログラム》の設定（マーカの認識に関する設定） ***/

#define YV 35 /* 赤色マーカーの代表値 */

#define BV 80 /* 青色マーカーの代表値 */

#define PV 110 /* 紫色マーカーの代表値 */

#define N_COLOR_PIXELS 100 /* マーカ判定のために必要な色付ピクセル数 */

#define VARIANCE_TH 300 /* マーカの模様を識別するための明度分散の閾値 */
/*
VARIANCE_TH は、
値を小さくするとマーカを壁と誤って認識することは少なくなるが、縦縞と横縞と市松模様を混同しやすくなる。
値を大きくすると縦縞と横縞と市松模様を見分ける精度は上がるが、マーカを壁と誤って認識する可能性が高くなる。
*/

/*** 1週目《本能的反応》の設定（実機用設定．今年度は使用しない） ***/

/* e-puckの速度 */

#define BASE_SPEED 200 /* 直進の最高速度 */

#define TURN_SPEED 150 /* 方向転換時の回転速度 */

#define SLOW_SPEED 80 /* センサ値を調べながらの移動・回転速度 */

/* 閾値（距離センサ値は距離とは非線形．距離とセンサ値の関係は Moodle
 * を参照せよ） */

#define AVOID_TH 6.0 /* 衝突を回避するときの壁からのLOG距離（1.5cm） */

#define SURVEY_TH 6.0 /* 調査を始める時の壁からのLOG距離（1.5cm） */

/* 回転（正確に90ﾟ/180ﾟ回転しない場合は下記の値を調整せよ）*/

#define TURN_L_DEGREE 90 /* 左を向くときの回転角 */

#define TURN_R_DEGREE 90 /* 右を向くときの回転角 */

#define TURN_B_DEGREE 180 /* 後ろを向くときの回転角 */

#define STEPS_PER_DEGREE 2.6 /* 1度あたりのステップ数 */

/*
左を向く場合のステップ数：TURN_L_DEGREE * STEPS_PER_DEGREE
右を向く場合のステップ数：TURN_R_DEGREE * STEPS_PER_DEGREE
後ろを向く場合のステップ数：TURN_B_DEGREE * STEPS_PER_DEGREE
※ステップ数が大きいほど大きく回転する．

例えば，左方向の回転のみ調整したい場合は，TURN_L_DEGREE の値を変えるとよい．
全ての方向の回転を一括して調整したい場合は，STEPS_PER_DEGREE
の値を変えるとよい．
*/

/* その他 */

#define AVOID_STRENGTH \
  10 /* 回避行動の強さ（大きいほど，避けるときの回転が大きい） */

/*** 2週目《学習反応》の設定（実機用設定．今年度は使用しない） ***/

#define RL_UPDATE_QVALUES 1 /* Q値を更新するか（1:更新する，0:更新しない） */

#define RL_LOAD_QVALUES 0 /* 学習結果のQ値を次回の実行に引き継ぐか */
/*
  RL_LOAD_QVALUES を 1 にすると，Q学習終了時にQ値表が qvalues.txt
  に自動的に保存され， 次回のプログラム起動時に，自動的にQ値が qvalues.txt
  から読み込まれる． RL_LOAD_QVALUES を 0
  にすると，Q値表は保存されず，プログラム起動時に全てのQ値は 0 に初期化される．
*/

/*** 2週目《学習反応》の設定（変更する必要のないもの） ***/

#define RL_NUM_STATES 3 /* 状態数 */

#define RL_NUM_ACTIONS 3 /* 行動数 */

#define RL_SAVE_QVALUES_FOR_EACH_EPISODE                                                                                                 \
  1 /* Q値をエピソード毎に保存するか（1:エピソード毎に保存する，0:Q値が更新される度に保存する） \
     */

#define RL_SEED DEFAULT_SEED /* 乱数のシード値 */
/*
  ※乱数のシード値は DEFAULT_SEED にすると実行する度に異なる結果が得られる．

整数値（0～4294967295の範囲）を指定すると，値を変えない限り毎回同じ結果が得られる．
*/

/*** 3週目《熟考》の設定（変更する必要のないもの） ***/

#define PS_SEED DEFAULT_SEED /* 乱数のシード値 */

/*** 4週目《内省的思考》の設定（変更する必要のないもの） ***/

#define BI_SEED DEFAULT_SEED /* 乱数のシード値 */

#endif
