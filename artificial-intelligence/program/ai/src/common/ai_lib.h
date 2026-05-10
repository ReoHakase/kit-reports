#ifndef _AI_LIB_H_
#define _AI_LIB_H_

#include "../common/ai_agent.h"
#include "../common/ai_print.h"

typedef int (*callback_proceed)(void);
typedef int (*callback_get_agent_state)(void);
typedef void (*callback_get_message_arg)(const char *, void *);
typedef void (*callback_get_message)(callback_get_message_arg, void *);
typedef void (*callback_print_enabled)(int);
typedef void (*callback_reset)(void);
typedef void (*libai_console_keydown_callback)(int);

#define AGENT_STATE(x, y, dir) ((x) | ((y) << 8) | ((dir) << 16))

static int **ai_lib_course = NULL;

int ai_lib_get_agent_state(void);
void ai_lib_get_message(callback_get_message_arg cb, void *arg);
void ai_lib_print_enabled(int);
int **ai_lib_get_course(void);
void ai_lib_free_course(void);
void ai_lib_reset(void);

extern int libai_simulator_initialize(int course_width, int course_height, const int * const *course, callback_proceed proceed, callback_get_agent_state get_agent_state, callback_get_message get_message, callback_print_enabled print_enabled, callback_reset reset);
extern int libai_console_initialize(libai_console_keydown_callback callback, callback_get_message get_message, const char *initial_message);
extern void libai_console_notify_message(void);
extern int libai_console_aborted(void);
extern void libai_console_close(void);

#endif
