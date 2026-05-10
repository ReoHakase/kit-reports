#include "ps_token.h"

/* 初期化 */
void ps_token_initialize(void)
{
	const char *predefined_param[] = {
		PS_DESC_PRM_ENERGY, PS_DESC_PRM_POINT/*,
		PS_DESC_PRM_MARKER_HISTORY_1, PS_DESC_PRM_MARKER_HISTORY_2, PS_DESC_PRM_MARKER_HISTORY_3, PS_DESC_PRM_MARKER_HISTORY_4, PS_DESC_PRM_MARKER_HISTORY_5,
		PS_DESC_PRM_TURN_HISTORY_1, PS_DESC_PRM_TURN_HISTORY_2, PS_DESC_PRM_TURN_HISTORY_3, PS_DESC_PRM_TURN_HISTORY_4, PS_DESC_PRM_TURN_HISTORY_5,
		PS_DESC_PRM_ACTION_HISTORY_1, PS_DESC_PRM_ACTION_HISTORY_2, PS_DESC_PRM_ACTION_HISTORY_3, PS_DESC_PRM_ACTION_HISTORY_4, PS_DESC_PRM_ACTION_HISTORY_5*/};
	const char *predefined_func[] = {
		AI_DESC_CRS_BLANK, AI_DESC_CRS_WALL, AI_DESC_CRS_ENERGY, AI_DESC_CRS_ENERGY_LEFT,
		AI_DESC_CRS_ENERGY_RIGHT, AI_DESC_CRS_ENERGY_BACKWARD, AI_DESC_CRS_POINT,
		AI_DESC_CRS_POINT_LEFT,	AI_DESC_CRS_POINT_RIGHT, AI_DESC_CRS_POINT_BACKWARD,
		PS_DESC_PRM_WAY_NORTH, PS_DESC_PRM_WAY_SOUTH, PS_DESC_PRM_WAY_EAST, PS_DESC_PRM_WAY_WEST,
		PS_DESC_PRM_EMPTY_FORWARD, PS_DESC_PRM_EMPTY_BACKWARD, PS_DESC_PRM_EMPTY_LEFT, PS_DESC_PRM_EMPTY_RIGHT,
		PS_DESC_OTHERS_RAND, PS_DESC_OTHERS_PREV_RAND
	};
	const char *predefined_operator[] = {
		PS_DESC_OP_AND, PS_DESC_OP_OR, PS_DESC_OP_EQUAL, PS_DESC_OP_NOT_EQUAL,
		PS_DESC_OP_LESS_THAN, PS_DESC_OP_GREATER_THAN, PS_DESC_OP_PLUS,
		PS_DESC_OP_MINUS, PS_DESC_OP_MULTIPLY, PS_DESC_OP_DIVIDE
	};
	const char *predefined_action[] = {
		AI_DESC_ACT_GO_FORWARD, AI_DESC_ACT_TURN_LEFT,
		AI_DESC_ACT_TURN_RIGHT, AI_DESC_ACT_TURN_AROUND,
		AI_DESC_ACT_TURN_AT_RANDOM, AI_DESC_ACT_ACT_AT_RANDOM,
		AI_DESC_ACT_HALT
	};

	ps_token_finalize();

	n_token_param = sizeof(predefined_param) / sizeof(*predefined_param);
	s_token_param = (char **)calloc(n_token_param, sizeof(*s_token_param));
	ps_token_allocate_string(predefined_param, s_token_param, n_token_param);

	n_token_func = sizeof(predefined_func) / sizeof(*predefined_func);
	s_token_func = (char **)calloc(n_token_func, sizeof(*s_token_func));
	ps_token_allocate_string(predefined_func, s_token_func, n_token_func);

	n_token_operator = sizeof(predefined_operator) / sizeof(*predefined_operator);
	s_token_operator = (char **)calloc(n_token_operator, sizeof(*s_token_operator));
	ps_token_allocate_string(predefined_operator, s_token_operator, n_token_operator);

	n_token_action = sizeof(predefined_action) / sizeof(*predefined_action);
	s_token_action = (char **)calloc(n_token_action, sizeof(*s_token_action));
	ps_token_allocate_string(predefined_action, s_token_action, n_token_action);
}


/* 終了処理 */
void ps_token_finalize(void)
{
	if(s_token_user)
	{
		ps_token_free_string(s_token_user, n_token_user);
		free(s_token_user);
		s_token_user = NULL;
		n_token_user = 0;
	}
	if(s_token_action)
	{
		ps_token_free_string(s_token_action, n_token_action);
		free(s_token_action);
		s_token_action = NULL;
		n_token_action = 0;
	}
	if(s_token_operator)
	{
		ps_token_free_string(s_token_operator, n_token_operator);
		free(s_token_operator);
		s_token_operator = NULL;
		n_token_operator = 0;
	}
	if(s_token_func)
	{
		ps_token_free_string(s_token_func, n_token_func);
		free(s_token_func);
		s_token_func = NULL;
		n_token_func = 0;
	}
	if(s_token_param)
	{
		ps_token_free_string(s_token_param, n_token_param);
		free(s_token_param);
		s_token_param = NULL;
		n_token_param = 0;
	}
}


/* トークン保存用メモリの確保 */
void ps_token_allocate_string(const char * const *src, char **dst, int n)
{
	int i;
	for(i=0;i<n;i++)
	{
		dst[i] = (char *)malloc(strlen(src[i]) + 1);
		strcpy(dst[i], src[i]);
	}
}


/* トークン保存用メモリの解放 */
void ps_token_free_string(char **buffer, int n)
{
	int i;
	for(i=0;i<n;i++)
	{
		if(buffer[i])
			free(buffer[i]);
	}
}


/* 定数保存用メモリの確保 */
void ps_token_allocate_value(const int *src, int **dst, int n)
{
	*dst = (int *)malloc(n * sizeof(**dst));
	memcpy(*dst, src, n * sizeof(*src));
}


/* 定数保存用メモリの解放 */
void ps_token_free_value(int *buffer)
{
	if(buffer)
		free(buffer);
}


/* トークンのタイプを取得 */
ps_token_type ps_token_get_type(const char *token)
{
	if(ps_token_find(token, (const char * const *)s_token_param, n_token_param) >= 0)
		return ps_token_param;
	if(ps_token_find(token, (const char * const *)s_token_func, n_token_func) >= 0)
		return ps_token_func;
	if(ps_token_find(token, (const char * const *)s_token_operator, n_token_operator) >= 0)
		return ps_token_operator;
	if(ps_token_find(token, (const char * const *)s_token_action, n_token_action) >= 0)
		return ps_token_action;
	if(ps_token_find(token, (const char * const *)s_token_user, n_token_user) >= 0)
		return ps_token_user;
	return ps_token_undefined;
}


/* トークンを検索 */
int ps_token_find(const char *token, const char * const *candidates, int n)
{
	int i;
	for(i=0;i<n;i++)
	{
		if(!strcmp(token, candidates[i]))
			return i;
	}
	return TOKEN_NOT_FOUND;
}


/* トークンIDを取得 */
int ps_token_get_id(const char *token, ps_token_type type)
{
	if(type == ps_token_param)
		return ps_token_find(token, (const char * const *)s_token_param, n_token_param);
	if(type == ps_token_func)
		return ps_token_find(token, (const char * const *)s_token_func, n_token_func);
	if(type == ps_token_operator)
		return ps_token_find(token, (const char * const *)s_token_operator, n_token_operator);
	if(type == ps_token_action)
		return ps_token_find(token, (const char * const *)s_token_action, n_token_action);
	if(type == ps_token_user)
		return ps_token_find(token, (const char * const *)s_token_user, n_token_user);
	return TOKEN_NOT_FOUND;
}


/* トークンの記述を取得 */
const char *ps_token_get_desc(ps_token_type type, int id)
{
	static char buf[32];
	*buf = 0;

	if(type == ps_token_param)
		return id >= 0 && id < n_token_param ? s_token_param[id] : buf;
	if(type == ps_token_func)
		return id >= 0 && id < n_token_func ? s_token_func[id] : buf;
	if(type == ps_token_operator)
		return id >= 0 && id < n_token_operator ? s_token_operator[id] : buf;
	if(type == ps_token_action)
		return id >= 0 && id < n_token_action ? s_token_action[id] : buf;
	if(type == ps_token_user)
		return id >= 0 && id < n_token_user ? s_token_user[id] : buf;
	if(type == ps_token_number)
	{
		sprintf(buf, "%d", id);
		return buf;
	}
	return buf;
}


/* ユーザ定義のトークンを追加 */
void ps_token_add_user_token(const char *name)
{
	char **tmp;

	tmp = (char **)malloc((n_token_user + 1) * sizeof(*tmp));
	if(s_token_user)
	{
		memcpy(tmp, s_token_user, n_token_user * sizeof(*tmp));
		free(s_token_user);
	}
	tmp[n_token_user] = (char *)malloc(strlen(name) + 1);
	strcpy(tmp[n_token_user], name);

	s_token_user = tmp;
	++n_token_user;
}
