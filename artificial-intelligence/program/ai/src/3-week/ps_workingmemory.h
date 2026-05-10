#ifndef _PS_WORKINGMEMORY_H_
#define _PS_WORKINGMEMORY_H_

#include <stdlib.h>
#include "ps_defs.h"
#include "ps_types.h"
#include "ps_token.h"
#include "ps_rule.h"
#include "../common/ai_agent.h"

static int n_memories = 0;
static int n_memories_allocated = 0;
static int n_mandatory_items = 0;
static ps_memory *memories = NULL;

/* ワーキングメモリを初期化する */
void ps_wm_initialize(void);

/* 終了処理 */
void ps_wm_finalize(void);

/* ワーキングメモリ用のメモリを確保する */
ps_memory *ps_wm_allocate(void);

/* 使用したメモリを解放する */
void ps_wm_free(void);

/* ワーキングメモリに項目を追加する */
int ps_wm_append(const ps_action *action);

/* (ユーザ定義の項目が)ワーキングメモリに存在するかチェックする */
int ps_wm_is_existent(const ps_node *node);

/* (ユーザ定義の項目が)ワーキングメモリに存在するかチェックする */
int ps_wm_is_existent_user_item(int id);

/* ワーキングメモリの項目を検索する */
int ps_wm_find(const ps_action *action);

/* パラメータの現在値を取得する */
int ps_wm_get_value(const ps_node *node);

/* ワーキングメモリの項目数を取得する */
int ps_wm_get_items(void);

/* ワーキングメモリの項目数（ユーザ定義の項目のみ）を取得する */
int ps_wm_get_user_items(void);

/* ワーキングメモリを取得する */
const ps_memory *ps_wm_get_memory(void);

/* ワーキングメモリ（ユーザ定義の項目のみ）を取得する */
const ps_memory *ps_wm_get_user_memory(void);

/* ワーキングメモリをクリアする */
void ps_wm_clear(void);

#endif
