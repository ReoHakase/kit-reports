#include "bi_core.h"

/* パラメータを設定する */
void bi_set_param(const bi_settings *settings)
{
	alpha = settings->alpha;
	beta = settings->beta;
	eps = settings->epsilon;
	criterion = strcmp(settings->criterion, "mean") ? bi_mode : bi_mean;
}


/* ベータ分布の確率密度関数の値を得る */
void bi_beta(int a, int b, double *beta, int n_beta)
{
	int i;
	int n, d1, d2;
	double k;
	double theta;

	if(a <= 0) a = 1;
	if(b <= 0) b = 1;
	if(n_beta <= 1) n_beta = 2;

	n = a + b - 1;
	d1 = a > b ? a - 1 : b - 1;
	d2 = a > b ? b - 1 : a - 1;
	k = 0;
	for(i=n;i>d1;i--)
		k += log((double)i);
	for(i=d2;i>1;i--)
		k -= log((double)i);

	for(i=0;i<n_beta;i++)
	{
		theta = (double)i / (double)(n_beta - 1);
		if(theta <= 0)
			beta[i] = a == 1 ? exp(k) : 0;
		else if(theta >= 1)
			beta[i] = b == 1 ? exp(k) : 0;
		else
			beta[i] = exp(k + (a - 1) * log(theta) + (b - 1) * log(1 - theta));
	}
}


/* ベータ分布の確率密度関数の値をCSV形式でファイルに出力する */
void bi_write_beta(const char *filename, int a, int b)
{
	FILE *f;
	int i;
	double beta[21]; /* step = 0.05 */

	if((f = fopen(filename, "w")) == NULL)
	{
		ai_print_error("can't open %s\n", filename);
		return;
	}

	bi_beta(a, b, beta, sizeof(beta) / sizeof(*beta));

	for(i=0;i<sizeof(beta)/sizeof(*beta);i++)
		fprintf(f, "%g,%g\n", (double)i / (double)(sizeof(beta) / sizeof(*beta) - 1), beta[i]);

	fclose(f);
}


/* 信頼度の値をCSV形式でファイルに出力する */
/*
void bi_output_cf(const char *filename, const char *output_mode)
{
	const int strategy_num = ps_cr_get_strategy_num();
	const ps_cr_strategy *strategies = ps_cr_get_strategies();
	int i;
	int j;
	FILE *f;

	if(!filename)
		return;

	if((f = fopen(filename, output_mode)) == NULL)
	{
		ai_print_error("Can't open %s\n", filename);
		return;
	}

	for(i=0;i<strategy_num-1;i++)
	{
		for(j=0;j<strategy_num;j++)
		{
			if(actual_id[i] == strategies[j].id)
			{
				fprintf(f, "%g%c", strategies[j].confidence, i < strategy_num - 2 ? ',' : '\n');
				break;
			}
		}
	}

	fclose(f);
}
*/

/* 信頼度と成功／失敗回数をCSV形式でファイルに出力する */
void bi_output_cf(const char *filename, const char *output_mode)
{
	const int strategy_num = ps_cr_get_strategy_num();
	const ps_cr_strategy *strategies = ps_cr_get_strategies();
	int i;
	int j;
	int k;
	FILE *f;

	if(!filename)
		return;

	if((f = fopen(filename, output_mode)) == NULL)
	{
		ai_print_error("Can't open %s\n", filename);
		return;
	}

	if(*output_mode == 'w')
	{
		fputs("Certainty factor,", f);
		for(i=1;i<strategy_num-1;i++)
			fputc(',', f);
		fputs("#Success,", f);
		for(i=1;i<strategy_num-1;i++)
			fputc(',', f);
		fputs("#Failure,", f);
		for(i=1;i<strategy_num-1;i++)
			fputc(',', f);
		fputc('\n', f);
		for(i=0;i<3;i++)
		{
			for(j=0;j<strategy_num-1;j++)
			{
				for(k=0;k<strategy_num;k++)
				{
					if(actual_id[j] == strategies[k].id)
					{
						fputs(ps_cr_get_strategy_name(strategies[k].id), f);
						fputc(i < 2 || j < strategy_num - 2 ? ',' : '\n', f);
						break;
					}
				}
			}
		}
	}

	for(i=0;i<strategy_num-1;i++)
	{
		for(j=0;j<strategy_num;j++)
		{
			if(actual_id[i] == strategies[j].id)
			{
				fprintf(f, "%g,", strategies[j].confidence);
				break;
			}
		}
	}
	for(i=0;i<strategy_num-1;i++)
	{
		for(j=0;j<strategy_num;j++)
		{
			if(actual_id[i] == strategies[j].id)
			{
				fprintf(f, "%d,", n_success[i]);
				break;
			}
		}
	}
	for(i=0;i<strategy_num-1;i++)
	{
		for(j=0;j<strategy_num;j++)
		{
			if(actual_id[i] == strategies[j].id)
			{
				fprintf(f, "%d%c", n_failure[i], i < strategy_num - 2 ? ',' : '\n');
				break;
			}
		}
	}

	fclose(f);
}

/* 信頼度の値をCSV形式でファイルに出力する */
void bi_write_cf(const char *filename)
{
	if(!do_not_write_confidence_on_default_strategy || last_strategy != ps_cr_get_strategy_num() - 1)
	{
		bi_output_cf(filename, bi_file_open_mode);
		strcpy(bi_file_open_mode, "a"); /* 2回目以降は追記 */
	}
}

/* 戦略の成功／失敗のカウンタを初期化する */
void bi_initialize_counter(void)
{
	int i;
	int num;
	const ps_cr_strategy *strategies;

	bi_finalize_counter();

	num = ps_cr_get_strategy_num();
	strategies = ps_cr_get_strategies();

	n_success = (int *)calloc(num, sizeof(*n_success));
	n_failure = (int *)calloc(num, sizeof(*n_failure));
	actual_id = (int *)malloc(num * sizeof(*actual_id));

	for(i=0;i<num;i++)
		actual_id[i] = strategies[i].id;
}


/* 戦略の成功／失敗のカウンタを破棄する */
void bi_finalize_counter(void)
{
	if(actual_id)
	{
		free(actual_id);
		actual_id = NULL;
	}
	if(n_success)
	{
		free(n_success);
		n_success = NULL;
	}
	if(n_failure)
	{
		free(n_failure);
		n_failure = NULL;
	}
}


/* 戦略が成功したか失敗したかを知らせる */
int bi_cf_get_strategy_result(int *strategy_id, int *success_failure)
{
	int i;
	int num;
	ai_course_value cv;

	if(!ps_cr_get_last_selected_strategy())
		return 0;

	*strategy_id = ps_cr_get_last_selected_strategy()->id;

	num = ps_cr_get_strategy_num();

	for(i=0;i<num;i++)
	{
		if(*strategy_id == actual_id[i])
		{
			last_strategy = *strategy_id = i;
			break;
		}
	}
	if(i >= num)
		return 0;	/* error */

	/*
	cv = ai_agent_get_state()->floor;
	if(cv == ai_course_blank)
		cv = ai_agent_get_state()->front;
	*/
	cv = ai_agent_get_state()->front;
	if(cv == ai_course_energy || cv == ai_course_point)
	{
		*success_failure = 1;
		ps_cr_clear_last_selected_strategy();
		return 1;
	}
	else if(cv == ai_course_wall)
	{
		*success_failure = 0;
		ps_cr_clear_last_selected_strategy();
		return 1;
	}
	else if(cv != ai_course_blank)
		ps_cr_clear_last_selected_strategy();

	*success_failure = 0;
	return 0;
}


/* 戦略の確信度を変更する */
void bi_cf_set_strategy_cf(int strategy_id, double certainty_factor)
{
	const int num = ps_cr_get_strategy_num();
	const ps_cr_strategy *strategies = ps_cr_get_strategies();
	int i;
	for(i=0;i<num;i++)
	{
		if(strategies[i].id == actual_id[strategy_id])
		{
			ps_cr_set_confidence(i, certainty_factor);
			break;
		}
	}
}


/* 戦略の確信度を取得する */
double bi_cf_get_strategy_cf(int strategy_id)
{
	return ps_cr_get_confidence(actual_id[strategy_id]);
}


/* 戦略の成功カウンタを1増やす */
void bi_increment_success_counter(int strategy_id)
{
	n_success[strategy_id]++;
}


/* 戦略の失敗カウンタを1増やす */
void bi_increment_failure_counter(int strategy_id)
{
	n_failure[strategy_id]++;
}


/* 戦略の成功カウンタの値を得る */
int bi_get_success_counter(int strategy_id)
{
	return n_success[strategy_id];
}


/* 戦略の失敗カウンタの値を得る */
int bi_get_failure_counter(int strategy_id)
{
	return n_failure[strategy_id];
}


/* 実際のIDを得る */
const int *bi_get_actual_id(void)
{
	return actual_id;
}


/* 行動する */
void bi_agent_act(ps_action action)
{
	ai_agent_act(action);
}


/* 信頼度更新基準を得る */
bi_cf_update_criterion bi_get_criterion(void)
{
	return criterion;
}


/* ベータ分布のαの値を得る */
double bi_get_alpha(int strategy_id)
{
	return alpha[strategy_id];
}


/* ベータ分布のβの値を得る */
double bi_get_beta(int strategy_id)
{
	return beta[strategy_id];
}


/* ε-greedy 法のεの値を得る */
double bi_get_epsilon(void)
{
	return eps;
}


/* 初期化 */
void bi_main_initialize(const bi_settings *settings)
{
	bi_main_finalize();

	if(!_atexit_bi_main_finalize)
	{
		ATEXIT(bi_main_finalize);
		_atexit_bi_main_finalize = 1;
	}

	bi_set_param(settings);
	rand_srand(RAND_ID_BI, settings->seed);
	ps_token_initialize();
	ps_rule_initialize(settings->always_select_user_defined_action);
	ps_wm_initialize();
	ps_cr_initialize();
	ps_cr_set_epsilon(settings->epsilon);
	ai_course_initialize();
	ai_agent_initialize();
	strcpy(bi_file_open_mode, "w");
	do_not_write_confidence_on_default_strategy = settings->do_not_write_confidence_on_default_strategy;
}


/* 終了処理 */
ATEXIT_TYPE bi_main_finalize(void)
{
	bi_finalize_counter();
	ai_agent_finalize();
	ai_course_finalize();
	ps_cr_finalize();
	ps_wm_finalize();
	ps_rule_finalize();
	ps_token_finalize();
	ATEXIT_RETURN(0);
}
