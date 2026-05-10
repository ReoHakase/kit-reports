#ifndef AI_PROC_H_INCLUDED
#define AI_PROC_H_INCLUDED

#ifndef _CRT_SECURE_NO_DEPRECATE
#define _CRT_SECURE_NO_DEPRECATE
#endif

#include <windows.h>
#include <process.h>
#include <stdlib.h>
#include <stdio.h>
//#include <conio.h>
#include <float.h>
#include <math.h>
#include <time.h>
#include "../common/ai_rnd.h"

// マーカ
/*
#define MK_POINT    0x1020  // 赤-横縞
#define MK_ENERGY   0x2020  // 赤-縦縞
*/
#define MK_LEFT     0x1080  // 青-横縞
#define MK_RIGHT    0x2080  // 青-縦縞
#define MK_BACKWARD 0x4080  // 青-市松
#define MK_OTHERS   0x0000  // それ以外
/* #define MK_POINT           0x4020 */ /* 赤－市松 */
#define MK_POINT           0x2100 /* 黄－縦縞 */
#define MK_POINT_LEFT      0x1040 /* 緑－横縞 */
#define MK_POINT_RIGHT     0x2040 /* 緑－縦縞 */
#define MK_POINT_BACKWARD  0x4040 /* 緑－市松 */
/* #define MK_ENERGY          0x1020 */ /* 赤－横縞 */
#define MK_ENERGY          0x1100 /* 黄－横縞 */
#define MK_ENERGY_LEFT     0x1080 /* 青－横縞 */
#define MK_ENERGY_RIGHT    0x2080 /* 青－縦縞 */
#define MK_ENERGY_BACKWARD 0x4080 /* 青－市松 */

/* 1週目シミュレータ用 */
#define MK_NONE 0x10000 // 何も無い
#define MK_WALL 0x20000 // 壁

// センサ（距離センサとカメラ）
typedef struct Sensor_ {
    int ir[8];
	double log_ir[8];
    int img;
} Sensor;

// アクチュエータ（モータ）
typedef struct Actuator_ {
    int type;   // 行動の種類（定義は後述）
    int val;    // 出力値（速度）
} Actuator;

// アクチュエータのtypeの種類
enum { ACT_CRUISE, ACT_AVOID, ACT_KEEPDIST, ACT_FACEFRONT,
       ACT_TURN_L, ACT_TURN_R, ACT_TURN_B, ACT_STOP };

// LED
enum { LED_OFF, LED_ON };

#endif
