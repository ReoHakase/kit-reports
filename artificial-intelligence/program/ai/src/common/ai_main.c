#include "ai_main.h"

/*
 *   ai_main.c - メインプログラム for 人工知能実験
 *
 *   2013/09/05
 */

/* メインプログラム */
int ai_main(void)
{
	sa_settings sa;
	rl_settings rl;
	ps_settings ps;
	bi_settings bi;
	callback_proceed proceed = NULL;

	ai_initialize();

	if(_USE_EPUCK_)
	{
		if(_WEEK_ == 0)
			return epuck_sample_main();
		emstate = ems_init;
		ai_main_epuck_update_time();
		return libai_console_initialize(ai_main_epuck_keydown_callback, ai_lib_get_message, "Press any key to start.\n\n");
	}

	/*************************************************************
	 *  以下，包摂アーキテクチャのプログラム．
	 *
	 *  本来はマルチスレッドを用いて並列プログラムにするが，ここで
	 *  は低い階層の処理から順番に記述し，下位階層の出力を上位階層
	 *  の出力によって上書きしていくことで擬似的に階層化している．
	 *************************************************************/

	if(_WEEK_ == 1)
	{
		ai_common_settings_sa(&sa);
		if(sa_main(&sa))
			proceed = sa_main_step;
	}
	else if(_WEEK_ == 2)
	{
		/* 2週目：《学習反応》 */
		ai_common_settings_rl(&rl);
		if(rl_main(&rl))
			proceed = rl_main_step;
	}
	else if(_WEEK_ == 3)
	{
		/* 3週目：《熟考》 */
		ai_common_settings_ps(&ps);
		if(ps_main(&ps))
			proceed = ps_main_step;
	}
	else if(_WEEK_ == 4)
	{
		/* 4週目：《内省的思考》 */
		ai_common_settings_bi(&bi);
		if(bi_main(&bi))
			proceed = bi_main_step;
	}

	return proceed ? libai_simulator_initialize(ai_course_get_width(), ai_course_get_height(), (const int * const *)ai_lib_get_course(), proceed, ai_lib_get_agent_state, ai_lib_get_message, _LOG_RESULT_ONLY_ ? ai_lib_print_enabled : NULL, ai_lib_reset) : EXIT_FAILURE;
}


/* 別スレッド用関数 */
#ifdef MINGW
DWORD WINAPI ai_main_epuck_thread_proc(LPVOID arg)
#else
void *ai_main_epuck_thread_proc(void *arg)
#endif
{
	_sleep_(100);
	ai_main_epuck_main();
#ifdef MINGW
	return 0;
#else
	return NULL;
#endif
}


/* 別スレッドのメインプログラム */
void ai_main_epuck_main(void)
{
	sa_settings sa;
	rl_settings rl;
	ps_settings ps;
	bi_settings bi;

	if(!epuck_prepare())
	{
		emstate = ems_thread_terminated;
		return;
	}

	epuck_energyStart();

	/*************************************************************
	 *  以下，包摂アーキテクチャのプログラム．
	 *
	 *  本来はマルチスレッドを用いて並列プログラムにするが，ここで
	 *  は低い階層の処理から順番に記述し，下位階層の出力を上位階層
	 *  の出力によって上書きしていくことで擬似的に階層化している．
	 *************************************************************/

	if(_WEEK_ == 1)
	{
		/* 1週目：《本能的反応》*/
		ai_common_settings_sa(&sa);
		sa_main(&sa);
	}
	else if(_WEEK_ == 2)
	{
		/* 2週目：《学習反応》 */
		ai_common_settings_rl(&rl);
		rl_main(&rl);
	}
	else if(_WEEK_ == 3)
	{
		/* 3週目：《熟考》 */
		ai_common_settings_ps(&ps);
		ps_main(&ps);
	}
	else if(_WEEK_ == 4)
	{
		/* 4週目：《内省的思考》 */
		ai_common_settings_bi(&bi);
		bi_main(&bi);
	}

	/* 後処理 */
	epuck_move(0);
	ai_printf("\n===================================\n", epuck_energyEnd());
	ai_printf("Total points: %d\n", ai_agent_get_state()->point);
	ai_printf("Survival time: %lu\n", epuck_energyEnd());
	ai_printf("\n===================================\n", epuck_energyEnd());
	ai_printf("\nPress Enter key to quit.\n");
	comm_closePort();

	ai_agent_finalize();

	emstate = ems_thread_terminated;
}


/* コンソールウィンドウ上でキー操作が行われた時に呼び出される関数 */
void ai_main_epuck_keydown_callback(int key)
{
#ifdef MINGW
	DWORD threadID;
#else
	pthread_t thread;
	pthread_attr_t thread_attr;
#endif

	/* 短時間に連続して呼び出される場合があるので、一度キー入力を処理した後は少なくとも0.5秒待つ */
	if(ai_main_epuck_get_time_elapsed() < .5)
		return;
	ai_main_epuck_update_time();

	if(emstate == ems_init)
	{
		/*
		 * ai_main_epuck_main関数からはプログラム終了まで帰ってこられないので別スレッドで実行する
		 * メインスレッドはコンソールウィンドウを管理するため（FLTKの管理下にあるため）直ちにリターンする
		 */
#ifdef MINGW
		if(!CreateThread(NULL, 0, ai_main_epuck_thread_proc, NULL, 0, &threadID))
		{
			ai_printf("Can't create thread.\n\nPress Enter key to quit.\n");
			emstate = ems_thread_terminated;
		}
		else
			emstate = ems_thread_created;
#else
		pthread_attr_init(&thread_attr);
		pthread_attr_setdetachstate(&thread_attr, PTHREAD_CREATE_DETACHED);
		if(pthread_create(&thread, &thread_attr, ai_main_epuck_thread_proc, NULL))
		{
			ai_printf("Can't create thread.\n\nPress Enter key to quit.\n");
			emstate = ems_thread_terminated;
		}
		else
			emstate = ems_thread_created;
		pthread_attr_destroy(&thread_attr);
#endif
	}
	else if(emstate == ems_thread_terminated && key == 0xFF0D)
		libai_console_close();
	/* emstate == ems_thread_created の時はキー入力を受け付ける必要がないのでやることなし */
}


/* 経過時間を取得 */
double ai_main_epuck_get_time_elapsed(void)
{
	return get_time() - prev_time;
}


/* 時間を更新 */
void ai_main_epuck_update_time(void)
{
	prev_time = get_time();
}


/* 初期化 */
void ai_initialize(void)
{
	ai_finalize();

	if(!_atexit_ai_finalize)
	{
		ATEXIT(ai_finalize);
		_atexit_ai_finalize = 1;
	}

	ai_print_initialize();
	rand_initialize();
}


/* 終了処理 */
ATEXIT_TYPE ai_finalize(void)
{
	rand_finalize();
	ai_print_finalize();

	ATEXIT_RETURN(0);
}


/* コースファイル名を取得 */
const char *ai_get_course_file_name(const char *fn)
{
	static char file_name[256];
	sprintf(file_name, "../simulator/%s", fn);
	return file_name;
}


/* ルールベースファイル名を取得 */
const char *ai_get_production_rule_file_name(const char *fn)
{
	static char file_name[256];
	sprintf(file_name, "../rulebase/%s", fn);
	return file_name;
}


/* sa_settings の共通設定 */
void ai_common_settings_sa(sa_settings *settings)
{
	memset(settings, 0, sizeof(*settings));
	settings->course_file_name = ai_get_course_file_name(_COURSE_FILE_); /* コースを記述したファイルの名前 */
}

/* rl_settings の共通設定 */
void ai_common_settings_rl(rl_settings *settings)
{
	memset(settings, 0, sizeof(*settings));
	settings->course_file_name = ai_get_course_file_name(_COURSE_FILE_); /* コースを記述したファイルの名前 */
	settings->n_episodes = (_RL_NUM_EPISODES_); /* エピソード数 */
	settings->alpha = (_RL_ALPHA_); /* 学習率 */
	settings->gamma = (_RL_GAMMA_); /* 割引率 */
	settings->tau = (_RL_TAU_); /* ソフトマックス法（ボルツマン選択）の温度 */
	settings->seed = (_RL_SEED_); /* 乱数のシード値 */
}


/* ps_settings の共通設定 */
void ai_common_settings_ps(ps_settings *settings)
{
	static int strategy[1];
	strategy[0] = _PS_CONFLICT_RESOLUTION_STRATEGY_;
	memset(settings, 0, sizeof(*settings));
	settings->course_file_name = ai_get_course_file_name(_COURSE_FILE_); /* コースを記述したファイルの名前 */
	settings->production_rule_file_name = ai_get_production_rule_file_name(_PS_RULE_BASE_FILE_); /* プロダクションルールを記述したファイルの名前 */
	settings->conflict_resolution_strategy = strategy; /* 競合解消戦略 */
	settings->num_conflict_resolution_strategies = 1; /* 競合解消戦略の数 */
	settings->seed = (_PS_SEED_); /* 乱数のシード値 */
	settings->always_select_user_defined_action = 1; /* ユーザ定義の行動を常に選択する（競合解消の対象としないようにする）か */
}


/* bi_settings の共通設定 */
void ai_common_settings_bi(bi_settings *settings)
{
	memset(settings, 0, sizeof(*settings));
	settings->course_file_name = ai_get_course_file_name(_COURSE_FILE_); /* コースを記述したファイルの名前 */
	settings->production_rule_file_name = ai_get_production_rule_file_name(_BI_RULE_BASE_FILE_); /* プロダクションルールを記述したファイルの名前 */
	settings->conflict_resolution_strategy = _BI_CONFLICT_RESOLUTION_STRATEGY_; /* 競合解消戦略 */
	settings->num_conflict_resolution_strategies = _BI_NUM_CONFLICT_RESOLUTION_STRATEGY_; /* 競合解消戦略の数 */
	settings->alpha = _BI_ALPHA_; /* ベータ分布のαの値 */
	settings->beta = _BI_BETA_; /* ベータ分布のβの値 */
	settings->criterion = _BI_CRITERION_; /* 信頼度更新基準（bi_cri_mean：平均値，bi_cri_mode：最頻値） */
	settings->epsilon = (_BI_EPSILON_); /* ε-greedy法のεの値 */
	settings->seed = (_BI_SEED_); /* 乱数のシード値 */
	settings->always_select_user_defined_action = 1; /* ユーザ定義の行動を常に選択する（競合解消の対象としないようにする）か */
	settings->do_not_write_confidence_on_default_strategy = 1; /* 競合解消戦略で競合が解消できずランダムにルールを選択する（デフォルトの）方法が使われた場合は信頼度のファイルを更新しないようにするか */
}
