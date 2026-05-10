/*
*   energy.c - epuckエネルギー関係 for 人工知能実験
*/

#include "energy.h"
#include "../etc/output.h"

/* #define MAX_ENERGY 6 */

static DWORD last_flipped_;
static DWORD first_flipped_;
static int energy_;

// エネルギーを使い切った直後の処理
static void emptyEnergy(void)
{
	fprintf(stderr, "Energy has been exhausted.\n");
	last_flipped_  = timeGetTime();
}

/* 開始処理 */
void epuck_energyStart(void)
{
	int i;

	for (i = 1; i <= _MAX_ENERGY_; i++) {
	    if (i > 3)
		epuck_LED(i+1, 1);
	    else
		epuck_LED(i, 1);
		_sleep_(30);
	}

	timeBeginPeriod(1);
	last_flipped_  = timeGetTime();
	first_flipped_ = timeGetTime();

	energy_ = _MAX_ENERGY_;
}


/* 終了処理 */
unsigned long epuck_energyEnd(void)
{
	int i;

	for (i = 0; i <= _MAX_ENERGY_+1; i++) {
		epuck_LED(i, 0);
		_sleep_(30);
	}
	timeEndPeriod(1);
	return (unsigned long)(last_flipped_ - first_flipped_);
}


/* エネルギーの残量を再計算する */
int epuck_energyUpdate(void)
{
	DWORD dw = timeGetTime();
	DWORD lapse_time = dw - last_flipped_;
	int point = lapse_time / ENERGY_UNIT;

	if (!first_flipped_ || !energy_)  return 0;

	if (point) {
		while (point--) {
			if (!energy_) {
				emptyEnergy();
				return 0;
			}
			if (energy_ > 3)
			    epuck_LED(energy_+1, 0);
			else
			    epuck_LED(energy_, 0);
			energy_--;
		}
		last_flipped_ = dw;
	}

	return energy_;
}


/* エネルギーを供給する */
int epuck_energySupply(unsigned int point)
{
	while (point--) {
		if (energy_ >= _MAX_ENERGY_) {
			energy_ = _MAX_ENERGY_;
			break;
		}
		energy_++;
		if (energy_ > 3)
		    epuck_LED(energy_+1, 1);
		else
		    epuck_LED(energy_, 1);
	}

	return energy_;
}


/* エネルギーを消費する */
int epuck_energyConsume(unsigned int point)
{
	while (point--) {
		if (!energy_) {
			emptyEnergy();
			return 0;
		}
		if (energy_ > 3)
		    epuck_LED(energy_+1, 0);
		else
		    epuck_LED(energy_, 0);
		energy_--;
	}

	return energy_;
}


/* 活動時間を返す */
unsigned long epuck_energyLapsetime(void)
{
	DWORD dw = timeGetTime();
	return (unsigned long)(dw - first_flipped_);
}
