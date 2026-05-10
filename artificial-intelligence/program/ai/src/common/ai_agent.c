#include "ai_agent.h"

/* 初期化 */
void ai_agent_initialize(void)
{
}


/* 終了処理 */
void ai_agent_finalize(void)
{
}


/* e-puck の状態の初期化 */
void ai_agent_initialize_state()
{
	if(_USE_SIMULATOR_)
	{
		int i;
		ai_course_info info;

		/*
		ai_course_get_init_pos(&state.x, &state.y);
		i = RAND(4);
		switch(i)
		{
		case 0:
			state.way = ai_way_north; break;
		case 1:
			state.way = ai_way_south; break;
		case 2:
			state.way = ai_way_east; break;
		case 3:
			state.way = ai_way_west; break;
		}
		*/
		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
		state.movable_flags = ai_course_get_movable_flags(&state);
		state.energy = _INITIAL_ENERGY_;
		state.point = 0;
		state.actions_after_energy = 0;
		state.actions_after_point = 0;
		state.added_energy = 0;
		state.markers_in_a_row = 0;
		state.turns_in_a_row = 0;
		state.prev_marker = ai_marker_na;
		state.prev_turn = ai_way_na;
		state.turn = ai_way_na;
		state.prev_action = ai_action_no_action;
		for(i=0;i<NUM_HISTORY;i++)
		{
			state.action_history[i] = ai_action_no_action;
			state.marker_history[i] = ai_marker_na;
			state.turn_history[i] = ai_way_na;
		}
		state.total_actions = 0;
		state.is_going_forward = 0;
		state.action_count = 0;
		state.halted = 0;
	}
	else if(_USE_EPUCK_)
	{
		memset(&state, 0, sizeof(state));
		state.energy = _INITIAL_ENERGY_;
		state.actuator.type = ACT_CRUISE;
		state.actuator_prev.type = ACT_CRUISE;
	}

	memset(&s_state, 0, sizeof(s_state));
	s_state.get_direction = ai_subsumption_default_get_direction;
	s_state.exit = ai_subsumption_default_exit;
}


/* 現在の状態を取得 */
ai_agent *ai_agent_get_state(void)
{
	return &state;
}


/* アクションを実行 */
void ai_agent_act(ps_action action)
{
	int n;
	int is_going_forward;

	if(action.type == ps_token_action)
	{
		if(_USE_EPUCK_)
			is_going_forward = 0;
		state.turn = ai_way_na;
		switch(action.id)
		{
		case AI_ID_ACT_GO_FORWARD:
			ai_agent_go_forward();
			if(_USE_EPUCK_)
				is_going_forward = 1;
			break;
		case AI_ID_ACT_TURN_LEFT:
			ai_agent_turn_left();
			break;
		case AI_ID_ACT_TURN_RIGHT:
			ai_agent_turn_right();
			break;
		case AI_ID_ACT_TURN_AROUND:
			ai_agent_turn_around();
			break;
		case AI_ID_ACT_TURN_AT_RANDOM:
			n = RAND(3);
			if(n == 0)
				ai_agent_turn_left();
			else if(n == 1)
				ai_agent_turn_right();
			else
				ai_agent_turn_around();
			break;
		case AI_ID_ACT_ACT_AT_RANDOM:
			n = RAND(4);
			if(n == 0)
			{
				ai_agent_go_forward();
				if(_USE_EPUCK_)
					is_going_forward = 1;
			}
			else if(n == 1)
				ai_agent_turn_left();
			else if(n == 2)
				ai_agent_turn_right();
			else
				ai_agent_turn_around();
			break;
		case AI_ID_ACT_HALT:
			ai_agent_halt();
			return;
		default:
			ai_agent_abort();
			return;
		}
	}
	else
	{
		ai_agent_abort();
		return;
	}

	if(_USE_EPUCK_)
	{
		if(!is_going_forward)
			ai_agent_go_forward();
	}

	ai_agent_recognize_marker();
	ai_agent_update();
}


/* 転向 */
void ai_agent_turn(int action)
{
	switch(action)
	{
	case rl_state_left:
		ai_agent_turn_left();
		break;
	case rl_state_right:
		ai_agent_turn_right();
		break;
	default: /* case rl_state_backward: */
		ai_agent_turn_around();
		break;
	}

	ai_agent_update();
}


/* 壁に（シミュレータの場合は壁か床のマーカに）当たるまで直進 */
void ai_agent_move_forward(int init)
{
	if(_USE_SIMULATOR_)
	{
		const ai_course * const *course;
		int count;
		ai_course_info info;

		course = ai_course_get_course();
		count = 0;
		switch(state.way)
		{
		case ai_way_north:
			while(state.y > 0 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y - 1][state.x].type))
			{
				--state.y;
				++count;
			}
			break;
		case ai_way_south:
			while(state.y < ai_course_get_height() - 1 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y + 1][state.x].type))
			{
				++state.y;
				++count;
			}
			break;
		case ai_way_east:
			while(state.x < ai_course_get_width() - 1 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y][state.x + 1].type))
			{
				++state.x;
				++count;
			}
			break;
		default: /* case ai_way_west: */
			while(state.x > 0 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y][state.x - 1].type))
			{
				--state.x;
				++count;
			}
			break;
		}
		state.movable_flags = ai_course_get_movable_flags(&state);
		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
		if(!init)
		{
			while(count)
			{
				++state.total_actions;
				++state.action_count;
				if(state.total_actions >= _MAX_ACTION_NUM_)
				{
					state.halted = 1;
					break;
				}
				else if(state.action_count >= ACTIONS_PER_ENERGY)
				{
					state.action_count = 0;
					if(--state.energy == 0)
					{
						state.halted = 1;
						break;
					}
				}
				--count;
			}
		}
		ai_agent_update();
	}
	else if(_USE_EPUCK_)
	{
		s_state.survey_state = 0;
		s_state.p_survey_state = 0;
		s_state.exit = ai_agent_go_forward_subsumption_exit;
		sa_act(&s_state);
	}
}


int ai_agent_is_floor_blank(const ai_course * const *course)
{
	if(IS_FLOOR_BLANK(course[state.y][state.x].type))
		return 1;
	if(GET_LAST_MARKER_RECOGNITION_TIME_FLOOR(state.x, state.y) == NOT_RECOGNIZED)
		return 0;
	if(GET_LAST_MARKER_RECOGNITION_TIME_FLOOR(state.x, state.y) >= state.total_actions - 1)
		return 1;
	return 0;
}

/* １ステップ分直進（シミュレータ用） */
void ai_agent_sa_move_forward(void)
{
	if(_USE_SIMULATOR_)
	{
		const ai_course * const *course;
		ai_course_info info;

		course = ai_course_get_course();
		switch(state.way)
		{
		case ai_way_north:
			if(state.y > 0 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y - 1][state.x].type))
				--state.y;
			break;
		case ai_way_south:
			if(state.y < ai_course_get_height() - 1 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y + 1][state.x].type))
				++state.y;
			break;
		case ai_way_east:
			if(state.x < ai_course_get_width() - 1 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y][state.x + 1].type))
				++state.x;
			break;
		default: /* case ai_way_west: */
			if(state.x > 0 && IS_FLOOR_BLANK(course[state.y][state.x].type) && IS_FRONT_COURSE_BLANK(course[state.y][state.x - 1].type))
				--state.x;
		}
		state.movable_flags = ai_course_get_movable_flags(&state);
		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;

		/* 無限ループ防止のため、移動していなくても行動したことにしてエネルギーを減らす */
		++state.total_actions;
		++state.action_count;
		if(state.total_actions >= _MAX_ACTION_NUM_)
			state.halted = 1;
		else if(state.action_count >= ACTIONS_PER_ENERGY)
		{
			state.action_count = 0;
			if(--state.energy == 0)
				state.halted = 1;
		}

		//ai_agent_update();
	}
}

/* 左折（シミュレータ用） */
void ai_agent_sa_turn_left(void)
{
	ai_course_info info;

	if(_USE_SIMULATOR_)
	{
		switch(state.way)
		{
		case ai_way_north:
			state.way = ai_way_west;
			state.turn = ai_way_west;
			break;
		case ai_way_south:
			state.way = ai_way_east;
			state.turn = ai_way_east;
			break;
		case ai_way_east:
			state.way = ai_way_north;
			state.turn = ai_way_north;
			break;
		default: /* case ai_way_west: */
			state.way = ai_way_south;
			state.turn = ai_way_south;
			break;
		}
		state.prev_action = ai_action_turn_left;

		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
	}
}


/* 右折（シミュレータ用） */
void ai_agent_sa_turn_right(void)
{
	ai_course_info info;

	if(_USE_SIMULATOR_)
	{
		switch(state.way)
		{
		case ai_way_north:
			state.way = ai_way_east;
			state.turn = ai_way_east;
			break;
		case ai_way_south:
			state.way = ai_way_west;
			state.turn = ai_way_west;
			break;
		case ai_way_east:
			state.way = ai_way_south;
			state.turn = ai_way_south;
			break;
		default: /* case ai_way_west: */
			state.way = ai_way_north;
			state.turn = ai_way_north;
			break;
		}
		state.prev_action = ai_action_turn_right;

		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
	}
}


/* Uターン（シミュレータ用） */
void ai_agent_sa_turn_around(void)
{
	ai_course_info info;

	if(_USE_SIMULATOR_)
	{
		switch(state.way)
		{
		case ai_way_north:
			state.way = ai_way_south;
			state.turn = ai_way_south;
			break;
		case ai_way_south:
			state.way = ai_way_north;
			state.turn = ai_way_north;
			break;
		case ai_way_east:
			state.way = ai_way_west;
			state.turn = ai_way_west;
			break;
		default: /* case ai_way_west: */
			state.way = ai_way_east;
			state.turn = ai_way_east;
			break;
		}
		state.prev_action = ai_action_turn_around;

		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
	}
}

/* センサの状態を更新 */
int ai_agent_sa_recognize_marker(void)
{
	ai_course_info info;

	info = ai_course_get_front(&state);

	if(info.front == ai_course_blank)
		return MK_NONE;
	if(info.front == ai_course_energy)
		return MK_ENERGY;
	if(info.front == ai_course_point)
		return MK_POINT;
	/*
	if(info.front == ai_course_hint_energy_left)
		return MK_ENERGY_LEFT;
	if(info.front == ai_course_hint_energy_right)
		return MK_ENERGY_RIGHT;
	if(info.front == ai_course_hint_energy_backward)
		return MK_ENERGY_BACKWARD;
	if(info.front == ai_course_hint_point_left)
		return MK_POINT_LEFT;
	if(info.front == ai_course_hint_point_right)
		return MK_POINT_RIGHT;
	if(info.front == ai_course_hint_point_backward)
		return MK_POINT_BACKWARD;
	if(info.front == ai_course_wall)
		return MK_WALL;
	*/
	return MK_OTHERS;
}

/* 前進できるか（シミュレータ用） */
int ai_agent_can_move_forward(void)
{
	return (ai_course_get_movable_flags(&state) & MOVABLE_FORWARD) ? 1 : 0;
}

/* 左方向に移動できるか（シミュレータ用） */
int ai_agent_can_move_left(void)
{
	return (ai_course_get_movable_flags(&state) & MOVABLE_LEFT) ? 1 : 0;
}

/* 右方向に移動できるか（シミュレータ用） */
int ai_agent_can_move_right(void)
{
	return (ai_course_get_movable_flags(&state) & MOVABLE_RIGHT) ? 1 : 0;
}

/* 後方向に移動できるか（シミュレータ用） */
int ai_agent_can_move_backward(void)
{
	return (ai_course_get_movable_flags(&state) & MOVABLE_BACKWARD) ? 1 : 0;
}

/* 壁に（シミュレータの場合は壁か床のマーカに）当たるまで直進（強化学習用） */
void ai_agent_rl_move_forward(void)
{
	if(_USE_SIMULATOR_)
	{
		const ai_course * const *course;
		int count;
		ai_course_info info;

		course = ai_course_get_course();
		count = 0;
		switch(state.way)
		{
		case ai_way_north:
			while(state.y > 0 && ai_agent_is_floor_blank(course) && IS_FRONT_COURSE_BLANK(course[state.y - 1][state.x].type))
			{
				--state.y;
				++count;
			}
			break;
		case ai_way_south:
			while(state.y < ai_course_get_height() - 1 && ai_agent_is_floor_blank(course) && IS_FRONT_COURSE_BLANK(course[state.y + 1][state.x].type))
			{
				++state.y;
				++count;
			}
			break;
		case ai_way_east:
			while(state.x < ai_course_get_width() - 1 && ai_agent_is_floor_blank(course) && IS_FRONT_COURSE_BLANK(course[state.y][state.x + 1].type))
			{
				++state.x;
				++count;
			}
			break;
		default: /* case ai_way_west: */
			while(state.x > 0 && ai_agent_is_floor_blank(course) && IS_FRONT_COURSE_BLANK(course[state.y][state.x - 1].type))
			{
				--state.x;
				++count;
			}
			break;
		}
		state.movable_flags = ai_course_get_movable_flags(&state);
		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
		while(count)
		{
			++state.total_actions;
			++state.action_count;
			if(state.total_actions >= _MAX_ACTION_NUM_)
			{
				state.halted = 1;
				break;
			}
			else if(state.action_count >= ACTIONS_PER_ENERGY)
			{
				state.action_count = 0;
				if(--state.energy == 0)
				{
					state.halted = 1;
					break;
				}
			}
			--count;
		}
	}
	else if(_USE_EPUCK_)
	{
		s_state.survey_state = 0;
		s_state.p_survey_state = 0;
		s_state.exit = ai_agent_go_forward_subsumption_exit;
		sa_act(&s_state);
	}

	ai_agent_recognize_marker();
	ai_agent_update();
}


/* sa_act 関数でループから抜けるかどうかを判断する */
int ai_agent_go_forward_subsumption_exit(const subsumption_state *state)
{
	/* 直進中は壁から少し離れて止まった時点でループを抜ける */
	return state->survey_state == 2 || state->aborted;
}


/* １ステップ分直進 */
void ai_agent_go_forward(void)
{
	if(_USE_SIMULATOR_)
	{
		/* シミュレータの場合は１マス分直進する（床のマーカは考慮せず，前進できれば前進する） */
		const ai_course * const *course;

		course = ai_course_get_course();
		switch(state.way)
		{
		case ai_way_north:
			if(state.y > 0 && IS_FRONT_COURSE_BLANK(course[state.y - 1][state.x].type))
				--state.y;
			break;
		case ai_way_south:
			if(state.y < ai_course_get_height() - 1 && IS_FRONT_COURSE_BLANK(course[state.y + 1][state.x].type))
				++state.y;
			break;
		case ai_way_east:
			if(state.x < ai_course_get_width() - 1 && IS_FRONT_COURSE_BLANK(course[state.y][state.x + 1].type))
				++state.x;
			break;
		default: /* case ai_way_west: */
			if(state.x > 0 && IS_FRONT_COURSE_BLANK(course[state.y][state.x - 1].type))
				--state.x;
			break;
		}
		state.prev_action = ai_action_go_forward;
	}
	else if(_USE_EPUCK_)
	{
		/* 実機の場合は壁に当るまで直進する */
		ai_agent_move_forward(0);
	}
}


/* sa_act 関数でループから抜けるかどうかを判断する（ai_agent_recognize_marker 関数用） */
int ai_agent_recognize_marker_subsumption_exit(const subsumption_state *state)
{
	/* 撮影とマーカ認識が完了したらループを抜ける */
	return state->survey_state == 3 || state->aborted;
}


/* 撮影とマーカの認識を行う */
void ai_agent_recognize_marker(void)
{
	ai_course_info info;
	info = ai_course_get_front(&state);
	state.front = info.front;
	state.floor = info.floor;
	state.is_going_forward = 0;
}


/* 撮影とマーカの認識を行う（包摂アーキテクチャでの処理） */
void ai_agent_recognize_marker_s(void)
{
	s_state.survey_state = 2;
	s_state.exit = ai_agent_recognize_marker_subsumption_exit;
	sa_act(&s_state);
}


/* sa_act 関数で進行方向を得る際に左に曲がるよう指示する */
int ai_agent_subsumption_get_direction_left(void)
{
	return ACT_TURN_L;
}


/* sa_act 関数で進行方向を得る際に右に曲がるよう指示する */
int ai_agent_subsumption_get_direction_right(void)
{
	return ACT_TURN_R;
}


/* sa_act 関数で進行方向を得る際に180ﾟ回転するよう指示する */
int ai_agent_subsumption_get_direction_backward(void)
{
	return ACT_TURN_B;
}


/* sa_act 関数でループから抜けるかどうかを判断する（ai_agent_turn_epuck 関数用） */
int ai_agent_turn_subsumption_exit(const subsumption_state *state)
{
	/* 方向転換が終わったらループを抜ける */
	return state->survey_state == 0 || state->aborted;
}


/* 方向転換（実機用）*/
void ai_agent_turn_epuck(int (*get_direction)(void))
{
	s_state.survey_state = 3;
	s_state.get_direction = get_direction;
	s_state.exit = ai_agent_turn_subsumption_exit;

	sa_act(&s_state);
}


/* 左折 */
void ai_agent_turn_left(void)
{
	if(_USE_SIMULATOR_)
	{
		switch(state.way)
		{
		case ai_way_north:
			state.way = ai_way_west;
			state.turn = ai_way_west;
			break;
		case ai_way_south:
			state.way = ai_way_east;
			state.turn = ai_way_east;
			break;
		case ai_way_east:
			state.way = ai_way_north;
			state.turn = ai_way_north;
			break;
		default: /* case ai_way_west: */
			state.way = ai_way_south;
			state.turn = ai_way_south;
			break;
		}
		state.prev_action = ai_action_turn_left;
	}
	else if(_USE_EPUCK_)
		ai_agent_turn_epuck(ai_agent_subsumption_get_direction_left);
}


/* 右折 */
void ai_agent_turn_right(void)
{
	if(_USE_SIMULATOR_)
	{
		switch(state.way)
		{
		case ai_way_north:
			state.way = ai_way_east;
			state.turn = ai_way_east;
			break;
		case ai_way_south:
			state.way = ai_way_west;
			state.turn = ai_way_west;
			break;
		case ai_way_east:
			state.way = ai_way_south;
			state.turn = ai_way_south;
			break;
		default: /* case ai_way_west: */
			state.way = ai_way_north;
			state.turn = ai_way_north;
			break;
		}
		state.prev_action = ai_action_turn_right;
	}
	else if(_USE_EPUCK_)
		ai_agent_turn_epuck(ai_agent_subsumption_get_direction_right);
}


/* Uターン */
void ai_agent_turn_around(void)
{
	if(_USE_SIMULATOR_)
	{
		switch(state.way)
		{
		case ai_way_north:
			state.way = ai_way_south;
			state.turn = ai_way_south;
			break;
		case ai_way_south:
			state.way = ai_way_north;
			state.turn = ai_way_north;
			break;
		case ai_way_east:
			state.way = ai_way_west;
			state.turn = ai_way_west;
			break;
		default: /* case ai_way_west: */
			state.way = ai_way_east;
			state.turn = ai_way_east;
			break;
		}
		state.prev_action = ai_action_turn_around;
	}
	else if(_USE_EPUCK_)
		ai_agent_turn_epuck(ai_agent_subsumption_get_direction_backward);
}


/* 停止 */
void ai_agent_halt(void)
{
	state.halted = 1;
	state.prev_action = ai_action_no_action;
}


/* 強制停止 */
void ai_agent_abort(void)
{
	state.halted = ABORTED;
	state.prev_action = ai_action_no_action;
}


/* 状態を更新 */
void ai_agent_update(void)
{
	int score;
	int energy_full = 0;

	/* 以下のコードは ai_agent_recognize_marker 関数に移設 */
	/*
	state.front = ai_course_get_front(&state);
	state.is_going_forward = 0;
	*/

	if(state.front == ai_course_wall)
	{
		if(state.prev_course == ai_course_hint_energy_left || state.prev_course == ai_course_hint_energy_right || state.prev_course == ai_course_hint_energy_backward || state.prev_course == ai_course_hint_point_left || state.prev_course == ai_course_hint_point_right || state.prev_course == ai_course_hint_point_backward)
		{
			state.point -= 10;
			if(state.point < 0)
				state.point = 0;
			ai_printf("Wall after direction marker: -10 point.\n");
		}
	}

	if(state.front == ai_course_point || ((state.front == ai_course_blank || state.front == ai_course_wall) && state.floor == ai_course_point))
	{
		if(_USE_EPUCK_)
		{
			/* 以下のコードは sa_act 関数内の「マーカ処理」の部分で実行される */
			/* state.point += 10; */
		}
		else if(_USE_SIMULATOR_)
		{
			score = ai_course_get_point(&state);
			state.point += score;
			ai_course_update_last_point_recognition_time(&state);
			ai_printf("Point get!\n");
		}
		if(state.prev_marker == ai_marker_point)
			++state.markers_in_a_row;
		else
			state.markers_in_a_row = 1;
		state.prev_marker = ai_marker_point;
		state.actions_after_point = 0;
		memmove(state.marker_history + 1, state.marker_history, (NUM_HISTORY - 1) * sizeof(state.marker_history[0]));
		state.marker_history[0] = ai_marker_point;
	}
	else if(state.front == ai_course_energy || ((state.front == ai_course_blank || state.front == ai_course_wall) && state.floor == ai_course_energy))
	{
		if(_USE_SIMULATOR_)
		{
			if(state.energy < _MAX_ENERGY_)
				++state.energy;
			else
			{
				state.action_count = 0;
				energy_full = 1;
			}
			ai_printf("Energy has been supplied.\n");
		}
		else if(_USE_EPUCK_)
		{
			/* 以下のコードは sa_act 関数内の「マーカ処理」の部分で実行される */
			/* epuck_energySupply(1); */
		}
		++state.added_energy;

		if(state.prev_marker == ai_marker_energy)
			++state.markers_in_a_row;
		else
			state.markers_in_a_row = 1;
		state.prev_marker = ai_marker_energy;
		state.actions_after_energy = 0;
		memmove(state.marker_history + 1, state.marker_history, (NUM_HISTORY - 1) * sizeof(state.marker_history[0]));
		state.marker_history[0] = ai_marker_energy;
	}
	if(_USE_SIMULATOR_)
	{
		if((state.front != ai_course_blank && state.front != ai_course_wall) || state.floor != ai_course_blank)
		{
			ai_course_update_last_marker_recognition_time(&state);
		}

		if(state.turn != ai_way_na)
		{
			if(state.turn == state.prev_turn)
				++state.turns_in_a_row;
			state.prev_turn = state.turn;
			memmove(state.turn_history + 1, state.turn_history, (NUM_HISTORY - 1) * sizeof(state.turn_history[0]));
			state.turn_history[0] = state.turn;
		}
		memmove(state.action_history + 1, state.action_history, (NUM_HISTORY - 1) * sizeof(state.action_history[0]));
	}
	else if(_USE_EPUCK_)
	{
		/* 未実装 */
	}

	state.movable_flags = ai_course_get_movable_flags(&state);
	++state.total_actions;

	if(_USE_SIMULATOR_)
	{
		if(!energy_full)
			++state.action_count;
		if(state.total_actions >= _MAX_ACTION_NUM_)
			state.halted = 1;
		else if(state.action_count >= ACTIONS_PER_ENERGY)
		{
			state.action_count = 0;
			if(--state.energy == 0)
				state.halted = 1;
		}
	}

	state.prev_course = state.front;
}

/* ポイントを付与（1週目シミュレータ用） */
void ai_agent_sa_add_point(void)
{
	int score;

	score = ai_course_get_point(&state);
	state.point += score;
	ai_course_update_last_point_recognition_time(&state);
	ai_printf("Point get!\n");
	if(state.prev_marker == ai_marker_point)
		++state.markers_in_a_row;
	else
		state.markers_in_a_row = 1;
	state.prev_marker = ai_marker_point;
	state.actions_after_point = 0;
	memmove(state.marker_history + 1, state.marker_history, (NUM_HISTORY - 1) * sizeof(state.marker_history[0]));
	state.marker_history[0] = ai_marker_point;
}

/* エネルギーを補充（1週目シミュレータ用） */
void ai_agent_sa_add_energy(void)
{
	if(state.energy < _MAX_ENERGY_)
		++state.energy;
	else
		state.action_count = 0;
	ai_printf("Energy has been supplied.\n");
	++state.added_energy;

	if(state.prev_marker == ai_marker_energy)
		++state.markers_in_a_row;
	else
		state.markers_in_a_row = 1;
	state.prev_marker = ai_marker_energy;
	state.actions_after_energy = 0;
	memmove(state.marker_history + 1, state.marker_history, (NUM_HISTORY - 1) * sizeof(state.marker_history[0]));
	state.marker_history[0] = ai_marker_energy;
}

/* 状態を更新 */
void ai_agent_sa_update(void)
{
	/*int score;*/
	int energy_full = 0;
	ai_course_info info;

	if(_USE_SIMULATOR_)
	{
		/* 以下は ai_agent_sa_add_point, ai_agent_sa_add_energy を呼び出すことにより実行する */
		/*
		if(state.front == ai_course_point || ((state.front == ai_course_blank || state.front == ai_course_wall) && state.floor == ai_course_point))
		{
			score = ai_course_get_point(&state);
			state.point += score;
			ai_course_update_last_point_recognition_time(&state);
			ai_printf("Point get!\n");
			if(state.prev_marker == ai_marker_point)
				++state.markers_in_a_row;
			else
				state.markers_in_a_row = 1;
			state.prev_marker = ai_marker_point;
			state.actions_after_point = 0;
			memmove(state.marker_history + 1, state.marker_history, (NUM_HISTORY - 1) * sizeof(state.marker_history[0]));
			state.marker_history[0] = ai_marker_point;
		}
		else if(state.front == ai_course_energy || ((state.front == ai_course_blank || state.front == ai_course_wall) && state.floor == ai_course_energy))
		{
			if(state.energy < _MAX_ENERGY_)
				++state.energy;
			else
			{
				state.action_count = 0;
				energy_full = 1;
			}
			ai_printf("Energy has been supplied.\n");
			++state.added_energy;

			if(state.prev_marker == ai_marker_energy)
				++state.markers_in_a_row;
			else
				state.markers_in_a_row = 1;
			state.prev_marker = ai_marker_energy;
			state.actions_after_energy = 0;
			memmove(state.marker_history + 1, state.marker_history, (NUM_HISTORY - 1) * sizeof(state.marker_history[0]));
			state.marker_history[0] = ai_marker_energy;
		}
		*/
		if(state.front == ai_course_energy || ((state.front == ai_course_blank || state.front == ai_course_wall) && state.floor == ai_course_energy))
		{
			if(state.energy >= _MAX_ENERGY_)
				energy_full = 1;
		}

		if((state.front != ai_course_blank && state.front != ai_course_wall) || state.floor != ai_course_blank)
		{
			ai_course_update_last_marker_recognition_time(&state);
		}

		if(state.turn != ai_way_na)
		{
			if(state.turn == state.prev_turn)
				++state.turns_in_a_row;
			state.prev_turn = state.turn;
			memmove(state.turn_history + 1, state.turn_history, (NUM_HISTORY - 1) * sizeof(state.turn_history[0]));
			state.turn_history[0] = state.turn;
		}
		memmove(state.action_history + 1, state.action_history, (NUM_HISTORY - 1) * sizeof(state.action_history[0]));

		state.movable_flags = ai_course_get_movable_flags(&state);
		++state.total_actions;

		if(!energy_full)
			++state.action_count;
		if(state.total_actions >= _MAX_ACTION_NUM_)
			state.halted = 1;
		else if(state.action_count >= ACTIONS_PER_ENERGY)
		{
			state.action_count = 0;
			if(--state.energy == 0)
				state.halted = 1;
		}

		state.prev_course = state.front;
/*
		info = ai_course_get_front(&state);
		state.front = info.front;
		state.floor = info.floor;
*/
		ai_print(ai_pri_energy | ai_pri_point);
		if(ai_agent_is_out_of_energy())
			ai_printf("Out of energy.\n");
		else if(ai_agent_is_exhausted())
			ai_printf("No more action.\n");
	}
}


/* 停止したか */
int ai_agent_is_halted(void)
{
	return state.halted != 0;
}


/* 強制停止されたか */
int ai_agent_is_aborted(void)
{
	return state.halted == ABORTED;
}


/* エネルギー切れか（強化学習で使用） */
int ai_agent_is_out_of_energy(void)
{
	return state.halted && state.energy == 0;
}


/* 行動可能回数が尽きたか */
int ai_agent_is_exhausted(void)
{
	return state.halted && state.total_actions >= _MAX_ACTION_NUM_;
}


/* スコアを取得 */
int ai_agent_evaluate(void)
{
	/* return state.total_actions + state.point * 20; */
	return state.point;
}


/* 正面に何もないか */
int ai_agent_is_front_blank(void)
{
	return state.front == ai_course_blank ? 1 : 0;
}


/* 正面が壁か */
int ai_agent_is_front_wall(void)
{
	return state.front == ai_course_wall ? 1 : 0;
}


/* 正面がエネルギーマーカか */
int ai_agent_is_front_energy(void)
{
	return state.front == ai_course_energy ? 1 : 0;
}


/* 正面がエネルギーマーカが左にあることを示すマーカか */
int ai_agent_is_front_energy_hint_left(void)
{
	return state.front == ai_course_hint_energy_left ? 1 : 0;
}


/* 正面がエネルギーマーカが右にあることを示すマーカか */
int ai_agent_is_front_energy_hint_right(void)
{
	return state.front == ai_course_hint_energy_right ? 1 : 0;
}


/* 正面がエネルギーマーカが後ろにあることを示すマーカか */
int ai_agent_is_front_energy_hint_backward(void)
{
	return state.front == ai_course_hint_energy_backward ? 1 : 0;
}


/* 正面がポイントマーカか */
int ai_agent_is_front_point(void)
{
	return state.front == ai_course_point ? 1 : 0;
}


/* 正面がポイントマーカが左にあることを示すマーカか */
int ai_agent_is_front_point_hint_left(void)
{
	return state.front == ai_course_hint_point_left ? 1 : 0;
}


/* 正面がポイントマーカが右にあることを示すマーカか */
int ai_agent_is_front_point_hint_right(void)
{
	return state.front == ai_course_hint_point_right ? 1 : 0;
}


/* 正面がポイントマーカが後ろにあることを示すマーカか */
int ai_agent_is_front_point_hint_backward(void)
{
	return state.front == ai_course_hint_point_backward ? 1 : 0;
}


/* 現在の進行方向は北方向か */
int ai_agent_is_way_north(void)
{
	if(_USE_SIMULATOR_)
		return state.way == ai_way_north;
	return 0;
}


/* 現在の進行方向は南方向か */
int ai_agent_is_way_south(void)
{
	if(_USE_SIMULATOR_)
		return state.way == ai_way_south;
	return 0;
}


/* 現在の進行方向は東方向か */
int ai_agent_is_way_east(void)
{
	if(_USE_SIMULATOR_)
		return state.way == ai_way_east;
	return 0;
}


/* 現在の進行方向は西方向か */
int ai_agent_is_way_west(void)
{
	if(_USE_SIMULATOR_)
		return state.way == ai_way_west;
	return 0;
}


/* 正面に進入可能か */
int ai_agent_is_forward_empty(void)
{
	return (state.movable_flags & MOVABLE_FORWARD) ? 1 : 0;
}


/* 後ろに進入可能か */
int ai_agent_is_backward_empty(void)
{
	return (state.movable_flags & MOVABLE_BACKWARD) ? 1 : 0;
}


/* 左側に進入可能か */
int ai_agent_is_left_empty(void)
{
	return (state.movable_flags & MOVABLE_LEFT) ? 1 : 0;
}


/* 右側に進入可能か */
int ai_agent_is_right_empty(void)
{
	return (state.movable_flags & MOVABLE_RIGHT) ? 1 : 0;
}


/* 正面（シミュレータの場合は正面または床）にあるものを取得：強化学習で使用 */
int ai_agent_rl_find(void)
{
	ai_course_value cv = state.floor != ai_course_blank ? state.floor : state.front;
	if(cv == ai_course_hint_energy_left || cv == ai_course_hint_point_left)
		return MARKER_LEFT;
	if(cv == ai_course_hint_energy_right || cv == ai_course_hint_point_right)
		return MARKER_RIGHT;
	if(cv == ai_course_hint_energy_backward || cv == ai_course_hint_point_backward)
		return MARKER_BACKWARD;
	if(cv == ai_course_energy)
		return ENERGY;
	if(cv == ai_course_point)
		return POINT;
	return MARKER_WALL;
}


/* 初期位置に戻す */
void ai_agent_set_init_pos(void)
{
	state.x = state.initx;
	state.y = state.inity;
	state.way = state.initway;
}


/* （実機用）ポイントを加算する */
void ai_agent_add_point(void)
{
	if(!state.marker_processed)
	{
		state.point += 10;
		ai_printf("Point get! (total:%d)\n", state.point);
		state.marker_processed = 1;
	}
}


/* （実機用）エネルギーを加算する */
void ai_agent_add_energy(void)
{
	if(!state.marker_processed)
	{
		ai_printf("Energy has been supplied. [%d]\n", epuck_energySupply(1));
		state.marker_processed = 1;
	}
}


/* （実機用）マーカを認識する */
int ai_agent_recognize_marker2(void)
{
	state.marker_processed = 0;
	return epuck_image_RecognizeMarker4();
}


/* （包摂アーキテクチャ制御用）進行方向を得るためのデフォルトの関数 */
int ai_subsumption_default_get_direction(void)
{
	/* ランダムに進行方向を決定 */
	switch(RAND(3)) {
	case 0: return ACT_TURN_L;
	case 1: return ACT_TURN_R;
	case 2: return ACT_TURN_B;
	}
	return ACT_TURN_L;
}


/* （包摂アーキテクチャ用）ループから抜けるかどうかを判断するためのデフォルトの関数 */
int ai_subsumption_default_exit(const subsumption_state *state)
{
	return state->aborted;
}


/* （プロダクションルールの rand 用）乱数を返す関数 */
int ai_agent_rand(void)
{
	return prev_rand = RAND(100);
}


/* （プロダクションルールの _rand 用）前回生成された乱数を返す関数 */
int ai_agent_prev_rand(void)
{
	return prev_rand;
}
