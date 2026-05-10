#ifndef _PS_CONFLICT_RESOLUTION_H_
#define _PS_CONFLICT_RESOLUTION_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ps_defs.h"
#include "ps_types.h"
#include "ps_rule.h"
#include "../common/ai_common.h"
#include "../common/ai_print.h"
#include "../etc/read.h"

#define CR_ID_INVALID 0
#define CR_ID_FIRST first
#define CR_ID_LAST last
#define CR_ID_MOST_COMPLEX most_complex
#define CR_ID_LEAST_COMPLEX least_complex
#define CR_ID_NEWEST newest
#define CR_ID_OLDEST oldest
#define CR_ID_LEAST_FREQUENT least_frequent
#define CR_ID_MOST_FREQUENT most_frequent
#define CR_ID_RANDOM (most_frequent + 1)

static int n_strategies = 0;
static int n_strategies_allocated = 0;
static ps_cr_strategy *strategies = NULL;
static const ps_cr_strategy *selected_strategy = NULL;
static const ps_cr_strategy *last_selected_strategy = NULL;
static double epsilon = 0;
static char strategy_name[CR_ID_RANDOM + 1][32];

/* 初期化 */
void ps_cr_initialize(void);

/* 終了処理 */
void ps_cr_finalize(void);

/* 競合解消を行う */
void ps_cr_resolve(ps_rule **candidates, int *num_candidates);

/* 確信度が最も高い戦略を選択する */
void ps_cr_resolve_by_confidence(ps_rule **candidates, int *num_candidates);

/* 指定された ID を持つ戦略により競合解消を行う */
void ps_cr_resolve_by_id(ps_rule **candidates, int *num_candidates, int id);

/* ε-greedy法による競合解消を行う */
void ps_cr_resolve_greedy(ps_rule **candidates, int *num_candidates);

/* ε-greedy法のεの値を設定する */
void ps_cr_set_epsilon(double value);

/* 競合解消戦略を追加する */
void ps_cr_add_strategy(ps_cr_strategy strategy);

/* 選択された競合解消戦略を取得する */
const ps_cr_strategy *ps_cr_get_selected_strategy(void);

/* 最後に選択された（ランダム選択以外の）競合解消戦略を取得する */
const ps_cr_strategy *ps_cr_get_last_selected_strategy(void);

/* 競合解消戦略用のメモリを確保する */
ps_cr_strategy *ps_cr_allocate(void);

/* 使用したメモリを解放する */
void ps_cr_free(void);

/* 競合解消戦略を設定する */
#if 0
void ps_cr_set(const char *strategies);
#else
void ps_cr_set(const int *strategies, int num_strategies);
#endif

/* 競合解消戦略の設定をファイルから読み込む */
int ps_cr_read(const char *filename);

/* 競合解消戦略の記述からコメントや余分なスペースを除去する */
char *ps_cr_trim(char *string);

/* 競合解消戦略を追加する（設定ファイルから読み込む時用） */
int ps_cr_add_strategy_by_id(int id);

/* 確信度を設定する */
void ps_cr_set_confidence(int id, double confidence);

/* 確信度を取得する */
double ps_cr_get_confidence(int id);

/* 確信度に従って競合解消戦略をソートする */
void ps_cr_sort(void);

/* 競合解消戦略比較用関数 */
int ps_cr_compare_strategy(const void *p1, const void *p2);

/* 競合解消戦略の数を得る */
int ps_cr_get_strategy_num(void);

/* 競合解消戦略を得る */
const ps_cr_strategy *ps_cr_get_strategies(void);

/* 選択された競合解消戦略の情報を消去する */
void ps_cr_clear_selected_strategy(void);

/* 最後に選択された（ランダム選択以外の）競合解消戦略の情報を消去する */
void ps_cr_clear_last_selected_strategy(void);

/* 競合解消戦略：ルールを順序づけておき、最初に照合したルールを選択する(1) */
int ps_cr_strategy_first(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：ルールを順序づけておき、最後に照合したルールを選択する */
int ps_cr_strategy_last(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：条件が最も厳しい（条件部の述語数が最も多い）ルールを選択する(2) */
int ps_cr_strategy_most_complex(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：条件が最も緩いルールを選択する */
int ps_cr_strategy_least_complex(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：最も過去に使われたルールを選択する */
int ps_cr_strategy_oldest(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：最も最近に使われたルールを選択する(4) */
int ps_cr_strategy_newest(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：選択された回数が最も少ないものを選択する */
int ps_cr_strategy_least_frequent(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：選択された回数が最も多いものを選択する */
int ps_cr_strategy_most_frequent(ps_rule **candidates, int num_candidates);

/* 競合解消戦略：ランダムに1つのルールを選択する */
int ps_cr_strategy_random(ps_rule **candidates, int num_candidates);

/* 競合解消戦略の名称を得る */
const char *ps_cr_get_strategy_name(int strategy_id);

#endif
