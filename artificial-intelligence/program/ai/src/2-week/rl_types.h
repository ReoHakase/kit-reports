#ifndef _RL_TYPES_H_
#define _RL_TYPES_H_

#include "../e-puck/ai_proc.h"

/* 実験の設定 */
struct _rl_settings {
	const char *course_file_name; /* コース記述ファイル名 */
	int n_episodes; /* エピソード数 */
	double alpha; /* 学習率 */
	double gamma; /* 割引率 */
	double tau; /* ソフトマックス法（ボルツマン選択）の温度 */
	unsigned int seed; /* 乱数のシード値 */
};
typedef struct _rl_settings rl_settings;

/* 状態（方向指示マーカは0以上の値，それ以外は負の値とする） */
enum _rl_state {
	rl_state_left = 0, /* 方向指示マーカ（左）を発見 */
	rl_state_right = 1, /* 方向指示マーカ（右）を発見 */
	rl_state_backward = 2, /* 方向指示マーカ（後）を発見 */
	rl_state_energy_or_point = -1, /* エネルギーマーカまたはポイントマーカを発見 */
	rl_state_wall = -2 /* 壁を発見 */
};
typedef enum _rl_state rl_state;

#endif
