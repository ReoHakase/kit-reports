#ifndef _AI_MAIN_H_
#define _AI_MAIN_H_

#ifdef MINGW
#include <windows.h>
#else
#include <pthread.h>
#endif
#include "../common/ai_lib.h"
#include "../common/ai_course.h"
#include "../common/ai_common.h"
#include "../e-puck_sample/epuck_sample.h"
#include "../1-week/sa_main.h"
#include "../2-week/rl_main.h"
#include "../3-week/ps_main.h"
#include "../4-week/bi_main.h"
#include "../etc/systime.h"
#include "../etc/sleep.h"
#include "../etc/rand.h"

static int _atexit_ai_finalize = 0;

static int is_aborted = 0;

enum epuck_main_state {
	ems_init,
	ems_thread_created,
	ems_thread_terminated
};

static enum epuck_main_state emstate;
static double prev_time = 0;

#define isaborted libai_console_aborted

/* メインプログラム */
int ai_main(void);

/* 別スレッド用関数 */
#ifdef MINGW
DWORD WINAPI ai_main_epuck_thread_proc(LPVOID arg);
#else
void *ai_main_epuck_thread_proc(void *arg);
#endif

/* 別スレッドのメインプログラム */
void ai_main_epuck_main(void);

/* コンソールウィンドウ上でキー操作が行われた時に呼び出される関数 */
void ai_main_epuck_keydown_callback(int key);

/* 経過時間を取得 */
double ai_main_epuck_get_time_elapsed(void);

/* 時間を更新 */
void ai_main_epuck_update_time(void);

/* 初期化 */
void ai_initialize(void);

/* 終了処理 */
ATEXIT_TYPE ai_finalize(void);

/* コースファイル名を取得 */
const char *ai_get_course_file_name(const char *fn);

/* ルールベースファイル名を取得 */
const char *ai_get_production_rule_file_name(const char *fn);

/* sa_settings の共通設定 */
void ai_common_settings_sa(sa_settings *settings);

/* rl_settings の共通設定 */
void ai_common_settings_rl(rl_settings *settings);

/* ps_settings の共通設定 */
void ai_common_settings_ps(ps_settings *settings);

/* bi_settings の共通設定 */
void ai_common_settings_bi(bi_settings *settings);

#endif
