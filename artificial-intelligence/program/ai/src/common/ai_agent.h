#ifndef _AI_AGENT_H_
#define _AI_AGENT_H_

#include "ai_types.h"
#include "../3-week/ps_types.h"
#include "../2-week/rl_types.h"
#include "ai_course.h"
#include "../common/ai_common.h"
#include "../1-week/sa_main.h"
#include "ai_main.h"

#define ABORTED -1

static ai_agent state;
static subsumption_state s_state;
static int prev_rand = 0;

/* 初期化 */
void ai_agent_initialize(void);

/* 終了処理 */
void ai_agent_finalize(void);

/* e-puck の状態の初期化 */
void ai_agent_initialize_state(void);

/* 現在の状態を取得 */
ai_agent *ai_agent_get_state(void);

/* アクションを実行 */
void ai_agent_act(ps_action action);

/* 転向 */
void ai_agent_turn(int action);

/* 壁に（シミュレータの場合は壁か床のマーカに）当たるまで直進 */
void ai_agent_move_forward(int init);

/* １ステップ分直進（シミュレータ用） */
void ai_agent_sa_move_forward(void);

/* 左折（シミュレータ用） */
void ai_agent_sa_turn_left(void);

/* 右折（シミュレータ用） */
void ai_agent_sa_turn_right(void);

/* Uターン（シミュレータ用） */
void ai_agent_sa_turn_around(void);

/* センサの状態を更新 */
int ai_agent_sa_recognize_marker(void);

/* 前進できるか（シミュレータ用） */
int ai_agent_can_move_forward(void);

/* 左方向に移動できるか（シミュレータ用） */
int ai_agent_can_move_left(void);

/* 右方向に移動できるか（シミュレータ用） */
int ai_agent_can_move_right(void);

/* 後方向に移動できるか（シミュレータ用） */
int ai_agent_can_move_backward(void);

/* 壁に（シミュレータの場合は壁か床のマーカに）当たるまで直進（強化学習用） */
void ai_agent_rl_move_forward(void);

/* sa_act 関数でループから抜けるかどうかを判断する（ai_agent_go_forward 関数用） */
int ai_agent_go_forward_subsumption_exit(const subsumption_state *state);

/* 直進 */
void ai_agent_go_forward(void);

/* 撮影とマーカの認識を行う */
void ai_agent_recognize_marker(void);

/* 撮影とマーカの認識を行う（包摂アーキテクチャでの処理） */
void ai_agent_recognize_marker_s(void);

/* sa_act 関数でループから抜けるかどうかを判断する（ai_agent_recognize_marker 関数用） */
int ai_agent_recognize_marker_subsumption_exit(const subsumption_state *state);

/* sa_act 関数で進行方向を得る際に左に曲がるよう指示する */
int ai_agent_subsumption_get_direction_left(void);

/* sa_act 関数で進行方向を得る際に右に曲がるよう指示する */
int ai_agent_subsumption_get_direction_right(void);

/* sa_act 関数で進行方向を得る際に180ﾟ回転するよう指示する */
int ai_agent_subsumption_get_direction_backward(void);

/* sa_act 関数でループから抜けるかどうかを判断する（ai_agent_turn 関数用） */
int ai_agent_turn_subsumption_exit(const subsumption_state *state);

/* 方向転換（実機用）*/
void ai_agent_turn_epuck(int (*get_direction)(void));

/* 左折 */
void ai_agent_turn_left(void);

/* 右折 */
void ai_agent_turn_right(void);

/* Uターン */
void ai_agent_turn_around(void);

/* 停止 */
void ai_agent_halt(void);

/* 強制停止 */
void ai_agent_abort(void);

/* 状態を更新 */
void ai_agent_update(void);

/* ポイントを付与（1週目シミュレータ用） */
void ai_agent_sa_add_point(void);

/* エネルギーを補充（1週目シミュレータ用） */
void ai_agent_sa_add_energy(void);

/* 状態を更新（1週目シミュレータ用） */
void ai_agent_sa_update(void);

/* 停止したか */
int ai_agent_is_halted(void);

/* 強制停止されたか */
int ai_agent_is_aborted(void);

/* エネルギー切れか */
int ai_agent_is_out_of_energy(void);

/* 行動可能回数が尽きたか */
int ai_agent_is_exhausted(void);

/* スコアを取得 */
int ai_agent_evaluate(void);

/* 正面に何もないか */
int ai_agent_is_front_blank(void);

/* 正面が壁か */
int ai_agent_is_front_wall(void);

/* 正面がエネルギーマーカか */
int ai_agent_is_front_energy(void);

/* 正面がエネルギーマーカが左にあることを示すマーカか */
int ai_agent_is_front_energy_hint_left(void);

/* 正面がエネルギーマーカが右にあることを示すマーカか */
int ai_agent_is_front_energy_hint_right(void);

/* 正面がエネルギーマーカが後ろにあることを示すマーカか */
int ai_agent_is_front_energy_hint_backward(void);

/* 正面がポイントマーカか */
int ai_agent_is_front_point(void);

/* 正面がポイントマーカが左にあることを示すマーカか */
int ai_agent_is_front_point_hint_left(void);

/* 正面がポイントマーカが右にあることを示すマーカか */
int ai_agent_is_front_point_hint_right(void);

/* 正面がポイントマーカが後ろにあることを示すマーカか */
int ai_agent_is_front_point_hint_backward(void);

/* 現在の進行方向は北方向か */
int ai_agent_is_way_north(void);

/* 現在の進行方向は南方向か */
int ai_agent_is_way_south(void);

/* 現在の進行方向は東方向か */
int ai_agent_is_way_east(void);

/* 現在の進行方向は西方向か */
int ai_agent_is_way_west(void);

/* 正面に進入可能か */
int ai_agent_is_forward_empty(void);

/* 後ろに進入可能か */
int ai_agent_is_backward_empty(void);

/* 左側に進入可能か */
int ai_agent_is_left_empty(void);

/* 右側に進入可能か */
int ai_agent_is_right_empty(void);

/* 正面（シミュレータの場合は正面または床）にあるものを取得：強化学習で使用 */
int ai_agent_rl_find(void);

/* 初期位置に戻す */
void ai_agent_set_init_pos(void);

/* （実機用）ポイントを加算する */
void ai_agent_add_point(void);

/* （実機用）エネルギーを加算する */
void ai_agent_add_energy(void);

/* （実機用）マーカを認識する */
#define recognize_marker ai_agent_recognize_marker2
int ai_agent_recognize_marker2(void);

/* （包摂アーキテクチャ制御用）進行方向を得るためのデフォルトの関数 */
int ai_subsumption_default_get_direction(void);

/* （包摂アーキテクチャ用）ループから抜けるかどうかを判断するためのデフォルトの関数 */
int ai_subsumption_default_exit(const subsumption_state *state);

/* （プロダクションルールの rand 用）乱数を返す関数（※この関数はエージェントの動作とは関係ない） */
int ai_agent_rand(void);

/* （プロダクションルールの _rand 用）前回生成された乱数を返す関数（※この関数はエージェントの動作とは関係ない） */
int ai_agent_prev_rand(void);

#endif
