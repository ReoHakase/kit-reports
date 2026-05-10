/*
 *   sa_main.c - 包摂アーキテクチャプログラム for 人工知能実験
 */

#include "sa_main.h"

/* 包摂アーキテクチャに従って行動する（シミュレータ用） */
int sa_act_simulator(void) {
  /* 現在のアクチュエータの状態 */
  Actuator *actuator;
  /* 1つ前のステップでのアクチュエータの状態（必要なければ使用しなくてよい） */
  Actuator *p_actuator;
  /* センサの状態 */
  Sensor *sensor;

  actuator = &(ai_agent_get_state()->actuator);
  p_actuator = &(ai_agent_get_state()->actuator_prev);
  sensor = &(ai_agent_get_state()->sensor);

  /*
     第1階層：前進
  */
  actuator->type = ACT_CRUISE;

  /*
     第2階層：衝突回避
     前進できない場合は，actuator->type
     を上書きして，進行方向をランダムに変更する． sa_random_direction
     関数は，ACT_TURN_L, ACT_TURN_R, ACT_TURN_B の
     いずれかの値をランダムに返す．
  */
  if (!ai_agent_can_move_forward()) actuator->type = sa_random_direction();

  /*
     第3階層：調査
     目の前にあるものを認識
  */
  sensor->img = ai_agent_sa_recognize_marker();

  /*
     第4階層目を以下に記述する．
     前進できない場合ランダムにターンするのではなく，
     周囲の状況等に応じて，より適切にターンする．
  */

  /* アクチュエータの状態に従ってe-puckの行動をシミュレート */
  simulate_epuck_action(p_actuator, actuator);

  /* マーカ処理 */
  if (sensor->img == MK_POINT) {
    /* ポイントマーカを認識した */
    ai_agent_sa_add_point();
  } else if (sensor->img == MK_ENERGY) {
    /* エネルギーマーカを認識した */
    ai_agent_sa_add_energy();
  }

  /* エネルギーやポイントの表示等を行う */
  ai_agent_sa_update();

  /* エージェントがエネルギー切れ等により停止した場合はシミュレーション終了 */
  return ai_agent_is_halted();
}

/** これ以降の関数の内容を編集する必要はありません **/

/* 包摂アーキテクチャメイン関数 */
int sa_main(const sa_settings *settings) {
  if (_USE_SIMULATOR_) return sa_main_initialize(settings);

  /* 現在の状態 */
  subsumption_state state;

  /* 準備 */
  ai_agent_initialize();
  ai_agent_initialize_state();

  state.survey_state = 0;
  state.p_survey_state = 0;
  state.aborted = 0;
  state.get_direction = sa_get_direction;
  state.exit = sa_exit;

  /* 行動開始 */
  sa_act(&state);

  return 1;
}

/* 包摂アーキテクチャに従って行動する（実機用・今年度は不使用） */
int sa_act_epuck(subsumption_state *state) {
  /* 現在のアクチュエータの状態 */
  Actuator *actuator;
  /* 1つ前のステップでのアクチュエータの状態 */
  Actuator *p_actuator;
  /* 距離センサ・カメラの状態 */
  Sensor *sensor;
  /* 第1階層の処理で使用する変数 */
  double f_distance;
  /* 第2階層の処理で使用する変数 */
  double df_distance;
  int avoid;

  actuator = &(ai_agent_get_state()->actuator);
  p_actuator = &(ai_agent_get_state()->actuator_prev);
  sensor = &(ai_agent_get_state()->sensor);

  /*** 処理ループ ***/
  while (!state->exit(state)) {
    /* 距離センサの値を取得 */
    if (!epuck_get_prox_sensor(sensor)) {
      /* 取得失敗→ループを抜ける */
      ai_agent_abort();
      state->aborted = 1;
      break;
    }

    /* 第1階層：前進 */
    /*
    actuator->type = ACT_CRUISE;
    actuator->val  = _BASE_SPEED_;
    f_distance = (sensor->log_ir[FL] > sensor->log_ir[FR]) ? sensor->log_ir[FL]
    : sensor->log_ir[FR];
    // 壁が近づいたら速度を落とす
    if (f_distance > _AVOID_TH_) {
            actuator->val -= (int)(f_distance * 30);
            if (actuator->val < _SLOW_SPEED_)  actuator->val = _SLOW_SPEED_;
    }
    // 壁が目の前にきたら左にターン
    if (f_distance > _SURVEY_TH_) {
            actuator->val  = _TURN_SPEED_;
            actuator->type = ACT_TURN_L;
    }
    */

    /* 第2階層：衝突回避（側面が壁に近づいたら壁から離れる）*/
    /*
    avoid = (sensor->log_ir[DFR] > sensor->log_ir[DFL]) ? 1 : -1;
    df_distance = (avoid > 0) ? sensor->log_ir[DFR] : sensor->log_ir[DFL];
    if (df_distance > f_distance && df_distance > _AVOID_TH_) {
            actuator->type  = ACT_AVOID;
            actuator->val = (int)(df_distance * avoid * _AVOID_STRENGTH_);
    }
    */

    /* 第3階層：調査 */
    /*
    switch (state->survey_state)
    {
    case 0:  // 壁が目の前にきたら壁に対して正対する
            if (f_distance > _SURVEY_TH_) {
                    actuator->type = ACT_FACEFRONT;
                    actuator->val  = _SLOW_SPEED_;
                    state->survey_state = 1;
            }
            break;
    case 1:  // 壁から少し離れて止まる
            actuator->type = ACT_KEEPDIST;
            actuator->val  = -_SLOW_SPEED_;
            state->survey_state = 2;
            break;
    case 2:  // 撮影する
            epuck_LED(4, LED_ON);
            ai_printf("Recognizing marker ... ");
            sensor->img = recognize_marker();
            ai_printf("%s\n", epuck_image_GetMarkerDesc(sensor->img));
            epuck_LED(4, LED_OFF);
            actuator->type = ACT_CRUISE;
            actuator->val  = 0;
            state->survey_state = 3;
            break;
    case 3:  // 進行方向を変えて壁から離れる
            actuator->val  = _TURN_SPEED_;
            actuator->type = state->get_direction();
            state->survey_state = 0;
            break;
    }
    // 第3階層の内部状態表示
    if (state->survey_state != state->p_survey_state) {
            ai_printf("SA: 3rd-layer's state: %d\n", state->survey_state);
            state->p_survey_state = state->survey_state;
    }
    */

    /* 第4階層目を以下に記述する */
    /*
            撮影後，ランダムにターンするのではなく，より適切にターンする．
            ヒント：第3層目が特定の状態になったときだけ発動すればよい．
    */

    /* アクチュエータの状態に従って行動 */
    if (!epuck_act(p_actuator, actuator, sensor)) {
      /* 失敗 */
      ai_print_error(
          "Failed to control the e-puck (e.g., actuator->val is not set)\n");
      ai_agent_abort();
      state->aborted = 1;
      break;
    }

    /* マーカ処理 */
    if (sensor->img == MK_POINT) {
      /* ポイントマーカを認識した */
      ai_agent_add_point();
    } else if (sensor->img == MK_ENERGY) {
      /* エネルギーマーカを認識した */
      ai_agent_add_energy();
    }

    /* e-puckのエネルギー残量を更新 */
    if (!epuck_energy_update()) {
      /* エネルギー切れ */
      ai_agent_halt();
      state->aborted = 1;
    }

    /* ESCで強制終了 */
    if (isaborted()) {
      ai_agent_abort();
      state->aborted = 1;
    }

    epuck_sleep(100);
  }

  return state->aborted;
}

/* 包摂アーキテクチャに従って行動する */
int sa_act(subsumption_state *state) {
  if (_USE_SIMULATOR_) return sa_act_simulator();
  return sa_act_epuck(state);
}

/* 進行方向を得る */
int sa_get_direction(void) {
  /* ランダムに進行方向を決定 */
  switch (RAND(3)) {
    case 0:
      return ACT_TURN_L;
    case 1:
      return ACT_TURN_R;
    case 2:
      return ACT_TURN_B;
  }
  return ACT_TURN_L;
}

/* ループから抜けるかどうかを判断する */
int sa_exit(const subsumption_state *state) { return state->aborted; }
