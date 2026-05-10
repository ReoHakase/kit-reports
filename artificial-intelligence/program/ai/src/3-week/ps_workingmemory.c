#include "ps_workingmemory.h"

#define WM_APPEND(_desc, _type) \
	action.type = _type; \
	action.id = ps_token_get_id(_desc, _type); \
	ps_wm_append(&action); \
	++n_mandatory_items;

/* ワーキングメモリを初期化する */
void ps_wm_initialize(void)
{
	ps_action action;

	ps_wm_finalize();

	action.type = ps_token_param;
	WM_APPEND(PS_DESC_PRM_ENERGY, ps_token_param);
	WM_APPEND(PS_DESC_PRM_POINT, ps_token_param);
	WM_APPEND(AI_DESC_CRS_BLANK, ps_token_func);
	WM_APPEND(AI_DESC_CRS_WALL, ps_token_func);
	WM_APPEND(AI_DESC_CRS_ENERGY, ps_token_func);
	WM_APPEND(AI_DESC_CRS_ENERGY_LEFT, ps_token_func);
	WM_APPEND(AI_DESC_CRS_ENERGY_RIGHT, ps_token_func);
	WM_APPEND(AI_DESC_CRS_ENERGY_BACKWARD, ps_token_func);
	WM_APPEND(AI_DESC_CRS_POINT, ps_token_func);
	WM_APPEND(AI_DESC_CRS_POINT_LEFT, ps_token_func);
	WM_APPEND(AI_DESC_CRS_POINT_RIGHT, ps_token_func);
	WM_APPEND(AI_DESC_CRS_POINT_BACKWARD, ps_token_func);
	WM_APPEND(PS_DESC_PRM_WAY_NORTH, ps_token_func);
	WM_APPEND(PS_DESC_PRM_WAY_SOUTH, ps_token_func);
	WM_APPEND(PS_DESC_PRM_WAY_EAST, ps_token_func);
	WM_APPEND(PS_DESC_PRM_WAY_WEST, ps_token_func);
	WM_APPEND(PS_DESC_PRM_EMPTY_FORWARD, ps_token_func);
	WM_APPEND(PS_DESC_PRM_EMPTY_BACKWARD, ps_token_func);
	WM_APPEND(PS_DESC_PRM_EMPTY_LEFT, ps_token_func);
	WM_APPEND(PS_DESC_PRM_EMPTY_RIGHT, ps_token_func);
	WM_APPEND(PS_DESC_OTHERS_RAND, ps_token_func);
	WM_APPEND(PS_DESC_OTHERS_PREV_RAND, ps_token_func);
}


/* 終了処理 */
void ps_wm_finalize(void)
{
	ps_wm_free();
}


/* ワーキングメモリ用のメモリを確保する */
ps_memory *ps_wm_allocate(void)
{
	ps_memory *tmp;

	if(n_memories >= n_memories_allocated)
	{
		tmp = (ps_memory *)calloc(n_memories_allocated + 16, sizeof(*tmp));
		if(memories)
		{
			memcpy(tmp, memories, n_memories_allocated * sizeof(*memories));
			free(memories);
		}
		memories = tmp;
		n_memories_allocated += 16;
	}
	
	return memories + n_memories++;
}


/* 使用したメモリを解放する */
void ps_wm_free(void)
{
	if(memories)
	{
		free(memories);
		memories = NULL;
	}
	n_memories = 0;
	n_memories_allocated = 0;
	n_mandatory_items = 0;
}


/* ワーキングメモリに項目を追加する */
int ps_wm_append(const ps_action *action)
{
	ps_memory *mem;
	const char *desc;

	if(ps_wm_find(action) != WM_ITEM_NOT_FOUND)
		return 0;

	mem = ps_wm_allocate();
	mem->type = action->type;
	mem->id = action->id;
	if(action->type == ps_token_param)
	{
		desc = ps_token_get_desc(ps_token_param, action->id);
		if(!strcmp(desc, PS_DESC_PRM_ENERGY))
			mem->value.p_value = &(ai_agent_get_state()->energy);
		else if(!strcmp(desc, PS_DESC_PRM_POINT))
			mem->value.p_value = &(ai_agent_get_state()->point);
		/*
		else if(!strcmp(desc, PS_DESC_PRM_MARKER_HISTORY_1))
			mem->value.p_value = ai_agent_get_state()->marker_history;
		else if(!strcmp(desc, PS_DESC_PRM_MARKER_HISTORY_2))
			mem->value.p_value = ai_agent_get_state()->marker_history + 1;
		else if(!strcmp(desc, PS_DESC_PRM_MARKER_HISTORY_3))
			mem->value.p_value = ai_agent_get_state()->marker_history + 2;
		else if(!strcmp(desc, PS_DESC_PRM_MARKER_HISTORY_4))
			mem->value.p_value = ai_agent_get_state()->marker_history + 3;
		else if(!strcmp(desc, PS_DESC_PRM_MARKER_HISTORY_5))
			mem->value.p_value = ai_agent_get_state()->marker_history + 4;
		else if(!strcmp(desc, PS_DESC_PRM_TURN_HISTORY_1))
			mem->value.p_value = ai_agent_get_state()->turn_history;
		else if(!strcmp(desc, PS_DESC_PRM_TURN_HISTORY_2))
			mem->value.p_value = ai_agent_get_state()->turn_history + 1;
		else if(!strcmp(desc, PS_DESC_PRM_TURN_HISTORY_3))
			mem->value.p_value = ai_agent_get_state()->turn_history + 2;
		else if(!strcmp(desc, PS_DESC_PRM_TURN_HISTORY_4))
			mem->value.p_value = ai_agent_get_state()->turn_history + 3;
		else if(!strcmp(desc, PS_DESC_PRM_TURN_HISTORY_5))
			mem->value.p_value = ai_agent_get_state()->turn_history + 4;
		else if(!strcmp(desc, PS_DESC_PRM_ACTION_HISTORY_1))
			mem->value.p_value = ai_agent_get_state()->action_history;
		else if(!strcmp(desc, PS_DESC_PRM_ACTION_HISTORY_2))
			mem->value.p_value = ai_agent_get_state()->action_history + 1;
		else if(!strcmp(desc, PS_DESC_PRM_ACTION_HISTORY_3))
			mem->value.p_value = ai_agent_get_state()->action_history + 2;
		else if(!strcmp(desc, PS_DESC_PRM_ACTION_HISTORY_4))
			mem->value.p_value = ai_agent_get_state()->action_history + 3;
		else if(!strcmp(desc, PS_DESC_PRM_ACTION_HISTORY_5))
			mem->value.p_value = ai_agent_get_state()->action_history + 4;
		*/
	}
	else if(action->type == ps_token_func)
	{
		desc = ps_token_get_desc(ps_token_func, action->id);
		if(!strcmp(desc, AI_DESC_CRS_BLANK))
			mem->value.func = ai_agent_is_front_blank;
		else if(!strcmp(desc, AI_DESC_CRS_WALL))
			mem->value.func = ai_agent_is_front_wall;
		else if(!strcmp(desc, AI_DESC_CRS_ENERGY))
			mem->value.func = ai_agent_is_front_energy;
		else if(!strcmp(desc, AI_DESC_CRS_ENERGY_LEFT))
			mem->value.func = ai_agent_is_front_energy_hint_left;
		else if(!strcmp(desc, AI_DESC_CRS_ENERGY_RIGHT))
			mem->value.func = ai_agent_is_front_energy_hint_right;
		else if(!strcmp(desc, AI_DESC_CRS_ENERGY_BACKWARD))
			mem->value.func = ai_agent_is_front_energy_hint_backward;
		else if(!strcmp(desc, AI_DESC_CRS_POINT))
			mem->value.func = ai_agent_is_front_point;
		else if(!strcmp(desc, AI_DESC_CRS_POINT_LEFT))
			mem->value.func = ai_agent_is_front_point_hint_left;
		else if(!strcmp(desc, AI_DESC_CRS_POINT_RIGHT))
			mem->value.func = ai_agent_is_front_point_hint_right;
		else if(!strcmp(desc, AI_DESC_CRS_POINT_BACKWARD))
			mem->value.func = ai_agent_is_front_point_hint_backward;
		else if(!strcmp(desc, PS_DESC_PRM_WAY_NORTH))
			mem->value.func = ai_agent_is_way_north;
		else if(!strcmp(desc, PS_DESC_PRM_WAY_SOUTH))
			mem->value.func = ai_agent_is_way_south;
		else if(!strcmp(desc, PS_DESC_PRM_WAY_EAST))
			mem->value.func = ai_agent_is_way_east;
		else if(!strcmp(desc, PS_DESC_PRM_WAY_WEST))
			mem->value.func = ai_agent_is_way_west;
		else if(!strcmp(desc, PS_DESC_PRM_EMPTY_FORWARD))
			mem->value.func = ai_agent_is_forward_empty;
		else if(!strcmp(desc, PS_DESC_PRM_EMPTY_BACKWARD))
			mem->value.func = ai_agent_is_backward_empty;
		else if(!strcmp(desc, PS_DESC_PRM_EMPTY_LEFT))
			mem->value.func = ai_agent_is_left_empty;
		else if(!strcmp(desc, PS_DESC_PRM_EMPTY_RIGHT))
			mem->value.func = ai_agent_is_right_empty;
		else if(!strcmp(desc, PS_DESC_OTHERS_RAND))
			mem->value.func = ai_agent_rand;
		else if(!strcmp(desc, PS_DESC_OTHERS_PREV_RAND))
			mem->value.func = ai_agent_prev_rand;
	}
	else if(action->type == ps_token_user)
		mem->value.value = 1;

	return 1;
}


/* (ユーザ定義の)項目がワーキングメモリに存在するかチェックする
戻り値：存在すれば1, 存在しなければ0
*/
int ps_wm_is_existent(const ps_node *node)
{
	int i;

	if(node->type != ps_token_user)
		return 0;

	for(i=0;i<n_memories;i++)
	{
		if(memories[i].type == ps_token_user && memories[i].id == node->value.id)
			return 1;
	}

	return 0;
}


/* (ユーザ定義の項目が)ワーキングメモリに存在するかチェックする
戻り値：存在すれば1, 存在しなければ0
*/
int ps_wm_is_existent_user_item(int id)
{
	int i;

	for(i=0;i<n_memories;i++)
	{
		if(memories[i].type == ps_token_user && memories[i].id == id)
			return 1;
	}

	return 0;
}


/* ワーキングメモリの項目を検索する */
int ps_wm_find(const ps_action *action)
{
	int i;

	for(i=0;i<n_memories;i++)
	{
		if(memories[i].type == action->type && memories[i].id == action->id)
			return i;
	}
	return WM_ITEM_NOT_FOUND;
}


/* パラメータの現在値を取得する */
int ps_wm_get_value(const ps_node *node)
{
	int i;

	if(node->type == ps_token_param)
	{
		for(i=0;i<n_memories;i++)
		{
			if(memories[i].type == ps_token_param && memories[i].id == node->value.id)
				return *(memories[i].value.p_value);
		}
	}

	if(node->type == ps_token_func)
	{
		for(i=0;i<n_memories;i++)
		{
			if(memories[i].type == ps_token_func && memories[i].id == node->value.id)
				return memories[i].value.func();
		}
	}

	return 0;	/* error */
}


/* ワーキングメモリの項目数を取得する */
int ps_wm_get_items(void)
{
	return n_memories;
}


/* ワーキングメモリの項目数（ユーザ定義の項目のみ）を取得する */
int ps_wm_get_user_items(void)
{
	return n_memories - n_mandatory_items;
}


/* ワーキングメモリを取得する */
const ps_memory *ps_wm_get_memory(void)
{
	return memories;
}


/* ワーキングメモリ（ユーザ定義の項目のみ）を取得する */
const ps_memory *ps_wm_get_user_memory(void)
{
	return memories + n_mandatory_items;
}


/* ワーキングメモリをクリアする */
void ps_wm_clear(void)
{
	n_memories = n_mandatory_items;
}
