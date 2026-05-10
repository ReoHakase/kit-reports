#ifndef _EPUCK_SAMPLE_H_
#define _EPUCK_SAMPLE_H_

#ifndef _CRT_SECURE_NO_DEPRECATE
#define _CRT_SECURE_NO_DEPRECATE
#endif

#define DISP

#include "../e-puck/epuck.h"
#include "../common/ai_print.h"
#include "../common/ai_lib.h"
#include "../etc/keycode.h"
#include "../etc/systime.h"
#ifdef DISP
#include "opencv.h"
#endif

enum epuck_sample_state {
	ess_initial,
	ess_command,
	ess_finish,
	ess_error
};

static enum epuck_sample_state esstate;
static double es_prev_time = 0;

#ifdef DISP
static IplImage *img = NULL;
#endif

int epuck_sample_main(void);
void epuck_sample_initialize(void);
void epuck_sample_send_command(int key);
void epuck_sample_show_help(void);
void epuck_sample_keydown_callback(int key);
double epuck_sample_get_time_elapsed(void);
void epuck_sample_update_time(void);

#ifdef DISP
void epuck_sample_convert_image(BYTE *buf, IplImage *img);
#endif

#endif
