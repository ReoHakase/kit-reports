#ifndef _SA_MAIN_H_
#define _SA_MAIN_H_

#ifndef _CRT_SECURE_NO_DEPRECATE
#define _CRT_SECURE_NO_DEPRECATE
#endif

#include "../1-week/sa_core.h"
#include "../e-puck/ai_proc.h"
#include "../e-puck/epuck.h"
#include "../common/ai_common.h"
#include "../common/ai_agent.h"

/* 包摂アーキテクチャメイン関数 */
int sa_main(const sa_settings *settings);

/* 包摂アーキテクチャに従って行動する */
int sa_main_step(subsumption_state *state);

/* 包摂アーキテクチャに従って行動する（シミュレータ用） */
int sa_act_simulator(void);

/* 包摂アーキテクチャに従って行動する（実機用・今年度は不使用） */
int sa_act_epuck(subsumption_state *state);

/* 包摂アーキテクチャに従って行動する */
int sa_act(subsumption_state *state);

/* 進行方向を得る */
int sa_get_direction(void);

/* ループから抜けるかどうかを判断する */
int sa_exit(const subsumption_state *state);

#endif
