/*
 *  energy.h - epuckエネルギー関係 for 人工知能実験
 *
 *  時間経過に伴ってエネルギーを減らしていく．エネルギーはLEDで表現し，
 *  すべてのLEDが消えたら終了．活動時間を評価点とする．
 */

#include <windows.h>
#include <stdio.h>
#include "control.h"
#include "../common/ai_types.h"
#include "../etc/sleep.h"

//#pragma comment(lib, "winmm.lib")

#ifndef ENERGY_H_INCLUDED
#define ENERGY_H_INCLUDED

#define ENERGY_UNIT  20000  // LEDを一つ分の消費する経過時間（ミリ秒）

// エネルギーの計算を開始する
void epuck_energyStart(void);

// エネルギーの計算を終了する
unsigned long epuck_energyEnd(void);

// エネルギーの残量を再計算する（返り値はエネルギー残量）
int epuck_energyUpdate(void);

// エネルギーを供給する（pointは補充するエネルギー量，返り値はエネルギー残量）
int epuck_energySupply(unsigned int point);

// エネルギーを消費する（pointは消費するエネルギー量，返り値はエネルギー残量）
int epuck_energyConsume(unsigned int point);

// 活動時間を返す
unsigned long epuck_energyLapsetime(void);

#endif
