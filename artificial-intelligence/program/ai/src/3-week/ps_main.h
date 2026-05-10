#ifndef _PS_MAIN_H_
#define _PS_MAIN_H_

#include <stdio.h>
#include <stdlib.h>
//#include <conio.h>
#include <time.h>
#include "ps_token.h"
#include "ps_rule.h"
#include "ps_workingmemory.h"
#include "ps_conflictresolution.h"
#include "../common/ai_course.h"
#include "../common/ai_agent.h"
#include "../common/ai_print.h"
#include "../etc/rand.h"

static int _atexit_ps_main_finalize = 0;

/* メイン関数 */
int ps_main(const ps_settings *settings);

/* １ステップ分の処理 */
int ps_main_step(void);

/* 初期化 */
void ps_main_initialize(const ps_settings *settings);

/* 終了処理 */
ATEXIT_TYPE ps_main_finalize(void);

#endif
