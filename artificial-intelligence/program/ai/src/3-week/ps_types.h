#ifndef _PS_TYPES_H_
#define _PS_TYPES_H_

/* 競合解消戦略の種類 */
enum _ps_conflict_resolution_strategy
{
	str_first = 0x01, /* 最初に定義したルールを選択する */
	str_last = 0x02, /* 最後に定義したルールを選択する */
	str_most_complex = 0x04, /* 条件が最も厳しい（条件部の要素が最多の）ルールを選択する */
	str_least_complex = 0x08, /* 条件が最も緩い（条件部の要素が最少の）ルールを選択する */
	str_newest = 0x10, /* 最も最近に使われたルールを選択する */
	str_oldest = 0x20, /* 最も過去に使われたルールを選択する */
	str_least_frequent = 0x40, /* 選択された回数が最も少ないルールを選択する */
	str_most_frequent = 0x80, /* 選択された回数が最も多いルールを選択する */
	str_none = 0x100 /* 内部使用（指定不可） */
};
typedef enum _ps_conflict_resolution_strategy ps_conflict_resolution_strategy;

/* 実験設定 */
struct _ps_settings {
	const char *course_file_name; /* コース記述ファイル名 */
	const char *production_rule_file_name; /* プロダクションルール記述ファイル名 */
	const int *conflict_resolution_strategy; /* 競合解消戦略 */
	int num_conflict_resolution_strategies; /* 競合解消戦略の数 */
	unsigned int seed; /* 乱数のシード値 */
	int always_select_user_defined_action; /* ユーザ定義の行動を常に選択する（競合解消の対象としないようにする）か */
};
typedef struct _ps_settings ps_settings;

/* トークンの種類 */
enum _ps_token_type {
	ps_token_param,	/* 予め定義されたパラメータ */
	ps_token_func,	/* 予め定義されたパラメータ */
	ps_token_const,	/* 予め定義された定数 */
	ps_token_operator,	/* 予め定義された演算子 */
	ps_token_action,	/* 予め定義された行動 */
	ps_token_user,		/* ユーザ定義のトークン */
	ps_token_number,	/* 整数値 */
	ps_token_undefined	/* 未定義のトークン */
};
typedef enum _ps_token_type ps_token_type;

#define TOKEN_NOT_FOUND -1

/* 条件部に含まれる演算子 */
enum _ps_operator {
	ps_op_and,	/* 論理積（∧） */
	ps_op_or,	/* 論理和（∨） */
	ps_op_eq,	/* 等しい（＝） */
	ps_op_ne,	/* 等しくない（≠） */
	ps_op_lt,	/* より小さい（＜） */
	ps_op_gt,	/* より大きい（＞） */
	ps_op_plus,	/* 加算（＋） */
	ps_op_minus,	/* 減算（－） */
	ps_op_mul,	/* 積算（×） */
	ps_op_div,	/* 除算（÷） */
	ps_op_invalid	/* 無効な演算子（エラー検出用） */
};
typedef enum _ps_operator ps_operator;

struct _ps_node {
	ps_token_type type;	/* タイプ (ps_token_param, ps_token_user, ps_token_number, ps_token_operator のいずれか） */
	union
	{
		int id;			/* ID番号（ps_token_param/ps_token_userの場合） */
		int number;		/* 値（ps_token_numberの場合） */
		ps_operator op;	/* 演算子（ps_token_operatorの場合） */
	} value;
};
typedef struct _ps_node ps_node;

/* プロダクションルールの条件部を表す木構造（二分木） */
struct _ps_tree {
	ps_node node;				/* ノードの内容（演算子orパラメータ） */
	struct _ps_tree *left;	/* 左側の子 */
	struct _ps_tree *right;	/* 右側の子 */
};
typedef struct _ps_tree ps_tree;

/* 行動 */
struct _ps_action {
	ps_token_type type;	/* タイプ（ps_token_action または ps_token_user） */
	int id;	/* ID番号 */
};
typedef struct _ps_action ps_action;

/* プロダクションルール */
struct _ps_rule
{
	int id;	/* ルールの番号（ルール集合中でのこのルールは何番目のルールかを表す） */
	ps_tree *condition;	/* 条件部 */
	ps_action action;	/* 行動部 */
	int last_selected_time;	/* 最後に選択された時間(AGENT::surv_time) */
	int num_selected;		/* 選択された回数 */
};
typedef struct _ps_rule ps_rule;

/* 競合解消関数 */
typedef int (*ps_cr_strategy_func)(ps_rule **, int);

/* 競合解消戦略 */
struct _ps_cr_strategy
{
	int id;
	ps_cr_strategy_func func;
	double confidence;
};
typedef struct _ps_cr_strategy ps_cr_strategy;

/* ワーキングメモリの項目 */
typedef int (*ps_memory_func)(void);
struct _ps_memory
{
	ps_token_type type;	/* タイプ */
	int id;	/* ID番号 */
	union
	{
		int value;	/* 値 */
		const int *p_value;	/* 値を格納している変数へのポインタ */
		ps_memory_func func;	/* 値を得るための関数へのポインタ */
	}value;
};
typedef struct _ps_memory ps_memory;

#define WM_ITEM_NOT_FOUND -1

#endif
