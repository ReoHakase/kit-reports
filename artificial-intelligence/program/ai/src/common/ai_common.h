#ifndef AI_COMMON_H_INCLUDED
#define AI_COMMON_H_INCLUDED

#ifndef _CRT_SECURE_NO_DEPRECATE
#define _CRT_SECURE_NO_DEPRECATE
#endif

#include <windows.h>
/* #include <WinDef.h> */
#include <process.h>
#include <stdlib.h>
#include <stdio.h>
/* #include <conio.h> */
#include <float.h>
#include <math.h>
#include <time.h>
/* #pragma comment(lib,"winmm.lib") */
#include "ai_rnd.h"

#ifndef TYPEDEF_BYTE
typedef unsigned char BYTE;
#define TYPEDEF_BYTE
#endif

/*** 設定関係 */
int using_EPUCK(void);
#define _USE_EPUCK_ using_EPUCK()
int using_SIMULATOR(void);
#define _USE_SIMULATOR_ using_SIMULATOR()

int def_COM_PORT(void);
#define _COM_PORT_ def_COM_PORT()

int def_WEEK(void);
#define _WEEK_ def_WEEK()

const char *def_COURSE_FILE(void);
#define _COURSE_FILE_ def_COURSE_FILE()

int def_YV(void);
#define _YV_ def_YV()
//int def_GV(void);
//#define _GV_ def_GV()
int def_BV(void);
#define _BV_ def_BV()
int def_PV(void);
#define _PV_ def_PV()

int def_N_COLOR_PIXELS(void);
#define _N_COLOR_PIXELS_ def_N_COLOR_PIXELS()

int def_HUE_TH(void);
#define _HUE_TH_ def_HUE_TH()

int def_VARIANCE_TH(void);
#define _VARIANCE_TH_ def_VARIANCE_TH()

int def_BASE_SPEED(void);
#define _BASE_SPEED_ def_BASE_SPEED()
int def_TURN_SPEED(void);
#define _TURN_SPEED_ def_TURN_SPEED()
int def_SLOW_SPEED(void);
#define _SLOW_SPEED_ def_SLOW_SPEED()

double def_AVOID_TH(void);
#define _AVOID_TH_ def_AVOID_TH()
double def_SURVEY_TH(void);
#define _SURVEY_TH_ def_SURVEY_TH()

int def_TURN_L_DEGREE(void);
#define _TURN_L_DEGREE_ def_TURN_L_DEGREE()

int def_TURN_R_DEGREE(void);
#define _TURN_R_DEGREE_ def_TURN_R_DEGREE()

int def_TURN_B_DEGREE(void);
#define _TURN_B_DEGREE_ def_TURN_B_DEGREE()

double def_STEPS_PER_DEGREE(void);
#define _STEPS_PER_DEGREE_ def_STEPS_PER_DEGREE()

double def_AVOID_STRENGTH(void);
#define _AVOID_STRENGTH_ def_AVOID_STRENGTH()

int def_RL_NUM_EPISODES(void);
#define _RL_NUM_EPISODES_ def_RL_NUM_EPISODES()
int def_RL_NUM_STATES(void);
#define _RL_NUM_STATES_ def_RL_NUM_STATES()
int def_RL_NUM_ACTIONS(void);
#define _RL_NUM_ACTIONS_ def_RL_NUM_ACTIONS()

double def_RL_ALPHA(void);
#define _RL_ALPHA_ def_RL_ALPHA()
double def_RL_GAMMA(void);
#define _RL_GAMMA_ def_RL_GAMMA()

int def_RL_UPDATE_QVALUES(void);
#define _RL_UPDATE_QVALUES_ def_RL_UPDATE_QVALUES()
int def_RL_SAVE_QVALUES_FOR_EACH_EPISODE(void);
#define _RL_SAVE_QVALUES_FOR_EACH_EPISODE_ def_RL_SAVE_QVALUES_FOR_EACH_EPISODE()
const char *def_RL_QVALUES_FILE_NAME(void);
#define _RL_QVALUES_FILE_NAME_ def_RL_QVALUES_FILE_NAME()
int def_RL_LOAD_QVALUES(void);
#define _RL_LOAD_QVALUES_ def_RL_LOAD_QVALUES()

unsigned int def_RL_SEED(void);
#define _RL_SEED_ def_RL_SEED()

double def_RL_TAU(void);
#define _RL_TAU_ def_RL_TAU()

const char *def_PS_RULE_BASE_FILE(void);
#define _PS_RULE_BASE_FILE_  def_PS_RULE_BASE_FILE()

int def_PS_CONFLICT_RESOLUTION_STRATEGY(void);
#define _PS_CONFLICT_RESOLUTION_STRATEGY_ def_PS_CONFLICT_RESOLUTION_STRATEGY()

unsigned int def_PS_SEED(void);
#define _PS_SEED_ def_PS_SEED()

const char *def_BI_RULE_BASE_FILE(void);
#define _BI_RULE_BASE_FILE_ def_BI_RULE_BASE_FILE()

const int *def_BI_CONFLICT_RESOLUTION_STRATEGY(void);
#define _BI_CONFLICT_RESOLUTION_STRATEGY_ def_BI_CONFLICT_RESOLUTION_STRATEGY()
int def_BI_NUM_COMFLICT_RESOLUTION_STRATEGY(void);
#define _BI_NUM_CONFLICT_RESOLUTION_STRATEGY_ def_BI_NUM_COMFLICT_RESOLUTION_STRATEGY()

const int *def_BI_ALPHA(void);
#define _BI_ALPHA_ def_BI_ALPHA()
const int *def_BI_BETA(void);
#define _BI_BETA_ def_BI_BETA()

const char *def_BI_CRITERION(void);
#define _BI_CRITERION_ def_BI_CRITERION()

double def_BI_EPSILON(void);
#define _BI_EPSILON_ def_BI_EPSILON()

const char *def_BI_CERTAINTY_FILE_NAME(void);
#define _BI_CERTAINTY_FILE_NAME_ def_BI_CERTAINTY_FILE_NAME()

unsigned int def_BI_SEED(void);
#define _BI_SEED_ def_BI_SEED()

int using_PRINT_PROX_SENSOR_VALUES(void);
#define _PRINT_PROX_SENSOR_VALUES_ using_PRINT_PROX_SENSOR_VALUES()
int using_PRINT_AGENT_ACTIONS(void);
#define _PRINT_AGENT_ACTIONS_ using_PRINT_AGENT_ACTIONS()

int def_MAX_ENERGY(void);
#define _MAX_ENERGY_ def_MAX_ENERGY()

int def_INITIAL_ENERGY(void);
#define _INITIAL_ENERGY_ def_INITIAL_ENERGY()

int def_MAX_ACTION_NUM(void);
#define _MAX_ACTION_NUM_ def_MAX_ACTION_NUM()

int def_MAX_POINT_MARKER_SCORE(void);
#define _MAX_POINT_MARKER_SCORE_ def_MAX_POINT_MARKER_SCORE()

int def_LOG_RESULT_ONLY(void);
#define _LOG_RESULT_ONLY_ def_LOG_RESULT_ONLY()

/*** 共通 ***/

// マーカーの名称
#define MK_RED_C  0x4020
#define MK_BLUE_H 0x1080
#define MK_BLUE_V 0x2080
#define MK_BLUE_C 0x4080
#define MK_GREEN_H 0x1040
#define MK_GREEN_V 0x2040
#define MK_GREEN_C 0x2080

/*** １週目：包摂アーキテクチャ ***/

// 速度
/*
#ifndef BASE_SPEED
#define BASE_SPEED  300     // 直進の最高速度
#endif
#ifndef TURN_SPEED
#define TURN_SPEED  250     // 方向転換時の回転速度
#endif
#ifndef SLOW_SPEED
#define SLOW_SPEED  80     // センサ値を調べながらの移動・回転速度
#endif

// 閾値（距離センサ値は距離とは非線形）
#ifndef AVOID_TH
#define AVOID_TH    4.5     // 衝突を回避するときの壁からのLOG距離（5.0cm）
#endif
#ifndef SURVEY_TH
#define SURVEY_TH   6.0     // 調査を始める時の壁からのLOG距離（1.5cm）
#endif
*/
#ifndef CAP_DIST
#define CAP_DIST   1000     // 撮影するときの壁からの距離（1.5cm）
#endif


// センサ名称（epuckを上方から見た時の位置）
enum { FR, DFR, R, BR, BL, L, DFL, FL };

// モータやLEDへの出力
struct output_state {
    int action;      // 行動の種類（定義は後述）
    int option;      // 行動のオプション
    int value;       // 出力値（速度）
};

// 各階層（モジュール）の状態を保持する構造体
struct module_state {
    int state;                  // モジュールの状態
    struct output_state motor;  // モータ出力モード
    struct output_state led;    // LED出力モード
};

// 行動の種類
/* enum { ACT_CRUISE, ACT_AVOID, ACT_TURN, ACT_KEEPDIST, ACT_FACEFRONT }; // モータ */
enum { ACT_LED_OFF, ACT_LED_ON, ACT_LED_TOGGLE }; // LED


/*** ２週目：強化学習 ***/

// 状態（学習対象ではない状態は負の値，0～2は行動と対応）
/*
static enum { RL_LEFT, RL_RIGHT, RL_REVERSE,
	      RL_POINT = -1, RL_WALL = -2, RL_PLAIN = -3, RL_TIMEOUT = -4,
	      RL_ERROR = -INT_MAX };
*/


/*** 設定ファイル関連 ***/

#define mean "mean"
#define mode "mode"

#define first 1
#define last 2
#define most_complex 3
#define least_complex 4
#define newest 5
#define oldest 6
#define least_frequent 7
#define most_frequent 8
#define _random_ 9 /* 内部使用 */

/* 課題用 */

/* ここに適切な式を記述せよ */
#define PUT_CORRECT_EXPRESSION_HERE (0)

/* ここに適切なファイル名を記述せよ */
#define PUT_FILE_NAME_HERE (NULL)

#endif
