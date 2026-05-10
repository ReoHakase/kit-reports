#ifndef _RL_CORE_H_
#define _RL_CORE_H_

#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "../2-week/rl_types.h"
#include "../common/ai_agent.h"
#include "../common/ai_common.h"
#include "../common/ai_course.h"
#include "../common/ai_print.h"
#include "../e-puck/epuck.h"
#include "../etc/rand.h"

static rl_settings rl;        /* �����ݒ� */
static int n_actions;         /* ��Ԑ� */
static int n_states;          /* �s���� */
static int *scores = NULL;    /* �]���l */
static double **value = NULL; /* ��ԍs�����l�iQ�l�\�j */
static int _atexit_rl_main_finalize = 0;
static char rl_file_open_mode[2] = {0, 0};

/* �ʖ� */
#define MARKER_LEFT ai_course_hint_energy_left
#define ENERGY_LEFT ai_course_hint_energy_left
#define POINT_LEFT ai_course_hint_point_left
#define MARKER_RIGHT ai_course_hint_energy_right
#define ENERGY_RIGHT ai_course_hint_energy_right
#define POINT_RIGHT ai_course_hint_point_right
#define MARKER_BACKWARD ai_course_hint_energy_backward
#define ENERGY_BACKWARD ai_course_hint_energy_backward
#define POINT_BACKWARD ai_course_hint_point_backward
#define ENERGY ai_course_energy
#define POINT ai_course_point
#define WALL ai_course_wall

/* Q�l�\�ۑ��t�@�C���� */
#define QVALUE_FILE_NAME "qvalue.txt"

/* �S�̂̏����� */
int rl_main_initialize(const rl_settings *settings);

/* �S�̂̏I������ */
#ifdef _MSC_VER
int rl_main_finalize(void);
#else
void rl_main_finalize(void);
#endif

/* Q�l�̏����� */
void rl_initialize_Qvalue(int n_of_actions, int n_of_states);

/* �I������ */
void rl_finalize(void);

/* ��Ԃ̏����� */
int rl_initialize_state(void);

/* �\�t�g�}�b�N�X�@�ōs����I������ */
int rl_select_action(int state);

/* �O���[�f�B�@�ōs����I������ */
int rl_select_action_greedy(int state);

/* �\�t�g�}�b�N�X�@�ōs����I������ */
int rl_select_action_softmax(int state);

/* �����_���ɍs����I������ */
int rl_random_action(void);

/* ���݂̏�Ԃ�\������ */
void rl_print_state(int rl_state, int rl_next_state, int rl_action,
                    double reward);

/* Q�l��\������ */
void rl_print_Qvalue(int rl_state, int rl_action, double **q_value);

/* ���l���X�V����i�Ԃ�l�F�X�V����Q�l�j */
double rl_update(int next_state, double reward);

/* ��V�̒l�𓾂� */
double rl_get_reward(void);

/* ��Ԃ�\��������𓾂� */
const char *rl_conv_enum_state(int num);

/* �s����\��������𓾂� */
const char *rl_conv_enum_action(int num);

/* ��Ԑ��𓾂� */
int rl_get_state_num(void);

/* �s�����𓾂� */
int rl_get_action_num(void);

/* ��ԍs�����l�𓾂� */
const double *const *rl_get_values(void);

/* �]���l�̃|�C���^�𓾂� */
int *rl_score_ptr(void);

/* �ݒ�𓾂� */
const rl_settings *rl_get_settings(void);

/* �w�K���𓾂� */
double rl_get_alpha(void);

/* �������𓾂� */
double rl_get_gamma(void);

/* Q�l�\�𓾂� */
double **rl_get_q(void);

/* Q�l�\��ۑ����� */
int rl_save_Qvalue(const char *filename);

/* Q�l�\��ǂݍ��� */
int rl_load_Qvalue(const char *filename);

/* ���݂�Q�l��ۑ����� */
void rl_write_Qvalue(const char *filename);

#endif
