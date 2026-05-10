/*
 *   control.h - epuck制御関係 for 人工知能実験
 */

#include <stdio.h>
#include <math.h>
#include "comm.h"
#include "../etc/sleep.h"

#ifndef CONTROL_H_INCLUDED
#define CONTROL_H_INCLUDED

/* 定数 */
#define IMG_W         40   // 画像サイズ（BTcom.cのデフォルト値）
#define IMG_H         40
#define IMG_BYTES     3200 // IMG_W * IMG_H * 2
//#define QUARTER_STEP  320  // 90度回転するステップ数
#define WALL_TH       100  // 壁に近いとみなすセンサ値
#define TIME_LIMIT     10  // 処理を無効とする制限時間（ループ回数）

/* 移動・回転 */

// 前進／後進／停止（正／負／ゼロ）
int epuck_move(const int speed);

// 特定のステップだけ前進／後進（正／負）
int epuck_moveNsteps(const int speed, const int n_step);

// 前方センサの和が特定の値になるまで前進／後進（正／負）
int epuck_moveUntil(const int speed, const int sensor_val);

// 停止して，左／右に回転（正／負）
int epuck_turn(const int speed);

// 停止して，特定の角度だけ左／右に回転（正／負，角度はおおよその値）
int epuck_turnNdegrees(const int speed, const int n_degree);

// 停止して，特定のステップ数だけ左／右に回転（正／負，320ステップで約90度）
int epuck_turnNsteps(const int speed, const int n_step);

// 停止して，障害物に対して正面を向く（速度の符号は無効）
int epuck_faceFront(int speed);

// 停止して，障害物に対して真横を向く（左／右：正／負）
int epuck_turnSideways(const int speed);

// 移動しながら左／右に旋回（正／負，相対速度で旋回度合を指定）
int epuck_curve(const int adj_value);


/* LEDの設定 */

// 引数で与えた場所のLEDを設定（opt⇒0:オフ，1:オン，2:反転）
void epuck_LED(const int led_num, const int opt);

// 本体内部の緑のLEDを設定（opt⇒0:オフ，1:オン，2:反転）
void epuck_bodyLED(const int opt);

// 本体前方の赤のLEDを設定（opt⇒0:オフ，1:オン，2:反転）
void epuck_frontLED(const int opt);


/* センサ値の取得 */

// epuckのリセット
void epuck_reset(void);

// 画像データの取得
int epuck_getImage(BYTE *buf);

// 近接センサー値の取得
int epuck_getProxSensor(int *data);

// 近接センサー値の取得（n_times回計測した平均を返す）
int epuck_getProxSensorAve(int *data, int n_times);

// 速度の取得
int epuck_getSpeed(int *l_speed, int *r_speed);

#endif
