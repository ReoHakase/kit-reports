#ifndef _SA_CORE_H_
#define _SA_CORE_H_

#include "../1-week/sa_types.h"
#include "../1-week/sa_main.h"
#include "../e-puck/epuck.h"
#include "../common/ai_agent.h"
#include "../common/ai_course.h"
#include "../common/ai_types.h"
#include "../common/ai_defs.h"

static int _atexit_sa_main_finalize = 0;

int sa_main_initialize(const sa_settings *settings);

ATEXIT_TYPE sa_main_finalize(void);

int sa_main_step(void);

/* e-puckの行動をシミュレートする */
void simulate_epuck_action(Actuator *previous, Actuator *current);

/* ランダムに進行方向を決定 */
int sa_random_direction(void);

#endif
