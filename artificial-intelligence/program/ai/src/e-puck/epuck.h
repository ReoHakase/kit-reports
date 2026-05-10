/*
 *  epuck.h - 各週のプログラムからインクルードするためのヘッダファイル for 人工知能実験
 */

#ifndef _EPUCK_H_
#define _EPUCK_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include "../common/ai_common.h"
#include "../common/ai_agent.h"
//#include <conio.h>
#include "comm.h"
#include "control.h"
#include "improc.h"
#include "energy.h"
#include "ai_proc.h"
#include "../etc/sleep.h"

/* 前準備 */
int epuck_prepare(void);

/* 近接センサの値を得る */
int epuck_get_prox_sensor(Sensor *sensor);

/* 行動する */
int epuck_act(Actuator *previous, Actuator *current, Sensor *sensor);

/* エネルギー値の更新 */
int epuck_energy_update(void);

/* スリープ */
void epuck_sleep(int ms);

#endif
