#ifndef _PS_RULE_H_
#define _PS_RULE_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <stdio.h>
#include "ps_defs.h"
#include "ps_types.h"
#include "ps_token.h"
#include "ps_workingmemory.h"
#include "ps_conflictresolution.h"
#include "../common/ai_print.h"
#include "../etc/read.h"

/* 内部変数 */
static int n_rules = 0;
static int n_rules_allocated = 0;
static ps_rule *rules = NULL;
static int n_rules_matched = 0;
static ps_rule **matched_rules = NULL;
static ps_rule *selected_rule = NULL;
static int rulebase_file_line = 0;
static int always_select_user_defined_action = 0;

/* 初期化 */
void ps_rule_initialize(int _always_select_user_defined_action);

/* 終了処理 */
void ps_rule_finalize(void);

/* プロダクションルールを追加する */
int ps_rule_append(const char *rule_desc);

/* プロダクションルールの行動部を得る */
ps_action ps_rule_get_action(const char *action);

/* プロダクションルールの条件部を得る */
ps_tree *ps_rule_get_condition(const char **condition);

/* 条件部を表す木のノード数を得る（引数は条件を表す文字列） */
int ps_rule_count_nodes(const char **condition);

/* 空白を読み飛ばす */
const char *ps_rule_skip_space(const char *string);

/* 空白以外の文字を読み飛ばす */
const char *ps_rule_skip_identifier(const char *string);

/* プロダクションルールの条件部を（再帰的に）得る */
ps_tree *ps_rule_parse_condition(const char **condition, ps_tree *condition_tree);

/* プロダクションルールの条件部に指定されているオペランドを得る */
ps_node ps_rule_parse_operand(const char **condition);

/* 演算子を得る */
ps_node ps_rule_parse_operator(const char **condition);

/* プロダクションルール用のメモリを確保する */
ps_rule *ps_rule_allocate(void);

/* 使用したメモリを解放する */
void ps_rule_free(void);

/* ルール数を得る */
int ps_rule_get_num(void);

/* プロダクションルール／ユーザ定義の項目をファイルから読み込む */
int ps_rule_read(const char *filename);

/* プロダクションルールの記述からコメントや余分なスペースを除去する */
char *ps_rule_trim(char *string);

/* プロダクションルールを表示する */
void ps_rule_print_rule(const ps_rule *r);

/* ユーザ定義の行動を含むプロダクションルールを表示する */
void ps_rule_print_user_defined_action_rule(const ps_rule *r);

/* 条件部を表示する */
void ps_rule_print_condition(const ps_tree *t);

/* マッチした条件を得る */
void ps_rule_match(void);

/* 条件にマッチしているかどうかを判定する */
int ps_rule_is_matched(const ps_rule *rule);

/* 条件の当該ノードの値を評価する */
int ps_rule_evaluate(const ps_tree *node);

/* ユーザ定義の項目を得る */
int ps_rule_get_definition(const char *definition);

/* ユーザ定義のアクション名が適切かどうかをチェックする */
int ps_rule_is_valid_action_name(const char *name);

/* 条件部を表す木のノード数を得る（引数は条件を表す木） */
int ps_rule_count_nodes_in_tree(const ps_tree *t);

/* ユーザ定義の行動を（条件が成り立てば）常にワーキングメモリに入れる（競合解消の対象としない）場合に実行する関数 */
int ps_rule_process_user_defined_actions(void);

/* 行動を決定する */
ps_action ps_rule_determine_action(void);

/* ε-greedy法に基づいて行動を決定する */
ps_action ps_rule_determine_action_greedy(double epsilon);

/* マッチしたルールの数を得る */
int ps_rule_get_matched_rule_num(void);

/* マッチしたユーザ定義の行動を含むルールの数を得る */
int ps_rule_get_matched_user_defined_action_rule_num(void);

/* マッチしたルールを得る */
const ps_rule * const *ps_rule_get_matched_rules(void);

/* 選択されたルールを得る */
const ps_rule *ps_rule_get_selected_rule(void);

/* 包摂アーキテクチャに基づいてマッチするルールが無かった時の行動を得る */
int ps_rule_get_default_action(void);

#endif
