#ifndef _AI_COURSE_H_
#define _AI_COURSE_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ai_common.h"
#include "ai_defs.h"
#include "ai_types.h"
#include "ai_agent.h"
#include "ai_print.h"
#include "../etc/read.h"

static int course_width = 0;
static int course_height = 0;
static ai_course **course = NULL;

/* 任意のマーカの最終認識時刻設定／取得のためのマクロ */
#define SET_LAST_MARKER_RECOGNITION_TIME_NORTH(x, y, time) course[y][x].last_marker_recognition_time = ((course[y][x].last_marker_recognition_time & (unsigned __int64)0xFFFFFFFFFFFFF000) | (unsigned __int64)time)
#define SET_LAST_MARKER_RECOGNITION_TIME_SOUTH(x, y, time) course[y][x].last_marker_recognition_time = ((course[y][x].last_marker_recognition_time & (unsigned __int64)0xFFFFFFFFFF000FFF) | (((unsigned __int64)time) << 12))
#define SET_LAST_MARKER_RECOGNITION_TIME_EAST(x, y, time)  course[y][x].last_marker_recognition_time = ((course[y][x].last_marker_recognition_time & (unsigned __int64)0xFFFFFFF000FFFFFF) | (((unsigned __int64)time) << 24))
#define SET_LAST_MARKER_RECOGNITION_TIME_WEST(x, y, time)  course[y][x].last_marker_recognition_time = ((course[y][x].last_marker_recognition_time & (unsigned __int64)0xFFFF000FFFFFFFFF) | (((unsigned __int64)time) << 36))
#define SET_LAST_MARKER_RECOGNITION_TIME_FLOOR(x, y, time) course[y][x].last_marker_recognition_time = ((course[y][x].last_marker_recognition_time & (unsigned __int64)0xF000FFFFFFFFFFFF) | (((unsigned __int64)time) << 48))
#define GET_LAST_MARKER_RECOGNITION_TIME_NORTH(x, y)   (course[y][x].last_marker_recognition_time & (unsigned __int64)0x0000000000000FFF)
#define GET_LAST_MARKER_RECOGNITION_TIME_SOUTH(x, y) (((course[y][x].last_marker_recognition_time & (unsigned __int64)0x0000000000FFF000)) >> 12)
#define GET_LAST_MARKER_RECOGNITION_TIME_EAST(x, y)  (((course[y][x].last_marker_recognition_time & (unsigned __int64)0x0000000FFF000000)) >> 24)
#define GET_LAST_MARKER_RECOGNITION_TIME_WEST(x, y)  (((course[y][x].last_marker_recognition_time & (unsigned __int64)0x0000FFF000000000)) >> 36)
#define GET_LAST_MARKER_RECOGNITION_TIME_FLOOR(x, y) (((course[y][x].last_marker_recognition_time & (unsigned __int64)0x0FFF000000000000)) >> 48)

/* ポイントマーカの最終認識時刻設定／取得のためのマクロ */
#define SET_LAST_POINT_RECOGNITION_TIME_NORTH(x, y, time) course[y][x].last_point_recognition_time = ((course[y][x].last_point_recognition_time & (unsigned __int64)0xFFFFFFFFFFFFF000) | (unsigned __int64)time)
#define SET_LAST_POINT_RECOGNITION_TIME_SOUTH(x, y, time) course[y][x].last_point_recognition_time = ((course[y][x].last_point_recognition_time & (unsigned __int64)0xFFFFFFFFFF000FFF) | (((unsigned __int64)time) << 12))
#define SET_LAST_POINT_RECOGNITION_TIME_EAST(x, y, time)  course[y][x].last_point_recognition_time = ((course[y][x].last_point_recognition_time & (unsigned __int64)0xFFFFFFF000FFFFFF) | (((unsigned __int64)time) << 24))
#define SET_LAST_POINT_RECOGNITION_TIME_WEST(x, y, time)  course[y][x].last_point_recognition_time = ((course[y][x].last_point_recognition_time & (unsigned __int64)0xFFFF000FFFFFFFFF) | (((unsigned __int64)time) << 36))
#define SET_LAST_POINT_RECOGNITION_TIME_FLOOR(x, y, time) course[y][x].last_point_recognition_time = ((course[y][x].last_point_recognition_time & (unsigned __int64)0xF000FFFFFFFFFFFF) | (((unsigned __int64)time) << 48))
#define GET_LAST_POINT_RECOGNITION_TIME_NORTH(x, y)   (course[y][x].last_point_recognition_time & (unsigned __int64)0x0000000000000FFF)
#define GET_LAST_POINT_RECOGNITION_TIME_SOUTH(x, y) (((course[y][x].last_point_recognition_time & (unsigned __int64)0x0000000000FFF000)) >> 12)
#define GET_LAST_POINT_RECOGNITION_TIME_EAST(x, y)  (((course[y][x].last_point_recognition_time & (unsigned __int64)0x0000000FFF000000)) >> 24)
#define GET_LAST_POINT_RECOGNITION_TIME_WEST(x, y)  (((course[y][x].last_point_recognition_time & (unsigned __int64)0x0000FFF000000000)) >> 36)
#define GET_LAST_POINT_RECOGNITION_TIME_FLOOR(x, y) (((course[y][x].last_point_recognition_time & (unsigned __int64)0x0FFF000000000000)) >> 48)

/*
ポイントマーカから得られる点数の最大値
ポイントマーカから得点した後，n 回目の行動で再び同じポイントマーカを認識した場合，
そのマーカから得られる点数は n 点となる．
但し，得点の上限は MAX_POINT_MARKER_SCORE 点とする．
*/
/* #define MAX_POINT_MARKER_SCORE 10 */

/* 初期化 */
void ai_course_initialize(void);

/* 終了処理 */
void ai_course_finalize(void);

/* コースを読み込む */
int ai_course_read(const char *filename);

/* (設定ファイルの記述から)コースのマスの種類を取得・設定する */
int ai_course_set_course(ai_course *course, char marker, char dir);

/* コースのマスの種類を修正する（マーカがあるマスのマーカが設置されていない方向を壁扱いに）*/
void ai_course_modify_course(ai_course *course);

/* コースのマスの種類を取得する */
int ai_course_get_desc(char marker, char dir);

/* コースの記述からコメントや余分なスペースを除去する */
char *ai_course_trim(char *string);

/* 初期位置を得る */
void ai_course_get_init_pos(int *x, int *y);

/* 進入可能な方向を得る */
int ai_course_get_movable_flags(const ai_agent *state);

/* 正面にあるものを得る */
ai_course_info ai_course_get_front(const ai_agent *state);

/* コースの幅を得る */
int ai_course_get_width(void);

/* コースの高さを得る */
int ai_course_get_height(void);

/* コースを得る */
const ai_course * const *ai_course_get_course(void);

/* 任意のマーカの最終認識時刻を更新する */
void ai_course_update_last_marker_recognition_time(const ai_agent *state);

/* ポイントマーカの最終認識時刻を更新する */
void ai_course_update_last_point_recognition_time(const ai_agent *state);

/* ポイントマーカの得点を得る */
int ai_course_get_point(const ai_agent *state);

/* マーカの最終認識時刻をリセットする */
void ai_course_reset_last_recognition_time(void);

#endif
