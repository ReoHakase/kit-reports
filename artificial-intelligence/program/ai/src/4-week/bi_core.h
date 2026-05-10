#ifndef _BI_CORE_H_
#define _BI_CORE_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include "bi_types.h"
#include "../3-week/ps_main.h"
#include "../3-week/ps_conflictresolution.h"
#include "../common/ai_agent.h"
#include "../etc/rand.h"

static int *n_success = NULL;
static int *n_failure = NULL;
static int *actual_id = NULL;
static const int *alpha = NULL;
static const int *beta = NULL;
static double eps;
static bi_cf_update_criterion criterion;
static int _atexit_bi_main_finalize = 0;
static char bi_file_open_mode[2] = {0, 0};
static int do_not_write_confidence_on_default_strategy = 1; /* 競合解消戦略で競合が解消できずランダムにルールを選択する（デフォルトの）方法が使われた場合は信頼度のファイルを更新しないようにするか */
static int last_strategy = -1; /* 最後に使用された競合解消戦略 */

/* パラメータを設定する */
void bi_set_param(const bi_settings *settings);

/* ベータ分布の確率密度関数の値を得る（step刻みで0～1の範囲） */
void bi_beta(int a, int b, double *beta, int n_beta);

/* ベータ分布の確率密度関数の値をCSV形式でファイルに出力する */
void bi_write_beta(const char *filename, int a, int b);

/* 信頼度の値をCSV形式でファイルに出力する */
void bi_output_cf(const char *filename, const char *output_mode);

/* 信頼度の値をCSV形式でファイルに出力する */
void bi_write_cf(const char *filename);

/* 戦略の成功／失敗のカウンタを初期化する */
void bi_initialize_counter(void);

/* 戦略の成功／失敗のカウンタを破棄する */
void bi_finalize_counter(void);

/* 戦略が成功したか失敗したかを知らせる */
int bi_cf_get_strategy_result(int *strategy_id, int *success_failure);

/* 戦略の確信度を変更する */
void bi_cf_set_strategy_cf(int strategy_id, double certainty_factor);

/* 戦略の確信度を取得する */
double bi_cf_get_strategy_cf(int strategy_id);

/* 戦略の成功カウンタを1増やす */
void bi_increment_success_counter(int strategy_id);

/* 戦略の失敗カウンタを1増やす */
void bi_increment_failure_counter(int strategy_id);

/* 戦略の成功カウンタの値を得る */
int bi_get_success_counter(int strategy_id);

/* 戦略の失敗カウンタの値を得る */
int bi_get_failure_counter(int strategy_id);

/* 実際のIDを得る */
const int *bi_get_actual_id(void);

/* 行動する */
void bi_agent_act(ps_action action);

/* 信頼度更新基準を得る */
bi_cf_update_criterion bi_get_criterion(void);

/* ベータ分布のαの値を得る */
double bi_get_alpha(int strategy_id);

/* ベータ分布のβの値を得る */
double bi_get_beta(int strategy_id);

/* ε-greedy 法のεの値を得る */
double bi_get_epsilon(void);

/* 初期化 */
void bi_main_initialize(const bi_settings *settings);

/* 終了処理 */
ATEXIT_TYPE bi_main_finalize(void);

#endif
