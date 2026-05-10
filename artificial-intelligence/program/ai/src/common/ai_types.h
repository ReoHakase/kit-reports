#ifndef _AI_TYPES_H_
#define _AI_TYPES_H_

#include "../common/ai_common.h"
#include "../e-puck/ai_proc.h"

/* 進行方向 */
enum _ai_way
{
	ai_way_north,	/* 北（上方向） */
	ai_way_south,	/* 南（下方向） */
	ai_way_east,	/* 東（右方向） */
	ai_way_west,	/* 西（左方向） */
	ai_way_na		/* N/A */
};
typedef enum _ai_way ai_way;

/* 現在の状態 */
struct _ai_state
{
	int energy;	/* 現在のエネルギー */
	int point;	/* 現在の得点 */
	int way;	/* 現在の進行方向(ps_way) */
	int x;	/* 現在位置(x座標) */
	int y;	/* 現在位置(y座標) */
};
typedef struct _ai_state ai_state;

/* 行動 */
enum _ai_action_type {
	ai_action_go_forward,
	ai_action_turn_left,
	ai_action_turn_right,
	ai_action_turn_around,
	ai_action_no_action
};
typedef enum _ai_action_type ps_action_type;

/* コースの種類 */
#define SH_EAST 0
#define SH_WEST 4
#define SH_SOUTH 8
#define SH_NORTH 12
#define SH_FLOOR 16
#define COURSE_MASK ((ai_course_value)0xF)
#define COURSE_DIR_MASK (((COURSE_MASK) << (SH_EAST)) | ((COURSE_MASK) << (SH_WEST)) | ((COURSE_MASK) << (SH_SOUTH)) | ((COURSE_MASK) << (SH_NORTH)))
#define COURSE_EAST(c) (((c) >> (SH_EAST)) & (COURSE_MASK))
#define COURSE_WEST(c) (((c) >> (SH_WEST)) & (COURSE_MASK))
#define COURSE_SOUTH(c) (((c) >> (SH_SOUTH)) & (COURSE_MASK))
#define COURSE_NORTH(c) (((c) >> (SH_NORTH)) & (COURSE_MASK))
#define COURSE_FLOOR(c) (((c) >> (SH_FLOOR)) & (COURSE_MASK))
#define MAKE_COURSE(east, west, south, north, floor) (((east) << (SH_EAST)) | ((west) << (SH_WEST)) | ((south) << (SH_SOUTH)) | ((north) << (SH_NORTH)) | ((floor) << (SH_FLOOR)))
#define IS_EAST_BLANK(c) ((COURSE_EAST(c)) == (ai_course_blank))
#define IS_WEST_BLANK(c) ((COURSE_WEST(c)) == (ai_course_blank))
#define IS_SOUTH_BLANK(c) ((COURSE_SOUTH(c)) == (ai_course_blank))
#define IS_NORTH_BLANK(c) ((COURSE_NORTH(c)) == (ai_course_blank))
#define IS_FLOOR_BLANK(c) ((COURSE_FLOOR(c)) == (ai_course_blank))
#define IS_EAST_WALL(c) ((COURSE_EAST(c)) == (ai_course_wall))
#define IS_WEST_WALL(c) ((COURSE_WEST(c)) == (ai_course_wall))
#define IS_SOUTH_WALL(c) ((COURSE_SOUTH(c)) == (ai_course_wall))
#define IS_NORTH_WALL(c) ((COURSE_NORTH(c)) == (ai_course_wall))
#define IS_FLOOR_WALL(c) ((COURSE_FLOOR(c)) == (ai_course_wall))
#define IS_EAST_MARKER(c) ((!(IS_EAST_BLANK(c))) && (!(IS_EAST_WALL(c))))
#define IS_WEST_MARKER(c) ((!(IS_WEST_BLANK(c))) && (!(IS_WEST_WALL(c))))
#define IS_SOUTH_MARKER(c) ((!(IS_SOUTH_BLANK(c))) && (!(IS_SOUTH_WALL(c))))
#define IS_NORTH_MARKER(c) ((!(IS_NORTH_BLANK(c))) && (!(IS_NORTH_WALL(c))))
#define IS_FLOOR_MARKER(c) ((!(IS_FLOOR_BLANK(c))) && (!(IS_FLOOR_WALL(c))))
#define IS_COURSE_BLANK(c) ((c) == (MAKE_COURSE(ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank)))
#define IS_COURSE_MOVABLE(c) (((c) & (COURSE_DIR_MASK)) == ((MAKE_COURSE(ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank)) & (COURSE_DIR_MASK)))
#define FLOOR_MASK ((COURSE_MASK) << (SH_FLOOR))
#define FLOOR_ELIMINATION_MASK (~(FLOOR_MASK))
#define IS_FRONT_COURSE_BLANK(c) (((c) & (FLOOR_ELIMINATION_MASK)) == ((MAKE_COURSE(ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank)) & (FLOOR_ELIMINATION_MASK)))

enum _ai_course_type
{
	ai_course_blank = 0x0,	/* 何もない */
	ai_course_energy = 0x1,	/* エネルギーのマーカ */
	ai_course_point = 0x2,	/* ポイントのマーカ */
	ai_course_hint_energy_left = 0x3,		/* エネルギーのマーカの方向を示すマーカ（左方向） */
	ai_course_hint_energy_right = 0x4,	/* エネルギーのマーカの方向を示すマーカ（右方向） */
	ai_course_hint_energy_backward = 0x5,	/* エネルギーのマーカの方向を示すマーカ（後方向） */
	ai_course_hint_point_left = 0x6,		/* ポイントのマーカの方向を示すマーカ（左方向） */
	ai_course_hint_point_right = 0x7,		/* ポイントのマーカの方向を示すマーカ（右方向） */
	ai_course_hint_point_backward = 0x8,	/* ポイントのマーカの方向を示すマーカ（後方向） */
	ai_course_wall = 0xF,		/* 壁 */
	ai_course_invalid = -1	/* エラー検出用 */
};
typedef enum _ai_course_type ai_course_type;

typedef int ai_course_value;
/* コースの状態 */
struct _ai_course
{
	ai_course_value type; /* ai_course_type 列挙型の値のいずれか */
	unsigned __int64 last_marker_recognition_time; /* 最後に任意のマーカを認識した時刻（ai_agent 構造体の total_actions の値） */
	unsigned __int64 last_point_recognition_time; /* 最後にポイントマーカを認識した時刻（ai_agent 構造体の total_actions の値） */
};
typedef struct _ai_course ai_course;
#define NOT_RECOGNIZED 0xFFF
#define NOT_RECOGNIZED_ALL ((unsigned __int64)-1)

enum _ai_marker_type
{
	ai_marker_energy,	/* エネルギーマーカ */
	ai_marker_point,	/* ポイントマーカ */
	ai_marker_na		/* N/A */
};
typedef enum _ai_marker_type ai_marker_type;

/* #define INITIAL_ENERGY 6 */		/* 初期エネルギー値 */
/* #define MAX_ENERGY 6 */			/* 最大エネルギー値 */
#define ACTIONS_PER_ENERGY 10	/* エネルギーが1ポイント減るまでに行動できる回数 */
/*#define MAX_ACTION_NUM 100*/		/* 最大行動可能回数 */
#define NUM_HISTORY 5			/* 履歴を残す回数 */
#define MOVABLE_FORWARD 0x1
#define MOVABLE_BACKWARD 0x2
#define MOVABLE_LEFT 0x4
#define MOVABLE_RIGHT 0x8
struct _ai_agent
{
	int energy;	/* 現在のエネルギー */
	int point;	/* 現在の得点 */
	int way;	/* 現在の進行方向(ps_way) */
	int initway;	/* 初期の進行方向 */
	ai_course_value front;	/* 正面にある物 */
	ai_course_value floor;	/* 床にある物 */
	int x;	/* 現在位置(x座標) */
	int y;	/* 現在位置(y座標) */
	int initx;	/* 初期位置(x座標) */
	int inity;	/* 初期位置(y座標) */
	int added_energy;	/* これまでに見たエネルギーマーカの数 */
	ai_course_value prev_course; /* 前に見たマスの種類 */
	ai_marker_type prev_marker;	/* 前に見たマーカの種類 {ps_marker_energy, ps_marker_point, ps_marker_na(まだマーカを見ていない)}*/
	int markers_in_a_row;	/* 連続して同じマーカ(prev_marker)を見た回数 */
	ai_way turn;	/* 曲がった方向 {ps_way_north, ps_way_south, ps_way_east, ps_way_west, ps_way_na(曲がっていない)} */
	ai_way prev_turn;	/* 前に曲がった方向 {ps_way_north, ps_way_south, ps_way_east, ps_way_west, ps_way_na(まだ曲がっていない)} */
	int turns_in_a_row;	/* 連続して同じ方向(prev_turn)に曲がった回数 */
	int actions_after_energy;	/* 前にエネルギーを取得してからの行動回数 */
	int actions_after_point;	/* 前にポイントを取得してからの行動回数 */
	int marker_history[NUM_HISTORY];	/* n回前に見たマーカの種類 {ps_marker_energy, ps_marker_point, ps_marker_na(N/A)} */
	int turn_history[NUM_HISTORY];	/* n回前に曲がった方向 {ps_way_north, ps_way_south, ps_way_east, ps_way_west, ps_way_na(N/A)} */
	int prev_action;	/* 前の行動 */
	int action_history[NUM_HISTORY];	/* n回前の行動 */
	int movable_flags;	/* 進入可能な方向 {MOVABLE_FORWARD, MOVABLE_BACK, MOVABLE_LEFT, MOVABLE_RIGHT} の組み合わせ */
	int total_actions;	/* これまでの行動回数 */
	int is_going_forward; /* （実機で使用）直前の行動が直進であったか */
	int marker_processed; /* （実機で使用）撮影後エネルギー／ポイントが加算されたか */
	int action_count; /* （シミュレータで使用）エネルギーを計算するために使用する行動カウンタ */
	int halted;
	Sensor sensor;
	Actuator actuator;
	Actuator actuator_prev;
};
typedef struct _ai_agent ai_agent;

/* 包摂アーキテクチャ実行用 */
struct _subsumption_state
{
	int survey_state;	/* 第3階層の処理で使用する変数 */
	int p_survey_state;	/* 第3階層の処理で使用する変数 */
	int (*get_direction)(void);	/* 進行方向を得る関数 */
	int aborted;	/* 強制終了されたか */
	int (*exit)(const struct _subsumption_state *state);	/* ループから抜けるかどうかを判断する関数 */
};
typedef struct _subsumption_state subsumption_state;

/* ai_course_get_front 関数で使用 */
struct _ai_course_info
{
	ai_course_value front;	/* 正面のコースの状態 */
	ai_course_value floor;	/* 床の状態 */
};
typedef struct _ai_course_info ai_course_info;

#endif
