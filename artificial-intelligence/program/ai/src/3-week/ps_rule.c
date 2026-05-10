#include "ps_rule.h"

/* 初期化 */
void ps_rule_initialize(int _always_select_user_defined_action)
{
	always_select_user_defined_action = _always_select_user_defined_action;
}


/* 終了処理 */
void ps_rule_finalize(void)
{
	ps_rule_free();
}


/*
プロダクションルールを得る
戻り値：成功なら1, 失敗なら0
*/
int ps_rule_append(const char *rule_desc)
{
	const char *p;
	ps_tree *cond;
	ps_action action;
	ps_rule *rule;

	do
	{
		p = rule_desc;
		if(!(cond = ps_rule_get_condition(&p)))
			return 0;

		while(*p == ' ' || *p == '\t')
			++p;

		if(strncmp(p, "=>", 2))
			break;
		p += 2;

		while(*p == ' ' || *p == '\t')
			++p;

		action = ps_rule_get_action(p);
		if(action.type == ps_token_undefined)
			break;

		rule = ps_rule_allocate();
		rule->id = n_rules - 1;
		rule->condition = cond;
		rule->action = action;

		return 1;
	}while(0);

	if(cond)
		free(cond);
	ai_print_fatal_error("Error at line %d:\n%s\n\n", rulebase_file_line, rule_desc);

	return 0;
}

/* プロダクションルールの行動部を得る */
ps_action ps_rule_get_action(const char *action)
{
	int id;
	ps_action act;

	id = ps_token_get_id(action, ps_token_action);
	if(id == TOKEN_NOT_FOUND)
	{
		id = ps_token_get_id(action, ps_token_user);
		if(id == TOKEN_NOT_FOUND)
			act.type = ps_token_undefined;
		else
		{
			act.type = ps_token_user;
			act.id = id;
		}
	}
	else
	{
		act.type = ps_token_action;
		act.id = id;
	}
	return act;
}


/* プロダクションルールの条件部を得る */
ps_tree *ps_rule_get_condition(const char **condition)
{
	int nodes;
	ps_tree *cond;
	const char *tmp;

	cond = NULL;
	do
	{
		tmp = *condition;
		if(!(nodes = ps_rule_count_nodes(&tmp)))
			break;

		cond = (ps_tree *)malloc(nodes * sizeof(*cond));
		if(!cond)
			return NULL;

		if(!ps_rule_parse_condition(condition, cond))
			break;

		return cond;
	}while(0);

	if(cond)
		free(cond);

	ai_print_fatal_error("Error at line %d:\n%s\n\n", rulebase_file_line, *condition);

	return NULL;
}


/*
条件部を表す木のノード数を得る（引数は条件を表す文字列）
注）戻り値が0の場合は条件部の構文エラーを表す
*/
int ps_rule_count_nodes(const char **condition)
{
	int nodes;
	int tmp;
	const char *p;

	nodes = 3;

	p = *condition;
	p = ps_rule_skip_space(p);
	if(*p++ != '(')
		return 0;

	p = ps_rule_skip_space(p);
	if(!*p || *p == '(' || *p == ')')
		return 0;

	p = ps_rule_skip_identifier(p);	/* operator */
	if(!*p)
		return 0;

	if(*p == ')')
	{
		/* 省略形 */
		*condition = p + 1;
		return nodes;
	}

	if(*p == '(')
	{
		tmp = ps_rule_count_nodes(&p);	/* operand1(list) */
		if(!tmp)
			return 0;

		nodes += tmp - 1;
		p = ps_rule_skip_space(p);
		if(!*p || *p == ')')
			return 0;

		if(*p == '(')
		{
			tmp = ps_rule_count_nodes(&p);	/* operand2(list) */
			if(!tmp)
				return 0;

			nodes += tmp - 1;
			p = ps_rule_skip_space(p);
			if(*p != ')')
				return 0;
			*condition = p + 1;
			return nodes;
		}

		if(*p == '!')
			nodes += 2;
		p = ps_rule_skip_identifier(p);	/* operand2 */
		if(*p != ')')
			return 0;
		*condition = p + 1;
		return nodes;
	}

	if(*p == '!')
		nodes += 2;
	p = ps_rule_skip_identifier(p);	/* operand1 */
	if(!*p || *p == ')')
		return 0;

	if(*p == '(')
	{
		tmp = ps_rule_count_nodes(&p);	/* operand2(list) */
		if(!tmp)
			return 0;

		nodes += tmp - 1;
		p = ps_rule_skip_space(p);
		if(*p != ')')
			return 0;
		*condition = p + 1;
		return nodes;
	}

	if(*p == '!')
		nodes += 2;
	p = ps_rule_skip_identifier(p);	/* operand2 */
	if(*p != ')')
		return 0;

	*condition = p + 1;
	return nodes;
}


/* 空白を読み飛ばす */
const char *ps_rule_skip_space(const char *string)
{
	while(*string == ' ' || *string == '\t')
		++string;

	return string;
}


/* 識別子とその後ろの空白を読み飛ばす */
const char *ps_rule_skip_identifier(const char *string)
{
	while(*string != ' ' && *string != '\t')
	{
		if(!*string || *string == '(' || *string == ')')
			return string;
		++string;
	}
	while(*string == ' ' || *string == '\t')
	{
		if(!*string)
			return string;
		++string;
	}
	return string;
}


/* プロダクションルールの条件部を（再帰的に）得る */
ps_tree *ps_rule_parse_condition(const char **condition, ps_tree *condition_tree)
{
	const char *p, *tmp;
	ps_node node;
	ps_tree *pt;
	int neg;

	p = *condition;

	/* ルールは必ず左括弧から始まる */
	if(*p++ != '(')
		return NULL;

	tmp = p;
	node = ps_rule_parse_operator(&p);
	if(node.value.op == ps_op_invalid)
	{
		/* 最初の要素がオペレータとして認識できなかった場合は省略形とみなす */
		if(*tmp == '!')
		{
			/* ! から始まる場合は否定形 */
			if(*(tmp + 1) == ' ' || *(tmp + 1) == '\t')
				return NULL;
			neg = 1;
			++tmp;
		}
		else
			neg = 0;
		p = tmp;
		node = ps_rule_parse_operand(&p);
		if(node.type == ps_token_param || node.type == ps_token_func || node.type == ps_token_const || node.type == ps_token_user || node.type == ps_token_number)
		{
			/* 省略されている要素を通常の形式にする */
			condition_tree->node.type = ps_token_operator;
			condition_tree->node.value.op = neg ? ps_op_eq : ps_op_ne;
			condition_tree->left = condition_tree + 1;
			condition_tree->right = condition_tree + 2;
			condition_tree->left->node = node;
			condition_tree->left->left = NULL;
			condition_tree->left->right = NULL;
			condition_tree->right->node.type = ps_token_number;
			condition_tree->right->node.value.number = 0;
			condition_tree->right->left = NULL;
			condition_tree->right->right = NULL;
		}
		else
			return NULL;
		while(*p == ' ' || *p == '\t')
			++p;
		if(*p != ')')
			return NULL;
		*condition = p + 1;
		return condition_tree + 3;
		return NULL;
	}
	condition_tree->node = node;

	while(*p == ' ' || *p == '\t')
		++p;
	if(!*p)
		return NULL;

	/* 第１オペランドの取得 */
	condition_tree->left = pt = condition_tree + 1;
	if(*p == '(')
	{
		/* リストになっている */
		if(!(pt = ps_rule_parse_condition(&p, pt)))
			return NULL;
	}
	else
	{
		/* 項になっている */
		if(*p == '!')
		{
			/* 否定形 */
			if(*(p + 1) == ' ' || *(p + 1) == '\t')
				return NULL;
			++p;
			neg = 1;
		}
		else
			neg = 0;
		node = ps_rule_parse_operand(&p);
		if(node.type == ps_token_undefined)
			return NULL;
		if(neg)
		{
			pt->node.type = ps_token_operator;
			pt->node.value.op = ps_op_eq;
			pt->left = pt + 1;
			pt->right = pt + 2;
			++pt;
			pt->node = node;
			pt->left = pt->right = NULL;
			++pt;
			pt->node.type = ps_token_number;
			pt->node.value.number = 0;
			pt->left = pt->right = NULL;
			++pt;
		}
		else
		{
			pt->node = node;
			pt->left = pt->right = NULL;
			++pt;
		}
	}

	while(*p == ' ' || *p == '\t')
		++p;
	if(!*p)
		return NULL;

	/* 第２オペランドの取得 */
	condition_tree->right = pt;
	if(*p == '(')
	{
		/* リストになっている */
		if(!(pt = ps_rule_parse_condition(&p, pt)))
			return NULL;
	}
	else
	{
		/* 項になっている */
		if(*p == '!')
		{
			/* 否定形 */
			if(*(p + 1) == ' ' || *(p + 1) == '\t')
				return NULL;
			++p;
			neg = 1;
		}
		else
			neg = 0;
		node = ps_rule_parse_operand(&p);
		if(node.type == ps_token_undefined)
			return NULL;
		if(neg)
		{
			pt->node.type = ps_token_operator;
			pt->node.value.op = ps_op_eq;
			pt->left = pt + 1;
			pt->right = pt + 2;
			++pt;
			pt->node = node;
			pt->left = pt->right = NULL;
			++pt;
			pt->node.type = ps_token_number;
			pt->node.value.number = 0;
			pt->left = pt->right = NULL;
			++pt;
		}
		else
		{
			pt->node = node;
			pt->left = pt->right = NULL;
			++pt;
		}
	}

	while(*p == ' ' || *p == '\t')
		++p;
	if(*p != ')')
		return NULL;

	*condition = p + 1;

	return pt;
}


/* プロダクションルールの条件部に指定されているオペランドを得る */
ps_node ps_rule_parse_operand(const char **condition)
{
	const char *p, *tmp;
	char buf[256];
	int id;
	ps_node ret;

	p = *condition;
	while(*p == ' ' || *p == '\t')
		++p;
	if(!*p)
	{
		ret.type = ps_token_undefined;
		return ret;
	}

	tmp = p;
	while(*p != ' ' && *p != '\t' && *p != ')')
		++p;

	if(p == tmp || p - tmp + 1 > sizeof(buf))
	{
		ret.type = ps_token_undefined;
		return ret;
	}
	strncpy(buf, tmp, p - tmp);
	buf[p - tmp] = 0;

	if(*buf >= '0' && *buf <= '9')
	{
		ret.type = ps_token_number;
		ret.value.number = atoi(buf);
	}
	else
	{
		id = ps_token_get_id(buf, ps_token_param);
		if(id == TOKEN_NOT_FOUND)
		{
			id = ps_token_get_id(buf, ps_token_func);
			if(id == TOKEN_NOT_FOUND)
			{
				id = ps_token_get_id(buf, ps_token_const);
				if(id == TOKEN_NOT_FOUND)
				{
					id = ps_token_get_id(buf, ps_token_user);
					if(id == TOKEN_NOT_FOUND)
					{
						ret.type = ps_token_undefined;
						return ret;
					}
					ret.type = ps_token_user;
					ret.value.id = id;
				}
				else
				{
					ret.type = ps_token_const;
					ret.value.id = id;
				}
			}
			else
			{
				ret.type = ps_token_func;
				ret.value.id = id;
			}
		}
		else
		{
			ret.type = ps_token_param;
			ret.value.id = id;
		}
	}

	*condition = p;

	return ret;
}


/* 演算子を得る */
ps_node ps_rule_parse_operator(const char **condition)
{
	static const ps_operator operators[] = {ps_op_and, ps_op_or, ps_op_eq, ps_op_ne, ps_op_lt, ps_op_gt, ps_op_plus, ps_op_minus, ps_op_mul, ps_op_div};
	const char *p, *q;
	char token[8];
	int id;
	ps_node ret;

	ret.type = ps_token_operator;

	p = *condition;
	while(*p == ' ' || *p == '\t')
		++p;

	if(!*p)
	{
		ret.value.op = ps_op_invalid;
		return ret;
	}

	q = p;
	while(*q != ' ' && *q != '\t' && *q != '(' && *q)
		++q;

	if(!*q || q - p + 1 >= sizeof(token))
	{
		ret.value.op = ps_op_invalid;
		return ret;
	}

	memcpy(token, p, q - p);
	token[q - p] = 0;

	id = ps_token_get_id(token, ps_token_operator);
	if(id == TOKEN_NOT_FOUND)
	{
		ret.value.op = ps_op_invalid;
		return ret;
	}

	*condition = q;

	ret.value.op = operators[id];

	return ret;
}


/* プロダクションルール用のメモリを確保する */
ps_rule *ps_rule_allocate(void)
{
	ps_rule *tmp;
	ps_rule **tmp2;

	if(n_rules >= n_rules_allocated)
	{
		tmp = (ps_rule *)calloc(n_rules_allocated + 16, sizeof(*tmp));
		if(rules)
		{
			memcpy(tmp, rules, n_rules_allocated * sizeof(*rules));
			free(rules);
		}
		rules = tmp;
		tmp2 = (ps_rule **)calloc(n_rules_allocated + 16, sizeof(*tmp2));
		if(matched_rules)
			free(matched_rules);
		matched_rules = tmp2;
		n_rules_allocated += 16;
	}

	return rules + n_rules++;
}


/* 使用したメモリを解放する */
void ps_rule_free(void)
{
	int i;
	if(rules)
	{
		for(i=0;i<n_rules;i++)
		{
			if(rules[i].condition)
				free(rules[i].condition);
		}
		free(rules);
		rules = NULL;
	}
	if(matched_rules)
	{
		free(matched_rules);
		matched_rules = NULL;
	}
	n_rules = 0;
	n_rules_allocated = 0;
	n_rules_matched = 0;
	selected_rule = NULL;
}


/* ルール数を得る */
int ps_rule_get_num(void)
{
	return n_rules;
}


/*
プロダクションルール／ユーザ定義の項目をファイルから読み込む
戻り値：成功なら1, 失敗なら0
*/
int ps_rule_read(const char *filename)
{
	FILE *f;
	char buf[1024];
	int ret;

	ps_rule_free();

	if((f = fopen(filename, "r")) == NULL)
	{
		ai_print_fatal_error("can't open %s\n", filename);
		return 0;
	}

	rulebase_file_line = 0;
	while(fgets_crlf(buf, sizeof(buf), f))
	{
		++rulebase_file_line;
		if(ps_rule_trim(buf))
		{
			ret = ps_rule_get_definition(buf);
			if(ret == -1)
			{
				/* 文法エラー */
				fclose(f);
				return 0;
			}
			if(ret == 1)
				continue;	/* ユーザ定義の項目を正常に登録できた */
			if(!ps_rule_append(buf))	/* ユーザ定義の項目でない→プロダクションルールとして読み込む */
			{
				/* エラー */
				fclose(f);
				return 0;
			}
		}
	}

	fclose(f);

	return 1;
}


/* プロダクションルールの記述からコメントや余分なスペースを除去する */
char *ps_rule_trim(char *string)
{
	char *p = strchr(string, ';');

	if(p)	/* セミコロン以下はコメント */
		*p-- = 0;
	else
		p = string + strlen(string) - 1;

	while(p >= string)
	{
		if(*p != ' ' && *p != '\t' && *p != '\n')
			break;
		*p-- = 0;
	}

	p = string;
	while(*p == ' ' || *p == '\t')
		++p;

	if(!*p)
		return NULL;

	if(p > string)
		memmove(string, p, strlen(string) - (p - string));

	return string;
}


/* プロダクションルールを表示する */
void ps_rule_print_rule(const ps_rule *r)
{
	ai_printf("Rule #%d : ", r->id);
	if(!(r->condition->left && r->condition->right))
	{
		ai_printf("(");
		ps_rule_print_condition(r->condition);
		ai_printf(")");
	}
	else
		ps_rule_print_condition(r->condition);
	ai_printf(" => %s\n", ps_token_get_desc(r->action.type, r->action.id));
}


/* ユーザ定義の行動を含むプロダクションルールを表示する */
void ps_rule_print_user_defined_action_rule(const ps_rule *r)
{
	if(r->action.type == ps_token_user)
		ps_rule_print_rule(r);
}

/* 条件部を表示する */
void ps_rule_print_condition(const ps_tree *t)
{
	if(t->left && t->right)
	{
		if(t->node.type == ps_token_operator)
		{
			ai_printf("(%s ", ps_token_get_desc(ps_token_operator, t->node.value.op));
			ps_rule_print_condition(t->left);
			ai_printf(" ");
			ps_rule_print_condition(t->right);
			ai_printf(")");
		}
	}
	else
	{
		if(t->node.type == ps_token_param || t->node.type == ps_token_func || t->node.type == ps_token_const || t->node.type == ps_token_user)
			ai_printf("%s", ps_token_get_desc(t->node.type, t->node.value.id));
		else if(t->node.type == ps_token_number)
			ai_printf("%s", ps_token_get_desc(ps_token_number, t->node.value.number));
	}
}


/* マッチした条件を得る */
void ps_rule_match(void)
{
	int i;

	n_rules_matched = 0;
	matched_rules[0] = NULL;
	for(i=0;i<n_rules;i++)
	{
		if(ps_rule_is_matched(rules + i))
			matched_rules[n_rules_matched++] = rules + i;
	}
}


/*
条件にマッチしているかどうかを判定する
戻り値：マッチしていれば真(1)、マッチしていなければ偽(0)
*/
int ps_rule_is_matched(const ps_rule *rule)
{
	if(rule->action.type == ps_token_user)
	{
		if(ps_wm_is_existent_user_item(rule->action.id))
			return 0;
	}
	return ps_rule_evaluate(rule->condition) ? 1 : 0;
}


/* 条件の当該ノードの値を評価する */
int ps_rule_evaluate(const ps_tree *node)
{
	int value_left, value_right;

	if(node->left)
	{
		value_left = ps_rule_evaluate(node->left);
		value_right = ps_rule_evaluate(node->right);
		switch(node->node.value.op)
		{
		case ps_op_and:
			return value_left && value_right ? 1 : 0;
		case ps_op_or:
			return value_left || value_right ? 1 : 0;
		case ps_op_eq:
			return value_left == value_right ? 1 : 0;
		case ps_op_ne:
			return value_left != value_right ? 1 : 0;
		case ps_op_lt:
			return value_left < value_right ? 1 : 0;
		case ps_op_gt:
			return value_left > value_right ? 1 : 0;
		case ps_op_plus:
			return value_left + value_right;
		case ps_op_minus:
			return value_left - value_right;
		case ps_op_mul:
			return value_left * value_right;
		default: /* case ps_op_div: */
			return value_right != 0 ? value_left / value_right : 0;
		}
	}

	if(node->node.type == ps_token_param || node->node.type == ps_token_func)
		return ps_wm_get_value(&node->node);

	if(node->node.type == ps_token_user)
		return ps_wm_is_existent(&node->node);

	if(node->node.type == ps_token_number)
		return node->node.value.number;

	/* 上記以外のタイプが葉になることはない */

	return 0;
}


/*
ユーザ定義の項目を得る（トークンとして登録する）
戻り値：項目が得られれば1、得られなければ0、文法エラーなら-1
*/
int ps_rule_get_definition(const char *definition)
{
	const char *p, *q, *r;
	char *name;

	p = definition;
	do
	{
		if(*p++ != '(')
			break;

		while(*p == ' ' || *p == '\t')
			++p;

		if(strncmp(p, "define", 6))
			return 0;

		p += 6;
		if(*p != ' ' && *p != '\t')
			return 0;

		do
		{
			++p;
		}while(*p == ' ' || *p == '\t');

		q = p;
		while(*p != ')' && *p != ' ' && *p != '\t' && *p)
			++p;

		if(!*p)
			break;

		if(p == q)
			return 0;

		r = p;

		if(*p == ' ' || *p == '\t')
		{
			do
			{
				++p;
			}while(*p == ' ' || *p == '\t');
		}

		if(*p != ')' || *(p + 1))
			break;

		name = (char *)malloc(r - q + 1);
		strncpy(name, q, r - q);
		name[r - q] = 0;

		if(!ps_rule_is_valid_action_name(name))
		{
			ai_print_fatal_error("Error at line %d:\nInvalid action name: %s\n", rulebase_file_line, name);
			free(name);
			return -1;
		}

		ps_token_add_user_token(name);

		free(name);

		return 1;
	}while(0);

	ai_print_fatal_error("Error at line %d:\n%s\n\n", rulebase_file_line, definition);
	return -1;
}


/*
ユーザ定義のアクション名が適切かどうかをチェックする
戻り値：適切であれば1、不適切であれば0
*/
int ps_rule_is_valid_action_name(const char *name)
{
	int i;

	for(i=strlen(name)-1;i>=0;i--)
	{
		/* 半角英数字、_ のみ使用可能 */
		if(!((name[i] >= 'a' && name[i] <= 'z') || (name[i] >= 'A' && name[i] <= 'Z') || name[i] == '_'))
			return 0;
	}
	return 1;
}


/* 条件部を表す木のノード数を得る（引数は条件を表す木） */
int ps_rule_count_nodes_in_tree(const ps_tree *t)
{
	int n;

	n = 1;
	if(t->left)
		n += ps_rule_count_nodes_in_tree(t->left);
	if(t->right)
		n += ps_rule_count_nodes_in_tree(t->right);

	return n;
}

/* ユーザ定義の行動を（条件が成り立てば）常にワーキングメモリに入れる（競合解消の対象としない）場合に実行する関数 */
int ps_rule_process_user_defined_actions(void)
{
	int i;
	int appended;

	i = 0;
	appended = 0;
	while(i < n_rules_matched)
	{
		if(matched_rules[i]->action.type == ps_token_user)
		{
			if(ps_wm_append(&(matched_rules[i]->action)))
				appended = 1;
			if(i < n_rules_matched - 1)
				memmove(matched_rules + i, matched_rules + i + 1, (n_rules_matched - i - 1) * sizeof(*matched_rules));
			--n_rules_matched;
		}
		else
			++i;
	}

	return appended;
}

/* 行動を決定する */
ps_action ps_rule_determine_action(void)
{
	ps_action action;

	/* ワーキングメモリをクリア */
	ps_wm_clear();

	action.type = ps_token_action;
	while(1)
	{
		ps_rule_match();
		/* マッチしたルールを表示 */
		if(always_select_user_defined_action && ps_rule_get_matched_user_defined_action_rule_num() > 0)
			ai_print(ai_pri_matched_user_defined_action_rules);
		else
			ai_print(ai_pri_matched_rules);

		if(!n_rules_matched)
		{
			/* マッチするルールが無かった場合は包摂アーキテクチャに基づいて行動を決定 */
			action.id = ps_rule_get_default_action();
			selected_rule = NULL;
			ps_cr_clear_selected_strategy();
			break;
		}

		if(always_select_user_defined_action)
		{
			/* ユーザ定義の行動を優先する場合は条件が成立したユーザ定義の行動をすべてワーキングメモリに格納 */
			if(ps_rule_process_user_defined_actions())
			{
				/* ワーキングメモリに変化があった場合はワーキングメモリの内容を表示 */
				ai_print(ai_pri_working_memory);
				continue;
			}
		}

		if(n_rules_matched > 0)
		{
			if(n_rules_matched > 1)
			{
				/* マッチしたルールが複数あった場合は競合解消戦略によりルールを選択 */
				ps_cr_resolve(matched_rules, &n_rules_matched);
				if(!n_rules_matched)
				{
					/* 競合解消戦略によりルールが選択できなかった場合は包摂アーキテクチャに基づいて行動を決定
					   ※最終的にはランダムに一つのルールが選択されるのでこの部分は実行されないはず */
					action.id = ps_rule_get_default_action();
					selected_rule = NULL;
					ps_cr_clear_selected_strategy();
					break;
				}
			}
			else
			{
				/* マッチしたルールが一つだった場合は（直前に使用された）競合解消戦略の情報を消去 */
				ps_cr_clear_selected_strategy();
			}

			selected_rule = matched_rules[0];
			selected_rule->num_selected++;
			selected_rule->last_selected_time = ai_agent_get_state()->total_actions;

			if(selected_rule->action.type == ps_token_action)
			{
				action.id = selected_rule->action.id;
				break;
			}
			if(selected_rule->action.type == ps_token_user)
				ps_wm_append(&(selected_rule->action));
		}

		/* ワーキングメモリの内容を表示 */
		ai_print(ai_pri_working_memory);
	}

	/* 選択されたルールと行動を表示 */
	ai_print(ai_pri_selected_rule);
	ai_print_action(action.id);

	return action;
}


/* ε-greedy法に基づいて行動を決定する */
ps_action ps_rule_determine_action_greedy(double epsilon)
{
	ps_action action;

	ps_wm_clear();

	action.type = ps_token_action;
	selected_rule = NULL;
	while(1)
	{
		ps_rule_match();
		/* マッチしたルールを表示 */
		if(always_select_user_defined_action && ps_rule_get_matched_user_defined_action_rule_num() > 0)
			ai_print(ai_pri_matched_user_defined_action_rules);
		else
			ai_print(ai_pri_matched_rules);

		if(!n_rules_matched)
		{
			/* マッチするルールが無かった場合は包摂アーキテクチャに基づいて行動を決定 */
			action.id = ps_rule_get_default_action();
			selected_rule = NULL;
			ps_cr_clear_selected_strategy();
			break;
		}

		if(always_select_user_defined_action)
		{
			/* ユーザ定義の行動を優先する場合は条件が成立したユーザ定義の行動をすべてワーキングメモリに格納 */
			if(ps_rule_process_user_defined_actions())
			{
				/* ワーキングメモリに変化があった場合はワーキングメモリの内容を表示 */
				ai_print(ai_pri_working_memory);
				continue;
			}
		}

		if(n_rules_matched > 0)
		{
			if(n_rules_matched > 1)
			{
				/* マッチしたルールが複数あった場合は競合解消戦略によりルールを選択 */
				ps_cr_resolve_greedy(matched_rules, &n_rules_matched);
				if(!n_rules_matched)
				{
					/* 競合解消戦略によりルールが選択できなかった場合は包摂アーキテクチャに基づいて行動を決定
					   ※最終的にはランダムに一つのルールが選択されるのでこの部分は実行されないはず */
					action.id = ps_rule_get_default_action();
					selected_rule = NULL;
					ps_cr_clear_selected_strategy();
					break;
				}
			}
			else
			{
				/* マッチしたルールが一つだった場合は（直前に使用された）競合解消戦略の情報を消去 */
				ps_cr_clear_selected_strategy();
			}
			selected_rule = matched_rules[0];
			selected_rule->num_selected++;

			if(selected_rule->action.type == ps_token_action)
			{
				action.id = selected_rule->action.id;
				break;
			}
			if(selected_rule->action.type == ps_token_user)
				ps_wm_append(&(selected_rule->action));
		}

		/* ワーキングメモリの内容を表示 */
		ai_print(ai_pri_working_memory);
	}

	/* 選択されたルールを表示 */
	ai_print(ai_pri_selected_rule);

	return action;
}


/* マッチしたルールの数を得る */
int ps_rule_get_matched_rule_num(void)
{
	return n_rules_matched;
}


/* マッチしたユーザ定義の行動を含むルールの数を得る */
int ps_rule_get_matched_user_defined_action_rule_num(void)
{
	int i, n;
	n = 0;
	for(i=0;i<n_rules_matched;i++)
	{
		if(matched_rules[i]->action.type == ps_token_user)
			++n;
	}
	return n;
}

/* マッチしたルールを得る */
const ps_rule * const *ps_rule_get_matched_rules(void)
{
	return (const ps_rule * const *)matched_rules;
}


/* 選択されたルールを得る */
const ps_rule *ps_rule_get_selected_rule(void)
{
	return selected_rule;
}


/* 包摂アーキテクチャに基づいてマッチするルールが無かった時の行動を得る */
int ps_rule_get_default_action(void)
{
#if 1
	int direction;

	direction = sa_get_direction();	/* 包摂アーキテクチャでの行動決定に従う */
	if(direction == ACT_TURN_L)
		return AI_ID_ACT_TURN_LEFT;
	else if(direction == ACT_TURN_R)
		return AI_ID_ACT_TURN_RIGHT;
	return AI_ID_ACT_TURN_AROUND;
#else
	/* 旧式 */
	int actions[3];
	int n_possible_actions;
	int flags;

	n_possible_actions = 0;
	flags = ai_course_get_movable_flags(ai_agent_get_state());
	if(flags & MOVABLE_LEFT)
		actions[n_possible_actions++] = AI_ID_ACT_TURN_LEFT;
	if(flags & MOVABLE_RIGHT)
		actions[n_possible_actions++] = AI_ID_ACT_TURN_RIGHT;
	if(flags & MOVABLE_BACKWARD)
		actions[n_possible_actions++] = AI_ID_ACT_TURN_AROUND;

	if(!n_possible_actions)
	{
		actions[0] = AI_ID_ACT_TURN_LEFT;
		actions[1] = AI_ID_ACT_TURN_RIGHT;
		actions[2] = AI_ID_ACT_TURN_AROUND;
		n_possible_actions = 3;
	}
	return actions[RAND(n_possible_actions)];
#endif
}
