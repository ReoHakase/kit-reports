#ifndef _BI_TYPES_H_
#define _BI_TYPES_H_

/* 信頼度更新基準 */
enum _bi_cf_update_criterion {
	bi_mean, /* 平均値を使用 */
	bi_mode  /* 最頻値を使用 */
};
typedef enum _bi_cf_update_criterion bi_cf_update_criterion;

/* 実験設定 */
struct _bi_settings {
	const char *course_file_name; /* コース記述ファイル名 */
	const char *production_rule_file_name; /* プロダクションルール記述ファイル名 */
	const int *conflict_resolution_strategy; /* 競合解消戦略 */
	int num_conflict_resolution_strategies; /* 競合解消戦略の数 */
	const int *alpha; /* ベータ分布のαの値 */
	const int *beta; /* ベータ分布のβの値 */
	const char *criterion; /* 信頼度更新基準 */
	double epsilon; /* ε-greedy法のεの値 */
	unsigned int seed; /* 乱数のシード値 */
	int always_select_user_defined_action; /* ユーザ定義の行動を常に選択する（競合解消の対象としないようにする）か */
	int do_not_write_confidence_on_default_strategy; /* 競合解消戦略で競合が解消できずランダムにルールを選択する（デフォルトの）方法が使われた場合は信頼度のファイルを更新しないようにするか */
};
typedef struct _bi_settings bi_settings;

#endif
