#ifndef _BI_MAIN_H_
#define _BI_MAIN_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <stdio.h>
#include <math.h>
#include "bi_types.h"
#include "bi_core.h"

/* ベイズ推定 メイン関数 */
int bi_main(const bi_settings *settings);

/* １ステップ分の処理 */
int bi_main_step(void);

#endif
