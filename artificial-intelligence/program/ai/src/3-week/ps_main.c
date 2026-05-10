#include "ps_main.h"

/* プロダクションシステム メイン関数 */
int ps_main(const ps_settings *settings)
{
	/* 初期化 */
	ps_main_initialize(settings);

	/* コース読み込み */
	if(!ai_course_read(settings->course_file_name))
	{
		ps_main_finalize();
		return 0;
	}

	/* プロダクションルール読み込み */
	if(!ps_rule_read(settings->production_rule_file_name))
	{
		ps_main_finalize();
		return 0;
	}

	/* 競合解消戦略設定 */
	ps_cr_set(settings->conflict_resolution_strategy, settings->num_conflict_resolution_strategies);

	/* e-puck 初期化 */
	ai_agent_initialize_state();

	/* エネルギー、ポイントを表示 */
	ai_print(ai_pri_energy | ai_pri_point | ai_pri_newline);

	if(_USE_EPUCK_)
		while(!ps_main_step());

	return 1;
}


/* １ステップ分の処理 */
int ps_main_step(void)
{
	ps_action action;

	/* 行動回数を表示 */
	ai_print(ai_pri_action_num | ai_pri_newline);

	/* 行動を決定 */
	action = ps_rule_determine_action();

	/* 行動する */
	ai_agent_act(action);

	if(ai_agent_is_halted())
	{
		/* 停止した場合 */
		ai_print_result();
		if(ai_agent_is_out_of_energy())
			ai_printf("Out of energy.\n");	/* エネルギー切れ */
		else if(ai_agent_is_exhausted())
			ai_printf("No more action.\n");	/* 行動可能回数が尽きた */
		else
			ai_printf("Halted.\n");	/* （実機のプログラムで）強制停止された */
			
		/* ポイント、スコアを表示 */
		ai_print(ai_pri_point | ai_pri_score);
		return 1;
	}

	/* エネルギー、ポイント、スコアを表示 */
	ai_printf("\n");
	ai_print(ai_pri_energy | ai_pri_point | ai_pri_score | ai_pri_newline);

	return 0;
}


/* 初期化 */
void ps_main_initialize(const ps_settings *settings)
{
	ps_main_finalize();

	if(!_atexit_ps_main_finalize)
	{
		ATEXIT(ps_main_finalize);
		_atexit_ps_main_finalize = 1;
	}

	rand_srand(RAND_ID_PS, settings->seed);
	ps_token_initialize();
	ps_rule_initialize(settings->always_select_user_defined_action);
	ps_wm_initialize();
	ps_cr_initialize();
	ai_course_initialize();
	ai_agent_initialize();
}


/* 終了処理 */
ATEXIT_TYPE ps_main_finalize(void)
{
	ai_agent_finalize();
	ai_course_finalize();
	ps_cr_finalize();
	ps_wm_finalize();
	ps_rule_finalize();
	ps_token_finalize();
	ATEXIT_RETURN(0);
}
