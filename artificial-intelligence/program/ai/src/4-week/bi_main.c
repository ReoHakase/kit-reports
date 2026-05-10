#include "bi_main.h"

/* １ステップ分の処理 */
int bi_main_step(void) {
  ps_action action;        /* 行動 */
  int strategy_id;         /* 選択された競合解消戦略のID番号 */
  int success;             /* 選択された競合解消戦略が成功したか */
  double certainty_factor; /* 競合解消戦略の信頼度 */

  /* 行動回数を表示する */
  ai_print(ai_pri_action_num | ai_pri_newline);

  /* ワーキングメモリをクリアする */
  ps_wm_clear();

  /*
    ε-greedy法で行動を決定する．
    εの値には ai_settings.h で定義している BI_EPSILON の値が使用される．
  */
  action = ps_rule_determine_action_greedy(bi_get_epsilon());

  /* 行動する */
  bi_agent_act(action);

  if (ai_agent_is_halted()) {
    /* 停止した場合 */
    ai_print_result();
    if (ai_agent_is_out_of_energy())
      ai_printf("Out of energy.\n"); /* エネルギー切れ */
    else if (ai_agent_is_exhausted())
      ai_printf("No more action.\n"); /* 行動可能回数が尽きた */
    else
      ai_printf("Halted.\n"); /* （実機のプログラムで）強制停止された */

    /* ポイント、スコアを表示 */
    ai_print(ai_pri_point | ai_pri_score);

    return 1; /* 学習が終了した場合は 1 を返す */
  }

  /*
     戦略が成功または失敗したかどうかをチェックする．
     ポイントマーカまたはエネルギーマーカを発見した場合は成功，
     壁に行き当たった場合は失敗，それ以外の場合は成功でも失敗でもない．
  */
  if (bi_cf_get_strategy_result(
          &strategy_id,
          &success)) /* 戦略が成功または失敗した場合は1，成功・失敗のいずれでもない場合は0を返す
                      */
  {
    /*
       選択された戦略のID番号が strategy_id に代入される．
       選択された戦略が成功した場合は success に 1 が代入され，失敗した場合は 0
       が代入される．
    */
    if (success) {
      /* 戦略が成功した場合は成功のカウンタを1つ増やす */
      bi_increment_success_counter(strategy_id);
    } else {
      /* 戦略が失敗した場合は失敗のカウンタを1つ増やす */
      bi_increment_failure_counter(strategy_id);
    }

    /* *******************************************************************************
     * * 以下の PUT_CORRECT_EXPRESSION_HERE の部分に正しい式を記述し， *
     * 平均値・最頻値を使用する場合のそれぞれについて， *
     * 信頼度を更新するプログラムを完成させよ． *
     * 必要に応じて計算に利用する変数・関数等を追加してもよい． *
     *                                                                                 *
     * なお，戦略が成功した回数は bi_get_success_counter 関数の戻り値(int型)， *
     * 戦略が失敗した回数は bi_get_failure_counter
     * 関数の戻り値(int型)により得られる． * また，ベータ分布 Be
     * のα，βの値は，それぞれ                                    * bi_get_alpha
     * 関数の戻り値(double型)，                                           *
     * bi_get_beta 関数の戻り値(double型)により得られる． *
     * これら4つの関数はすべて引数に戦略のID番号を指定する． *
     * *******************************************************************************
     */

    /* *******************************************************************************
     */

    double alpha =
        bi_get_alpha(strategy_id) + (double)bi_get_success_counter(strategy_id);
    double beta =
        bi_get_beta(strategy_id) + (double)bi_get_failure_counter(strategy_id);

    if (bi_get_criterion() == bi_mean) {
      /* 平均値を使用する場合 */
      certainty_factor = alpha / (alpha + beta);

      /* 選択された戦略の信頼度を certain_factor の値に設定する */
      bi_cf_set_strategy_cf(strategy_id, certainty_factor);
    } else if (bi_get_criterion() == bi_mode) {
      /* 最頻値を使用する場合 */
      certainty_factor = (alpha - 1.0) / ((alpha - 1.0) + (beta - 1.0));

      /* 選択された戦略の信頼度を certain_factor の値に設定する */
      bi_cf_set_strategy_cf(strategy_id, certainty_factor);
    }

    /* *******************************************************************************
     */

    /* 信頼度を表示する */
    ai_print(ai_pri_cr_confidence);

    /* 各戦略の信頼度・成功回数・失敗回数の変化をファイルに書き出す */
    bi_write_cf(_BI_CERTAINTY_FILE_NAME_);

    /* *******************************************************************************
     */
  }

  /* エネルギー・ポイント・スコアを表示する */
  ai_printf("\n");
  ai_print(ai_pri_energy | ai_pri_point | ai_pri_score | ai_pri_newline);

  return 0; /* 学習がまだ終了していない場合は 0 を返す */
}

/** これ以降の関数の内容を編集する必要はありません **/

/* ベイズ推定 メイン関数 */
int bi_main(const bi_settings *settings) {
  /* 初期化 */
  bi_main_initialize(settings);

  if (_USE_SIMULATOR_) {
    /* シミュレータの場合はコースを読み込む */
    if (!ai_course_read(settings->course_file_name)) {
      bi_main_finalize();
      return 0;
    }
  }

  /* プロダクションルールを読み込む */
  if (!ps_rule_read(settings->production_rule_file_name)) {
    bi_main_finalize();
    return 0;
  }

  /* 競合解消戦略を設定する */
  ps_cr_set(settings->conflict_resolution_strategy,
            settings->num_conflict_resolution_strategies);

  /* カウンタを初期化する */
  bi_initialize_counter();

  /* e-puck を初期化する */
  ai_agent_initialize_state();

  /* エネルギー・ポイント・戦略の信頼度を表示する */
  ai_print(ai_pri_energy | ai_pri_point | ai_pri_cr_confidence |
           ai_pri_newline);

  if (_USE_EPUCK_) {
    /* 実機を動作させる場合は学習が終了するまで
       bi_main_step 関数を呼び出し続ける */
    while (!bi_main_step());
  }

  return 1;
}
