#ifndef _AI_PRINT_H_
#define _AI_PRINT_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <stdio.h>
#include <stdarg.h>
#ifndef MINGW
#include <pthread.h>
#endif
#include <windows.h>
#include "ai_defs.h"
#include "ai_types.h"
#include "../3-week/ps_defs.h"
#include "../3-week/ps_types.h"
#include "ai_course.h"
#include "ai_agent.h"
#include "../3-week/ps_workingmemory.h"
#include "../2-week/rl_main.h"
#include "../4-week/bi_core.h"
#include "ai_lib.h"

enum _ai_print_item {
	ai_pri_action_num = 0x1,
	ai_pri_energy = 0x2,
	ai_pri_point = 0x4,
	ai_pri_working_memory = 0x8,
	ai_pri_matched_rules = 0x10,
	ai_pri_matched_user_defined_action_rules = 0x20,
	ai_pri_selected_rule = 0x40,
	ai_pri_cr_strategy = 0x80,
	ai_pri_score = 0x100,
	ai_pri_qvalue = 0x200,
	ai_pri_cr_confidence = 0x400,
	ai_pri_newline = 0x800
};
typedef enum _ai_print_item ai_print_item;

typedef void (*ai_print_message_processing_callback)(const char *, void *);

static int print_enabled = 1;

#define MESSAGE_BUFFER_SIZE 1048576
static char *message_buffer = NULL;
static char *message_buffer_ptr = NULL;
#ifdef MINGW
static CRITICAL_SECTION cs;
#else
static pthread_mutex_t mutex;
#endif
static int mutex_initialized = 0;

/* #define PRINT_OUTPUT_STREAM stderr */

/* 初期化 */
void ai_print_initialize(void);

/* 終了処理 */
void ai_print_finalize(void);

/* 現在の状態を表示する */
void ai_print(int flags);	/* flags : ai_print_item の組み合わせ */

/* 表示の有効／無効を設定する */
void ai_print_enabled(int enabled);

/* 行動回数を表示する */
void ai_print_action_num(void);

/* 残りエネルギーを表示する */
void ai_print_energy(void);

/* 獲得ポイントを表示する */
void ai_print_point(void);

/* ワーキングメモリの内容を表示する */
void ai_print_wm(void);

/* ワーキングメモリの項目を表示する */
void ai_print_wm_item(const ps_memory *memory);

/* マッチしたルールを表示する */
void ai_print_matched_rules(void);

/* マッチしたユーザ定義の行動を含むルールを表示する */
void ai_print_matched_user_defined_action_rules(void);

/* 選択されたルールを表示する */
void ai_print_selected_rule(void);

/* 競合解消戦略を表示する */
void ai_print_conflict_resolution_strategy(void);

/* 競合解消戦略の信頼度を表示する */
void ai_print_conflict_resolution_confidence(void);

/* スコアを表示する */
void ai_print_score(void);

/* Q値表を表示する */
void ai_print_Qvalue(void);

/* 行動を表示する */
void ai_print_action(int action_id);

/* メッセージを表示する */
void ai_printf(const char *format, ...);

/* メッセージを表示する（e-puck関連のソースファイル内の fprintf を ai_printf に置換するために使用） */
void ai_fprintf(FILE *stream, const char *format, ...);

/* エラーメッセージを表示する */
void ai_print_error(const char *format, ...);

/* （e-puck動作前に発生した）致命的なエラーを表示する */
void ai_print_fatal_error(const char *format, ...);

/* メッセージを得る */
#if 0
const char *ai_print_get_message(void);
#else
void ai_print_get_message(ai_print_message_processing_callback callback, void *arg, int clear_message);
#endif

/* メッセージをクリアする */
void ai_print_clear_message(void);

/* （実機で使用）メッセージをコンソールに送る */
void ai_print_flush(void);

/* シミュレータで一括実行をしている際に実験結果を表示するために呼ぶ関数 */
void ai_print_result(void);

#endif
