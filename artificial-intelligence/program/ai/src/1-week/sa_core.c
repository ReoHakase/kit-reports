#include "sa_core.h"

int sa_main_initialize(const sa_settings *settings)
{
	sa_main_finalize();

	if(!_atexit_sa_main_finalize)
	{
		ATEXIT(sa_main_finalize);
		_atexit_sa_main_finalize = 1;
	}

	ai_course_initialize();
	ai_agent_initialize();

	if(!ai_course_read(settings->course_file_name))
		return 0;	/* コースを読み込めなかった場合は初期化失敗 */

	ai_agent_initialize_state();
	ai_agent_get_state()->actuator.type = ACT_STOP;
	ai_agent_get_state()->sensor.img = MK_NONE;

	return 1;
}

ATEXIT_TYPE sa_main_finalize(void)
{
	ai_agent_finalize();
	ai_course_finalize();
	ATEXIT_RETURN(0);
}

int sa_main_step(void)
{
	return sa_act(NULL);
}

/* e-puckの行動をシミュレートする */
void simulate_epuck_action(Actuator *previous, Actuator *current)
{
	switch (current->type) {
	    case ACT_CRUISE:
	    if(_PRINT_AGENT_ACTIONS_)
	    	ai_printf("Action: Move forward\n");
	    ai_agent_sa_move_forward();
		break;
	    case ACT_TURN_L:
	    if(_PRINT_AGENT_ACTIONS_)
	    	ai_printf("Action: Turn left\n");
	    ai_agent_sa_turn_left();
		break;
	    case ACT_TURN_R:
	    if(_PRINT_AGENT_ACTIONS_)
	    	ai_printf("Action: Turn right\n");
	    ai_agent_sa_turn_right();
		break;
	    case ACT_TURN_B:
	    if(_PRINT_AGENT_ACTIONS_)
	    	ai_printf("Action: Turn around\n");
	    ai_agent_sa_turn_around();
		break;
	    case ACT_STOP:
	    break;
	    default:
	    ai_printf("ERROR: Invalid action.\n");
	}

	memcpy(previous, current, sizeof(*current));
}

/* ランダムに進行方向を決定 */
int sa_random_direction(void)
{
	switch(RAND(3)) {
	case 0: return ACT_TURN_L;
	case 1: return ACT_TURN_R;
	case 2: return ACT_TURN_B;
	}
	return ACT_TURN_L;
}
