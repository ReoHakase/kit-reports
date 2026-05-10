#ifndef _PS_TOKEN_H_
#define _PS_TOKEN_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../common/ai_defs.h"
#include "../common/ai_types.h"
#include "ps_defs.h"
#include "ps_types.h"

/* 内部変数 */
static int n_token_param = 0;
static char **s_token_param = NULL;
static int n_token_func = 0;
static char **s_token_func = NULL;
static int n_token_operator = 0;
static char **s_token_operator = NULL;
static int n_token_action = 0;
static char **s_token_action = NULL;
static int n_token_user = 0;
static char **s_token_user = NULL;

/* 初期化 */
void ps_token_initialize(void);

/* 終了処理 */
void ps_token_finalize(void);

/* トークンのタイプを取得 */
ps_token_type ps_token_get_type(const char *token);

/* トークンIDを取得 */
int ps_token_get_id(const char *token, ps_token_type type);

/* トークンの記述を取得 */
const char *ps_token_get_desc(ps_token_type type, int id);

/* ユーザ定義のトークンを追加 */
void ps_token_add_user_token(const char *name);

/* トークン保存用メモリの確保 */
void ps_token_allocate_string(const char * const *src, char **dst, int n);

/* トークン保存用メモリの解放 */
void ps_token_free_string(char **buffer, int n);

/* トークンを検索 */
int ps_token_find(const char *token, const char * const *candidates, int n);

#endif
