#ifndef _RL_MAIN_H_
#define _RL_MAIN_H_

#include "rl_core.h"

static int episode;     /* 現在のエピソード */
static int n_episodes;  /* エピソード数 */
static int new_episode; /* 新しいエピソードが始まった直後であるか */

/* メイン関数 */
int rl_main(const rl_settings *settings);

/* １ステップ分の処理 */
int rl_main_step(void);

/* シミュレート ＆ 状態観測 */
int rl_onestep_exec(int action);

/* 現在の状態を得る */
rl_state rl_get_state(void);

#endif
