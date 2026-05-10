#include "../ai_settings.h"
#include "ai_common.h"

#if !defined(USE_SIMULATOR) && !defined(USE_EPUCK)
#error USE_SIMULATOR or USE_EPUCK must be defined!
#elif defined(USE_SIMULATOR) && defined(USE_EPUCK)
#error Defining both USE_SIMULATOR and USE_EPUCK is not allowed!
#endif

int using_EPUCK(void)
{
#ifdef USE_EPUCK
	return 1;
#else
	return 0;
#endif
}

int using_SIMULATOR(void)
{
#ifdef USE_SIMULATOR
	return 1;
#else
	return 0;
#endif
}

int def_COM_PORT(void)
{
	return COM_PORT;
}

int def_WEEK(void)
{
	return WEEK;
}

const char *def_COURSE_FILE(void)
{
	static const char *course_file = COURSE_FILE;
	return course_file;
}

int def_YV(void)
{
	return YV;
}

/*
int def_GV(void)
{
	return GV;
}
*/

int def_BV(void)
{
	return BV;
}

int def_PV(void)
{
	return PV;
}

int def_N_COLOR_PIXELS(void)
{
	return N_COLOR_PIXELS;
}

/*
int def_HUE_TH(void)
{
	return HUE_TH;
}
*/

int def_VARIANCE_TH(void)
{
	return VARIANCE_TH;
}

int def_BASE_SPEED(void)
{
	return BASE_SPEED;
}

int def_TURN_SPEED(void)
{
	return TURN_SPEED;
}

int def_SLOW_SPEED(void)
{
	return SLOW_SPEED;
}

double def_AVOID_TH(void)
{
	return AVOID_TH;
}

double def_SURVEY_TH(void)
{
	return SURVEY_TH;
}

int def_TURN_L_DEGREE(void)
{
	return TURN_L_DEGREE;
}

int def_TURN_R_DEGREE(void)
{
	return TURN_R_DEGREE;
}

int def_TURN_B_DEGREE(void)
{
	return TURN_B_DEGREE;
}

double def_STEPS_PER_DEGREE(void)
{
	return STEPS_PER_DEGREE;
}

double def_AVOID_STRENGTH(void)
{
	return AVOID_STRENGTH;
}

int def_RL_NUM_EPISODES(void)
{
	return RL_NUM_EPISODES;
}

int def_RL_NUM_STATES(void)
{
	return RL_NUM_STATES;
}

int def_RL_NUM_ACTIONS(void)
{
	return RL_NUM_ACTIONS;
}

double def_RL_ALPHA(void)
{
	return RL_ALPHA;
}

double def_RL_GAMMA(void)
{
	return RL_GAMMA;
}

int def_RL_UPDATE_QVALUES(void)
{
	return RL_UPDATE_QVALUES;
}

int def_RL_SAVE_QVALUES_FOR_EACH_EPISODE(void)
{
	return RL_SAVE_QVALUES_FOR_EACH_EPISODE;
}

const char *def_RL_QVALUES_FILE_NAME(void)
{
	static const char *rl_qvalues_file_name = RL_QVALUES_FILE_NAME;
	return rl_qvalues_file_name;
}

int def_RL_LOAD_QVALUES(void)
{
	return RL_LOAD_QVALUES;
}

unsigned int def_RL_SEED(void)
{
	return RL_SEED;
}

double def_RL_TAU(void)
{
	return RL_TAU;
}

const char *def_PS_RULE_BASE_FILE(void)
{
	static const char *ps_rule_base_file = PS_RULE_BASE_FILE;
	return ps_rule_base_file;
}

int def_PS_CONFLICT_RESOLUTION_STRATEGY(void)
{
	return PS_CONFLICT_RESOLUTION_STRATEGY;
}

unsigned int def_PS_SEED(void)
{
	return PS_SEED;
}

const char *def_BI_RULE_BASE_FILE(void)
{
	static const char *bi_rule_base_file = BI_RULE_BASE_FILE;
	return bi_rule_base_file;
}

const int *def_BI_CONFLICT_RESOLUTION_STRATEGY(void)
{
	static int strategies[] = BI_CONFLICT_RESOLUTION_STRATEGY;
	return strategies;
}

int def_BI_NUM_COMFLICT_RESOLUTION_STRATEGY(void)
{
	static int strategies[] = BI_CONFLICT_RESOLUTION_STRATEGY;
	return sizeof(strategies) / sizeof(*strategies);
}

const int *def_BI_ALPHA(void)
{
	static int bi_alpha[] = BI_ALPHA;
	return bi_alpha;
}

const int *def_BI_BETA(void)
{
	static int bi_beta[] = BI_BETA;
	return bi_beta;
}

const char *def_BI_CRITERION(void)
{
	static const char *bi_criterion = BI_CRITERION;
	return bi_criterion;
}

double def_BI_EPSILON(void)
{
	return BI_EPSILON;
}

const char *def_BI_CERTAINTY_FILE_NAME(void)
{
	static const char *bi_certainty_file_name = BI_CERTAINTY_FILE_NAME;
	return bi_certainty_file_name;
}

unsigned int def_BI_SEED(void)
{
	return BI_SEED;
}

int using_PRINT_PROX_SENSOR_VALUES(void)
{
#ifdef PRINT_PROX_SENSOR_VALUES
	return 1;
#else
	return 0;
#endif
}

int using_PRINT_AGENT_ACTIONS(void)
{
#ifdef PRINT_AGENT_ACTIONS
	return 1;
#else
	return 0;
#endif
}

int def_MAX_ENERGY(void)
{
#ifdef USE_SIMULATOR
	return MAX_ENERGY;
#else
	return 6;
#endif
}

int def_INITIAL_ENERGY(void)
{
	return def_MAX_ENERGY();
}

int def_MAX_ACTION_NUM(void)
{
	return MAX_ACTION_NUM;
}

int def_MAX_POINT_MARKER_SCORE(void)
{
	return MAX_POINT_MARKER_SCORE;
}

int def_LOG_RESULT_ONLY(void)
{
	return LOG_RESULT_ONLY;
}
