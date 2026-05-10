#include "ai_print.h"

#ifdef MINGW
#define _LOCK_ EnterCriticalSection(&cs)
#define _UNLOCK_ LeaveCriticalSection(&cs)
#else
#define _LOCK_ pthread_mutex_lock(&mutex)
#define _UNLOCK_ pthread_mutex_unlock(&mutex)
#endif

/* 初期化 */
void ai_print_initialize(void)
{
	ai_print_finalize();
	message_buffer = (char *)malloc(MESSAGE_BUFFER_SIZE * sizeof(char));
	*message_buffer = 0;
	message_buffer_ptr = message_buffer;
	if(!mutex_initialized)
	{
#ifdef MINGW
		InitializeCriticalSection(&cs);
#else
		pthread_mutex_init(&mutex, NULL);
#endif
		mutex_initialized = 1;
	}
	print_enabled = 1;
}

/* 終了処理 */
void ai_print_finalize(void)
{
	if(message_buffer)
	{
		free(message_buffer);
		message_buffer = NULL;
		message_buffer_ptr = NULL;
	}
	if(mutex_initialized)
	{
#ifdef MINGW
		DeleteCriticalSection(&cs);
#else
		pthread_mutex_destroy(&mutex);
#endif
		mutex_initialized = 0;
	}
}

/* 現在の状態を表示する */
void ai_print(int flags)
{
	if(!print_enabled)
		return;

	if(flags & ai_pri_action_num)
		ai_print_action_num();

	/* コースを表示する必要はないので使用不可 */
	/*
	if(flags & ai_pri_course)
		ai_print_course();
	*/

	if(flags & ai_pri_energy)
		ai_print_energy();

	if(flags & ai_pri_point)
		ai_print_point();

	if(flags & ai_pri_working_memory)
		ai_print_wm();

	if(flags & ai_pri_matched_rules)
		ai_print_matched_rules();

	if(flags & ai_pri_matched_user_defined_action_rules)
		ai_print_matched_user_defined_action_rules();

	if(flags & ai_pri_selected_rule)
		ai_print_selected_rule();

	if(flags & ai_pri_cr_strategy)
		ai_print_conflict_resolution_strategy();

	if(flags & ai_pri_score)
		ai_print_score();

	if(flags & ai_pri_qvalue)
		ai_print_Qvalue();

	if(flags & ai_pri_cr_confidence)
		ai_print_conflict_resolution_confidence();

	if(flags & ai_pri_newline)
	{
		_LOCK_;
		strcpy(message_buffer_ptr, "\n");
		message_buffer_ptr += strlen("\n");
		_UNLOCK_;
	}
}


/* 表示の有効／無効を設定する */
void ai_print_enabled(int enabled)
{
	_LOCK_;
	print_enabled = enabled;
	_UNLOCK_;
}


/* 行動回数を表示する */
void ai_print_action_num(void)
{
	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		sprintf(message_buffer_ptr, "Action %d:\n", ai_agent_get_state()->total_actions + 1);
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* 残りエネルギーを表示する */
void ai_print_energy(void)
{
	int e1, e2;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		/*
		if(_USE_SIMULATOR_)
		{
			e1 = ai_agent_get_state()->energy;
			e2 = ai_agent_get_state()->action_count;
			if(e2)
			{
				--e1;
				e2 = ACTIONS_PER_ENERGY - e2;
			}
			sprintf(message_buffer_ptr, "Energy : %.1f\n", (double)e1 + (double)e2 / (double)ACTIONS_PER_ENERGY);
		}
		else
		*/
			sprintf(message_buffer_ptr, "Energy : %d\n", ai_agent_get_state()->energy);
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* 獲得ポイントを表示する */
void ai_print_point(void)
{
	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		sprintf(message_buffer_ptr, "Points : %d\n", ai_agent_get_state()->point);
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* ワーキングメモリの内容を表示する */
void ai_print_wm(void)
{
	int i, n;
	const ps_memory *mem;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		strcpy(message_buffer_ptr, "[Working memory]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);

		mem = ps_wm_get_user_memory();
		n = ps_wm_get_user_items();
		for(i=0;i<n;i++)
			ai_print_wm_item(mem + i);

		ai_print_flush();
	}
	_UNLOCK_;
}


/* ワーキングメモリの項目を表示する */
void ai_print_wm_item(const ps_memory *memory)
{
	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		switch(memory->type)
		{
		case ps_token_param:
			/*sprintf(message_buffer_ptr, "%s = %d\n", ps_token_get_desc(memory->type, memory->id), *(memory->value.p_value));*/
			break;
		case ps_token_user:
			sprintf(message_buffer_ptr, "%s\n", ps_token_get_desc(memory->type, memory->id));
			break;
		}
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* マッチしたルールを表示する */
void ai_print_matched_rules(void)
{
	int i;
	int n;
	const ps_rule * const *matched;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		n = ps_rule_get_matched_rule_num();
		matched = ps_rule_get_matched_rules();

		strcpy(message_buffer_ptr, n > 1 ? "[Matched rules]\n" : "[Matched rule]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);

		if(n)
		{
			for(i=0;i<n;i++)
				ps_rule_print_rule(matched[i]);
		}
		else
		{
			strcpy(message_buffer_ptr, "None\n");
			message_buffer_ptr += strlen(message_buffer_ptr);
		}
		ai_print_flush();
	}
	_UNLOCK_;
}

/* マッチしたユーザ定義の行動を含むルールを表示する */
void ai_print_matched_user_defined_action_rules(void)
{
	int i;
	int n, un;
	const ps_rule * const *matched;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		n = ps_rule_get_matched_rule_num();
		un = ps_rule_get_matched_user_defined_action_rule_num();
		matched = ps_rule_get_matched_rules();

		strcpy(message_buffer_ptr, un > 1 ? "[Matched user-defined actions]\n" : "[Matched user-defined action]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);

		if(un)
		{
			for(i=0;i<n;i++)
				ps_rule_print_user_defined_action_rule(matched[i]);
		}
		else
		{
			strcpy(message_buffer_ptr, "None\n");
			message_buffer_ptr += strlen(message_buffer_ptr);
		}
		ai_print_flush();
	}
	_UNLOCK_;
}

/* 選択されたルールを表示する */
void ai_print_selected_rule(void)
{
	const ps_rule *rule;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		strcpy(message_buffer_ptr, "[Selected rule]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);
		rule = ps_rule_get_selected_rule();
		if(rule)
			ps_rule_print_rule(rule);
		else
		{
			strcpy(message_buffer_ptr, "None\n");
			message_buffer_ptr += strlen(message_buffer_ptr);
		}
		ai_print_flush();
	}
	_UNLOCK_;
}


/* 競合解消戦略を表示する */
void ai_print_conflict_resolution_strategy(void)
{
	const ps_cr_strategy *strategy;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		strategy = ps_cr_get_selected_strategy();
		strcpy(message_buffer_ptr, "[Conflict resolution]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);
		/* sprintf(message_buffer_ptr, "Strategy #%d\n", strategy->id); */
		sprintf(message_buffer_ptr, "Strategy = %s\n", ps_cr_get_strategy_name(strategy->id));
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* 競合解消戦略の信頼度を表示する */
void ai_print_conflict_resolution_confidence(void)
{
	int i, j;
	int num;
	const ps_cr_strategy *strategies;
	const int *actual_id;

	if(!print_enabled)
		return;

	num = ps_cr_get_strategy_num();
	strategies = ps_cr_get_strategies();
	actual_id = bi_get_actual_id();

	_LOCK_;
	if(message_buffer_ptr)
	{
		strcpy(message_buffer_ptr, "[Certainty factor]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);

		for(i=0;i<num-1;i++)
		{
			for(j=0;j<num;j++)
			{
				if(actual_id[i] == strategies[j].id)
				{
					sprintf(message_buffer_ptr, "%s: %g (success = %d, failure = %d)\n", ps_cr_get_strategy_name(actual_id[i]), strategies[j].confidence, bi_get_success_counter(i), bi_get_failure_counter(i));
					message_buffer_ptr += strlen(message_buffer_ptr);
					break;
				}
			}
		}
		ai_print_flush();
	}
	_UNLOCK_;
}


/* スコアを表示する */
void ai_print_score(void)
{
	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		sprintf(message_buffer_ptr, "Score : %d\n", ai_agent_evaluate());
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* Q値表を表示する */
void ai_print_Qvalue(void)
{
	int n_actions, n_states;
    int s, a;
	const double * const *value;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		n_actions = rl_get_action_num();
		n_states = rl_get_state_num();
		value = rl_get_values();

		strcpy(message_buffer_ptr, "   ");
		message_buffer_ptr += strlen(message_buffer_ptr);
		for (a = 0; a < n_actions; a++)
		{
			sprintf(message_buffer_ptr, "   A-%d", a);
			message_buffer_ptr += strlen(message_buffer_ptr);
		}
		strcpy(message_buffer_ptr, "\n");
		message_buffer_ptr += strlen(message_buffer_ptr);
		for (s = 0; s < n_states; s++)
		{
			sprintf(message_buffer_ptr, "S-%d:", s);
			message_buffer_ptr += strlen(message_buffer_ptr);
			for (a = 0; a < n_actions; a++)
			{
				sprintf(message_buffer_ptr, " % .2f", value[s][a]);
				message_buffer_ptr += strlen(message_buffer_ptr);
			}
			strcpy(message_buffer_ptr, "\n");
			message_buffer_ptr += strlen(message_buffer_ptr);
		}
		ai_print_flush();
	}
	_UNLOCK_;
}


/* 行動を表示する */
void ai_print_action(int action_id)
{
	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		strcpy(message_buffer_ptr, "[Action]\n");
		message_buffer_ptr += strlen(message_buffer_ptr);
		switch(action_id)
		{
		case AI_ID_ACT_GO_FORWARD:
			strcpy(message_buffer_ptr, "Go forward\n");
			break;
		case AI_ID_ACT_TURN_LEFT:
			strcpy(message_buffer_ptr, "Turn left\n");
			break;
		case AI_ID_ACT_TURN_RIGHT:
			strcpy(message_buffer_ptr, "Turn right\n");
			break;
		case AI_ID_ACT_TURN_AROUND:
			strcpy(message_buffer_ptr, "Turn around\n");
			break;
		case AI_ID_ACT_TURN_AT_RANDOM:
			strcpy(message_buffer_ptr, "Turn at random\n");
			break;
		case AI_ID_ACT_ACT_AT_RANDOM:
			strcpy(message_buffer_ptr, "Act at random\n");
			break;
		}
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* メッセージを表示する */
void ai_printf(const char *format, ...)
{
	va_list ap;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		va_start(ap, format);
		vsprintf(message_buffer_ptr, format, ap);
		va_end(ap);
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* メッセージを表示する（e-puck関連のソースファイル内の fprintf を ai_printf に置換するために使用） */
void ai_fprintf(FILE *stream, const char *format, ...)
{
	va_list ap;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		va_start(ap, format);
		vsprintf(message_buffer_ptr, format, ap);
		va_end(ap);
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* メッセージを表示する（現状では ai_printf と同一） */
void ai_print_error(const char *format, ...)
{
	va_list ap;

	if(!print_enabled)
		return;

	_LOCK_;
	if(message_buffer_ptr)
	{
		va_start(ap, format);
		vsprintf(message_buffer_ptr, format, ap);
		va_end(ap);
		message_buffer_ptr += strlen(message_buffer_ptr);
		ai_print_flush();
	}
	_UNLOCK_;
}


/* （e-puck動作前に発生した）致命的なエラーを表示する */
void ai_print_fatal_error(const char *format, ...)
{
	va_list ap;
	char buf[1024];

	va_start(ap, format);
	vsprintf(buf, format, ap);
	va_end(ap);
	MessageBox(NULL, buf, NULL, MB_OK | MB_ICONEXCLAMATION);
}


/* メッセージを得る */
#if 0
const char *ai_print_get_message(void)
{
	return message_buffer;
}
#else
void ai_print_get_message(ai_print_message_processing_callback callback, void *arg, int clear_message)
{
	_LOCK_;
	callback(message_buffer, arg);
	if(clear_message)
	{
		message_buffer_ptr = message_buffer;
		*message_buffer_ptr = 0;
	}
	_UNLOCK_;
}
#endif


/* メッセージをクリアする */
void ai_print_clear_message(void)
{
	_LOCK_;
	if(message_buffer)
	{
		message_buffer_ptr = message_buffer;
		*message_buffer_ptr = 0;
	}
	_UNLOCK_;
}


/* （実機で使用）メッセージをコンソールに送る */
void ai_print_flush(void)
{
	if(_USE_EPUCK_)
		libai_console_notify_message();
}


/* シミュレータで一括実行をしている際に実験結果を表示するために呼ぶ関数 */
void ai_print_result(void)
{
	ai_print_enabled(1);
}
