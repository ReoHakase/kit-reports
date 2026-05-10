#include "ps_conflictresolution.h"

/* 初期化 */
void ps_cr_initialize(void)
{
	strcpy(strategy_name[CR_ID_INVALID], "???");
	strcpy(strategy_name[CR_ID_FIRST], "first");
	strcpy(strategy_name[CR_ID_LAST], "last");
	strcpy(strategy_name[CR_ID_MOST_COMPLEX], "most_complex");
	strcpy(strategy_name[CR_ID_LEAST_COMPLEX], "least_complex");
	strcpy(strategy_name[CR_ID_NEWEST], "newest");
	strcpy(strategy_name[CR_ID_OLDEST], "oldest");
	strcpy(strategy_name[CR_ID_LEAST_FREQUENT], "least_frequent");
	strcpy(strategy_name[CR_ID_MOST_FREQUENT], "most_frequent");
	strcpy(strategy_name[CR_ID_RANDOM], "random (default strategy)");
}


/* 終了処理 */
void ps_cr_finalize(void)
{
	ps_cr_free();
}


/* 競合解消を行う */
void ps_cr_resolve(ps_rule **candidates, int *num_candidates)
{
	/* ランダムにルールを選ぶ戦略は対象外 */
	ps_cr_resolve_by_id(candidates, num_candidates, strategies[0].id != CR_ID_RANDOM ? 0 : 1);
}


/* 確信度が最も高い戦略を選択する */
void ps_cr_resolve_by_confidence(ps_rule **candidates, int *num_candidates)
{
	int i;
	double max_confidence;
	int n_max_ids;
	int *max_ids;

	max_confidence = strategies[0].confidence;
	n_max_ids = 1;
	max_ids = (int *)malloc(n_strategies * sizeof(*max_ids));
	*max_ids = 0;

	for(i=1;i<n_strategies;i++)
	{
		if(strategies[i].id == CR_ID_RANDOM)
			continue;
		if(max_confidence < strategies[i].confidence)
		{
			max_confidence = strategies[i].confidence;
			n_max_ids = 1;
			*max_ids = i;
		}
		else if(max_confidence == strategies[i].confidence)
			max_ids[n_max_ids++] = i;
	}

	/* 確信度が最も高い戦略が複数ある場合は，その中からランダムに一つ選択する */
	ps_cr_resolve_by_id(candidates, num_candidates, max_ids[RAND(n_max_ids)]);

	free(max_ids);
}


/* 指定された ID を持つ戦略により競合解消を行う */
void ps_cr_resolve_by_id(ps_rule **candidates, int *num_candidates, int id)
{
	int i;

	last_selected_strategy = selected_strategy = strategies + id;

	/* 競合解消戦略の情報を表示 */
	ai_print(ai_pri_cr_strategy);

	*num_candidates = selected_strategy->func(candidates, *num_candidates);
	if(*num_candidates <= 1)
		return;	/* 競合が解消できた（一つのルールが選択された）場合はここで終了 */

	/* 以下競合が解消できなかった場合はランダムに一つルールを選択 */
	ai_printf("Can't resolve conflict! (remaining rules: %d)\n", *num_candidates);

	/* マッチしているルールを表示 */
	ai_print(ai_pri_matched_rules);

	for(i=0;i<n_strategies;i++)
	{
		if(strategies[i].id == CR_ID_RANDOM)
		{
			selected_strategy = &strategies[i];
			break;
		}
	}

	/* 競合解消戦略の情報を表示 */
	ai_print(ai_pri_cr_strategy);

	*num_candidates = strategies[i].func(candidates, *num_candidates);
}


/* ε-greedy法による競合解消を行う */
void ps_cr_resolve_greedy(ps_rule **candidates, int *num_candidates)
{
	int id;
	double val;

	val = RAND_R(1);
	if(val >= epsilon)
	{
		/* 確信度が最も高い戦略を選択 */
		ps_cr_resolve_by_confidence(candidates, num_candidates);
		return;
	}

	/* ランダムに戦略を選択 */
	do
	{
		id = RAND(n_strategies);
	}while(strategies[id].id == CR_ID_RANDOM);

	ps_cr_resolve_by_id(candidates, num_candidates, id);
}


/* ε-greedy法のεの値を設定する */
void ps_cr_set_epsilon(double value)
{
	epsilon = value;
}


/*
競合解消戦略を追加する
（追加された順に戦略が適用される）
*/
void ps_cr_add_strategy(ps_cr_strategy strategy)
{
	memcpy(ps_cr_allocate(), &strategy, sizeof(strategy));
	/* ps_cr_sort(); */
}


/* 選択された競合解消戦略を取得する */
const ps_cr_strategy *ps_cr_get_selected_strategy(void)
{
	return selected_strategy;
}

/* 最後に選択された（ランダム選択以外の）競合解消戦略を取得する */
const ps_cr_strategy *ps_cr_get_last_selected_strategy(void)
{
	return last_selected_strategy;
}

/* 競合解消戦略用のメモリを確保する */
ps_cr_strategy *ps_cr_allocate(void)
{
	ps_cr_strategy *tmp;

	if(n_strategies >= n_strategies_allocated)
	{
		tmp = (ps_cr_strategy *)malloc((n_strategies_allocated + 8) * sizeof(*tmp));
		if(strategies)
		{
			memcpy(tmp, strategies, n_strategies * sizeof(*tmp));
			free(strategies);
		}
		strategies = tmp;
		n_strategies_allocated += 8;
	}

	return strategies +	n_strategies++;
}


/* 使用したメモリを解放する */
void ps_cr_free(void)
{
	if(strategies)
	{
		free(strategies);
		strategies = NULL;
	}
	n_strategies = 0;
	n_strategies_allocated = 0;
	selected_strategy = NULL;
	last_selected_strategy = NULL;
}


/* 競合解消戦略を設定する */
#if 0
void ps_cr_set(const char *strategies)
{
	int len;
	char *str;
	char *p;
	int i;
	const char *strategy_names[] = {"first", "last", "most_complex", "least_complex", "newest", "oldest", "least_frequent", "most_frequent"};

	ps_cr_free();

	len = strlen(strategies);
	str = (char *)malloc(len + 2);

	p = str;
	while(*strategies)
	{
		if(*strategies == ',')
			*p++ = 0;
		else if(*strategies != ' ')
			*p++ = *strategies;
		++strategies;
	}
	*p = 0;

	p = str;
	while(*p)
	{
		for(i=0;i<sizeof(strategy_names)/sizeof(*strategy_names);i++)
		{
			if(!strcmp(p, strategy_names[i]))
			{
				ps_cr_add_strategy_by_id(i + 1);
				break;
			}
		}
		p += strlen(p) + 1;
	}

	free(str);

	/* 指定された競合だけで競合が解消できなければランダムに選択する */
	ps_cr_add_strategy_by_id(CR_ID_RANDOM);
}
#else
void ps_cr_set(const int *strategies, int num_strategies)
{
	int i;

	ps_cr_free();

	for(i=0;i<num_strategies;i++)
		ps_cr_add_strategy_by_id(strategies[i]);

	/* 指定された競合だけで競合が解消できなければランダムに選択する */
	ps_cr_add_strategy_by_id(CR_ID_RANDOM);
}
#endif


/*
競合解消戦略の設定をファイルから読み込む（現在は不使用）
戻り値：成功なら1, 失敗なら0
*/
int ps_cr_read(const char *filename)
{
	FILE *f;
	char buf[1024];
	int id;

	ps_cr_free();

	if((f = fopen(filename, "r")) == NULL)
	{
		ai_print_error("Can't open %s\n", filename);
		return 0;
	}

	while(fgets_crlf(buf, sizeof(buf), f))
	{
		if(ps_cr_trim(buf))
		{
			id = atoi(buf);
			if(!ps_cr_add_strategy_by_id(id))
			{
				ai_print_error("Error in %s:\nUndefined strategy id: %d\n", filename, id);
				fclose(f);
				return 0;
			}
		}
	}

	fclose(f);

	/* 指定された競合だけで競合が解消できなければランダムに選択する */
	ps_cr_add_strategy_by_id(CR_ID_RANDOM);

	return 1;
}


/* 競合解消戦略の記述からコメントや余分なスペースを除去する */
char *ps_cr_trim(char *string)
{
	char *p;

	p = strchr(string, ';');
	if(p)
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


/* 競合解消戦略を追加する（設定ファイルから読み込む時用） */
int ps_cr_add_strategy_by_id(int id)
{
	ps_cr_strategy strategy;

	strategy.id = id;
	strategy.confidence = 0.5;

	switch(id)
	{
	case CR_ID_FIRST:
		strategy.func = ps_cr_strategy_first;
		break;
	case CR_ID_LAST:
		strategy.func = ps_cr_strategy_last;
		break;
	case CR_ID_MOST_COMPLEX:
		strategy.func = ps_cr_strategy_most_complex;
		break;
	case CR_ID_LEAST_COMPLEX:
		strategy.func = ps_cr_strategy_least_complex;
		break;
	case CR_ID_NEWEST:
		strategy.func = ps_cr_strategy_newest;
		break;
	case CR_ID_OLDEST:
		strategy.func = ps_cr_strategy_oldest;
		break;
	case CR_ID_LEAST_FREQUENT:
		strategy.func = ps_cr_strategy_least_frequent;
		break;
	case CR_ID_MOST_FREQUENT:
		strategy.func = ps_cr_strategy_most_frequent;
		break;
	case CR_ID_RANDOM:
		strategy.func = ps_cr_strategy_random;
		break;
	default: return 0;
	}

	ps_cr_add_strategy(strategy);

	return 1;
}


/* 確信度を設定する */
void ps_cr_set_confidence(int id, double confidence)
{
	if(id < 0 || id >= n_strategies)
		return;	/* error */
	strategies[id].confidence = confidence;
	ps_cr_sort();
}


/* 確信度を取得する */
double ps_cr_get_confidence(int id)
{
	if(id < 0 || id >= n_strategies)
		return 0;	/* error */
	return strategies[id].confidence;
}


/* 確信度に従って競合解消戦略をソートする */
void ps_cr_sort(void)
{
	if(n_strategies > 1)
		qsort(strategies, n_strategies, sizeof(*strategies), ps_cr_compare_strategy);
}


/* 競合解消戦略比較用関数 */
int ps_cr_compare_strategy(const void *p1, const void *p2)
{
	const ps_cr_strategy *s1, *s2;

	s1 = (ps_cr_strategy *)p1;
	s2 = (ps_cr_strategy *)p2;
	if(s1->confidence < s2->confidence)
		return 1;
	if(s1->confidence > s2->confidence)
		return -1;
	if(s1->id > s2->id)
		return 1;
	if(s1->id < s2->id)
		return -1;
	return 0;
}


/* 競合解消戦略の数を得る */
int ps_cr_get_strategy_num(void)
{
	return n_strategies;
}


/* 競合解消戦略を得る */
const ps_cr_strategy *ps_cr_get_strategies(void)
{
	return strategies;
}


/* 選択された競合解消戦略の情報を消去する */
void ps_cr_clear_selected_strategy(void)
{
	selected_strategy = NULL;
}


/* 最後に選択された（ランダム選択以外の）競合解消戦略の情報を消去する */
void ps_cr_clear_last_selected_strategy(void)
{
	last_selected_strategy = NULL;
}


/*
競合解消戦略のための関数群

プロトタイプ：
int cr_strategy_****(const rule **candidates, int num_candidates);

引数：
第1引数：候補に挙がっているルール(rule_get_matched_rules 関数から得られたもの)
第2引数：候補に挙がっているルールの数

戻り値：競合解消戦略を適用した後の候補ルール数（但し candidates が NULL の場合はID番号）
※関数から戻った後の第1引数の配列の中身は書き換えられ得る
　例えばルールが1つに決まった場合は、そのルールは candidates[0] に入っている

コメントの行末に番号を記述しているものは、
「人工知能の理論」P.119に記載されている戦略に対応している
*/

/*
競合解消戦略：ルールを順序づけておき、最初に照合したルールを選択する(1)
※ここではルールのIDを順序とみなしている
*/
int ps_cr_strategy_first(ps_rule **candidates, int num_candidates)
{
	int i, min_i, min_id;

	min_i = 0;
	min_id = candidates[0]->id;
	for(i=1;i<num_candidates;i++)
	{
		if(min_id > candidates[i]->id)
		{
			min_i = i;
			min_id = candidates[i]->id;
		}
	}
	candidates[0] = candidates[min_i];

	return 1;
}


/*
競合解消戦略：ルールを順序づけておき、最後に照合したルールを選択する
※ここではルールのIDを順序とみなしている
*/
int ps_cr_strategy_last(ps_rule **candidates, int num_candidates)
{
	int i, max_i, max_id;

	max_i = 0;
	max_id = candidates[0]->id;
	for(i=1;i<num_candidates;i++)
	{
		if(max_id < candidates[i]->id)
		{
			max_i = i;
			max_id = candidates[i]->id;
		}
	}
	candidates[0] = candidates[max_i];
	return 1;
}


/*
競合解消戦略：条件が最も厳しい（条件部の述語数が最も多い）ルールを選択する(2)
※ここでは条件部のノード数が最も多いルールを最も厳しいルールとみなしている
*/
int ps_cr_strategy_most_complex(ps_rule **candidates, int num_candidates)
{
	int i, max_nodes, n, nodes;
	const ps_rule **tmp;

	tmp = (const ps_rule **)malloc(num_candidates * sizeof(*tmp));

	max_nodes = ps_rule_count_nodes_in_tree(candidates[0]->condition);
	n = 1;
	tmp[0] = candidates[0];
	for(i=1;i<num_candidates;i++)
	{
		nodes = ps_rule_count_nodes_in_tree(candidates[i]->condition);
		if(nodes > max_nodes)
		{
			max_nodes = nodes;
			tmp[0] = candidates[i];
			n = 1;
		}
		else if(nodes == max_nodes)
			tmp[n++] = candidates[i];
	}

	memcpy((void *)candidates, (void *)tmp, n * sizeof(*tmp));
	free((void *)tmp);

	return n;
}


/*
競合解消戦略：条件が最も緩いルールを選択する
※ここでは条件部のノード数が最も少ないルールを最も緩いルールとみなしている
*/
int ps_cr_strategy_least_complex(ps_rule **candidates, int num_candidates)
{
	int i, min_nodes, n, nodes;
	const ps_rule **tmp;

	tmp = (const ps_rule **)malloc(num_candidates * sizeof(*tmp));

	min_nodes = ps_rule_count_nodes_in_tree(candidates[0]->condition);
	n = 1;
	tmp[0] = candidates[0];
	for(i=1;i<num_candidates;i++)
	{
		nodes = ps_rule_count_nodes_in_tree(candidates[i]->condition);
		if(nodes < min_nodes)
		{
			min_nodes = nodes;
			tmp[0] = candidates[i];
			n = 1;
		}
		else if(nodes == min_nodes)
			tmp[n++] = candidates[i];
	}

	memcpy((void *)candidates, (void *)tmp, n * sizeof(*tmp));
	free((void *)tmp);

	return n;
}


/* 競合解消戦略：最も過去に使われたルールを選択する */
int ps_cr_strategy_oldest(ps_rule **candidates, int num_candidates)
{
	int i, min_i, min_time;

	min_i = 0;
	min_time = candidates[0]->last_selected_time;
	for(i=1;i<num_candidates;i++)
	{
		if(min_time > candidates[i]->last_selected_time)
		{
			min_i = i;
			min_time = candidates[i]->last_selected_time;
		}
	}
	candidates[0] = candidates[min_i];
	return 1;
}


/* 競合解消戦略：最も最近に使われたルールを選択する(4) */
int ps_cr_strategy_newest(ps_rule **candidates, int num_candidates)
{
	int i, max_i, max_time;

	max_i = 0;
	max_time = candidates[0]->last_selected_time;
	for(i=1;i<num_candidates;i++)
	{
		if(max_time < candidates[i]->last_selected_time)
		{
			max_i = i;
			max_time = candidates[i]->last_selected_time;
		}
	}
	candidates[0] = candidates[max_i];
	return 1;
}


/* 競合解消戦略：選択された回数が最も少ないものを選択する */
int ps_cr_strategy_least_frequent(ps_rule **candidates, int num_candidates)
{
	int i, min_freq, n;
	const ps_rule **tmp;

	tmp = (const ps_rule **)malloc(num_candidates * sizeof(*tmp));

	min_freq = candidates[0]->num_selected;
	n = 1;
	tmp[0] = candidates[0];
	for(i=1;i<num_candidates;i++)
	{
		if(min_freq > candidates[i]->num_selected)
		{
			min_freq = candidates[i]->num_selected;
			tmp[0] = candidates[i];
			n = 1;
		}
		else if(candidates[i]->num_selected == min_freq)
			tmp[n++] = candidates[i];
	}

	memcpy((void *)candidates, (void *)tmp, n * sizeof(*tmp));
	free((void *)tmp);

	return n;
}


/* 競合解消戦略：選択された回数が最も多いものを選択する */
int ps_cr_strategy_most_frequent(ps_rule **candidates, int num_candidates)
{
	int i, max_freq, n;
	const ps_rule **tmp;

	tmp = (const ps_rule **)malloc(num_candidates * sizeof(*tmp));

	max_freq = candidates[0]->num_selected;
	n = 1;
	tmp[0] = candidates[0];
	for(i=1;i<num_candidates;i++)
	{
		if(max_freq < candidates[i]->num_selected)
		{
			max_freq = candidates[i]->num_selected;
			tmp[0] = candidates[i];
			n = 1;
		}
		else if(candidates[i]->num_selected == max_freq)
			tmp[n++] = candidates[i];
	}

	memcpy((void *)candidates, (void *)tmp, n * sizeof(*tmp));
	free((void *)tmp);

	return n;
}


/* 競合解消戦略：ランダムに1つのルールを選択する */
int ps_cr_strategy_random(ps_rule **candidates, int num_candidates)
{
	candidates[0] = candidates[RAND(num_candidates)];
	return 1;
}


/* 競合解消戦略の名称を得る */
const char *ps_cr_get_strategy_name(int strategy_id)
{
	if(strategy_id > 0 && strategy_id < sizeof(strategy_name) / sizeof(*strategy_name))
		return strategy_name[strategy_id];
	return strategy_name[CR_ID_INVALID];
}
