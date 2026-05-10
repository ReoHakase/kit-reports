#include "rl_core.h"

/* �S�̂̏����� */
int rl_main_initialize(const rl_settings *settings) {
  rl_main_finalize();

  if (!_atexit_rl_main_finalize) {
    ATEXIT(rl_main_finalize);
    _atexit_rl_main_finalize = 1;
  }

  rand_srand(RAND_ID_RL, settings->seed);
  memcpy(&rl, settings, sizeof(rl));

  /* �X�R�A������ */
  scores = (int *)calloc(settings->n_episodes, sizeof(*scores));
  ai_course_initialize();
  ai_agent_initialize();

  /* rl_write_Qvalue �֐��͏���̂� "w", 2��ڈȍ~�� "a" �Ńt�@�C�����J��
   */
  strcpy(rl_file_open_mode, "w");

  if (_USE_SIMULATOR_) {
    /* �V�~�����[�^�̏ꍇ�̓R�[�X��ǂݍ��� */
    if (!ai_course_read(settings->course_file_name))
      return 0; /* �R�[�X��ǂݍ��߂Ȃ������ꍇ�͏��������s */
  }

  return 1; /* ���������� */
}

/* �S�̂̏I������ */
ATEXIT_TYPE rl_main_finalize(void) {
  rl_finalize();
  if (scores) {
    free(scores);
    scores = NULL;
  }
  ai_agent_finalize();
  ai_course_finalize();
  ATEXIT_RETURN(0);
}

/* Q�l�̏����� */
void rl_initialize_Qvalue(int n_of_actions, int n_of_states) {
  int s, a;

  rl_finalize();

  n_actions = n_of_actions;
  n_states = n_of_states;

  value = (double **)calloc(n_of_states, sizeof(double *));
  for (s = 0; s < n_states; s++) {
    value[s] = (double *)calloc(n_of_actions, sizeof(double));
    for (a = 0; a < n_actions; a++) value[s][a] = 0.0;
  }
  rand_srand(RAND_ID_RL, (unsigned int)time(NULL));
}

/* �I������ */
void rl_finalize(void) {
  int i;

  if (value) {
    for (i = 0; i < n_states; i++) free(value[i]);
    free(value);
    value = NULL;
  }
  n_actions = 0;
  n_states = 0;
}

/* ��Ԃ̏����� */
int rl_initialize_state(void) {
  if (_USE_EPUCK_) {
    /* epuck_reset(); */
    epuck_energyStart();
  }
  ai_course_reset_last_recognition_time();
  ai_agent_initialize_state();
  ai_agent_set_init_pos();
  ai_agent_move_forward(1);
  return rl_get_state();
}

/* �ÃO���[�f�B�@�ōs����I������ */
#if 0
int rl_select_action(int state)
{
	if(RAND(100) >= rl.epsilon * 100)
		return rl_select_action_greedy(state);  /* �O���[�f�B�ɑI�� */

	return rl_random_action(); /* �����_���ɑI�� */
}
#else
int rl_select_action(int state) {
  return rl_select_action_softmax(state); /* �\�t�g�}�b�N�X�@�őI�� */
}
#endif

#if 0
/* �O���[�f�B�@�ōs����I������ */
int rl_select_action_greedy(int state)
{
    int a;
    double max_value = -DBL_MAX;  /* ���l�̍ő�l */
    int candidate[100];           /* �ő剿�l�����s���i���j */
    int n_candidate = 0;          /* ���̌� */

    for(a = 0; a < n_actions; a++)
	{
		if(value[state][a] > max_value)
			max_value = value[state][a];
    }

    for(a = 0; a < n_actions; a++)
	{
		if(value[state][a] == max_value)
		{
			candidate[n_candidate] = a;
			n_candidate++;
		}
    }

	return candidate[RAND(n_candidate)];
}
#else
/* �\�t�g�}�b�N�X�@�ōs����I������ */
int rl_select_action_softmax(int state) {
  int a;
  double rnd_value;
  double threshold[100];

  threshold[0] = 0;
  for (a = 1; a <= n_actions; a++)
    threshold[a] = threshold[a - 1] + exp(value[state][a - 1] / rl.tau);
  rnd_value = (double)rand_uint32(RAND_ID_RL) * threshold[n_actions] /
              (double)UINT_RAND_MAX;
  for (a = 1; a < n_actions; a++) {
    if (rnd_value < threshold[a]) break;
  }
  return a - 1;
}
#endif

/* �����_���ɍs����I������ */
int rl_random_action(void) {
#if 1
  int direction;

  direction = sa_get_direction(); /* ��ۃA�[�L�e�N�`���ł̍s������ɏ]�� */
  if (direction == ACT_TURN_L)
    return rl_state_left;
  else if (direction == ACT_TURN_R)
    return rl_state_right;
  return rl_state_backward;
#else
  /* ���� */
  int actions[3];
  int n_possible_actions;
  int flags;

  n_possible_actions = 0;
  flags = ai_course_get_movable_flags(ai_agent_get_state());
  if (flags & MOVABLE_LEFT) actions[n_possible_actions++] = rl_state_left;
  if (flags & MOVABLE_RIGHT) actions[n_possible_actions++] = rl_state_right;
  if (flags & MOVABLE_BACKWARD)
    actions[n_possible_actions++] = rl_state_backward;

  if (!n_possible_actions) {
    actions[0] = rl_state_left;
    actions[1] = rl_state_right;
    actions[2] = rl_state_backward;
    n_possible_actions = 3;
  }
  return actions[RAND(n_possible_actions)];
#endif
}

/* ��V�̒l�𓾂� */
double rl_get_reward(void) {
  if (ai_agent_get_state()->front == ai_course_energy ||
      ai_agent_get_state()->front ==
          ai_course_point) /* ���ʂɃG�l���M�[�܂��̓|�C���g������ */
    return 1.0;
  else if (ai_agent_get_state()->front == ai_course_wall) /* ���ʂɕǂ����� */
    return -1.0;
  return 0.0;
}

/* ���݂̏�Ԃ�\������ */
void rl_print_state(int rl_state, int rl_next_state, int rl_action,
                    double reward) {
  ai_printf("State before action: %s\n", rl_conv_enum_state(rl_state));
  ai_printf("Action: %s\n", rl_conv_enum_action(rl_action));
  ai_printf("State after action: %s\n", rl_conv_enum_state(rl_next_state));
  if (rl_state != rl_state_energy_or_point && rl_state != rl_state_wall)
    ai_printf("Reward: %-1.f", reward);
  ai_printf("\n");
}

/* Q�l��\������ */
void rl_print_Qvalue(int rl_state, int rl_action, double **q_value) {
  ai_printf("Q(%s, %s) = %f\n\n", rl_conv_enum_state(rl_state),
            rl_conv_enum_action(rl_action), q_value[rl_state][rl_action]);
  ai_print_Qvalue();
  ai_printf("\n");
}

/* ��Ԃ�\��������𓾂� */
const char *rl_conv_enum_state(int num) {
  static const char *states[] = {"left",         "right", "backward",
                                 "energy/point", "wall",  "N/A"};

  switch (num) {
    case rl_state_left:
      return states[0];
    case rl_state_right:
      return states[1];
    case rl_state_backward:
      return states[2];
    case rl_state_energy_or_point:
      return states[3];
    case rl_state_wall:
      return states[4];
  }
  return states[5];
}

/* �s����\��������𓾂� */
const char *rl_conv_enum_action(int num) {
  static const char *actions[] = {"turn left", "turn right", "turn around",
                                  "N/A"};

  switch (num) {
    case 0:
      return actions[0];
    case 1:
      return actions[1];
    case 2:
      return actions[2];
  }
  return actions[3];
}

/* ��Ԑ��𓾂� */
int rl_get_state_num(void) { return n_states; }

/* �s�����𓾂� */
int rl_get_action_num(void) { return n_actions; }

/* ��ԍs�����l�𓾂� */
const double *const *rl_get_values(void) {
  return (const double *const *)value;
}

/* �]���l�̃|�C���^�𓾂� */
int *rl_score_ptr(void) { return scores; }

/* �ݒ�𓾂� */
const rl_settings *rl_get_settings(void) { return &rl; }

/* �w�K���𓾂� */
double rl_get_alpha(void) { return rl.alpha; }

/* �������𓾂� */
double rl_get_gamma(void) { return rl.gamma; }

/* Q�l�\�𓾂� */
double **rl_get_q(void) { return value; }

/* Q�l�\��ۑ����� */
int rl_save_Qvalue(const char *filename) {
  FILE *f;
  int i, j;

  if ((f = fopen(filename, "w")) == NULL) {
    ai_print_error("Can't open %s\n", filename);
    return 0;
  }
  fprintf(f, "%d %d\n", n_states, n_actions);
  for (i = 0; i < n_states; i++) {
    for (j = 0; j < n_actions; j++) fprintf(f, "%.8f ", value[i][j]);
    fputc('\n', f);
  }
  fclose(f);
  return 1;
}

/* Q�l�\��ǂݍ��� */
int rl_load_Qvalue(const char *filename) {
  FILE *f;
  int a, s;
  int succeeded;

  if ((f = fopen(filename, "r")) == NULL) {
    /* ai_print_error("Can't open %s\n", filename); */
    return 0;
  }

  succeeded = 0;
  do {
    if (fscanf(f, "%d %d", &s, &a) < 2) break;

    rl_initialize_Qvalue(a, s);

    for (s = 0; s < n_states; s++) {
      for (a = 0; a < n_actions; a++) {
        if (fscanf(f, "%lf", &value[s][a]) < 1) break;
      }
      if (a < n_actions) break;
    }
    if (s < n_states) break;

    succeeded = 1;
  } while (0);

  fclose(f);

  if (!succeeded) {
    ai_print_error("Can't read %s\n", filename);
    return 0;
  }

  return 1;
}

/* ���݂�Q�l��ۑ����� */
void rl_write_Qvalue(const char *filename) {
  FILE *f;
  int i, j;
  static int err = 0;

  if (!filename) return;

  if ((f = fopen(filename, rl_file_open_mode)) == NULL) {
    if (!err) {
      ai_print_error("Can't open %s\n", filename);
      err = 1;
    }
    return;
  }

  for (i = 0; i < n_states; i++) {
    for (j = 0; j < n_actions; j++)
      fprintf(f, "%g%c", value[i][j],
              i == n_states - 1 && j == n_actions - 1 ? '\n' : ',');
  }

  fclose(f);

  strcpy(rl_file_open_mode, "a"); /* 2��ڈȍ~�͒ǋL */
}
