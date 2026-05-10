#include "ai_lib.h"

int ai_lib_get_agent_state(void)
{
	ai_agent *state;
	int dir;

	state = ai_agent_get_state();
	if(state->way == ai_way_east)
		dir = 0;
	else if(state->way == ai_way_west)
		dir = 1;
	else if(state->way == ai_way_south)
		dir = 2;
	else /* state->way == ai_way_north */
		dir = 3;

	return AGENT_STATE(state->x, state->y, dir);
}


void ai_lib_get_message(callback_get_message_arg cb, void *arg)
{
	ai_print_get_message(cb, arg, 1);
}


void ai_lib_print_enabled(int enabled)
{
	ai_print_enabled(enabled);
}


int **ai_lib_get_course(void)
{
	const int course_width = ai_course_get_width();
	const int course_height = ai_course_get_height();
	const ai_course * const *course = ai_course_get_course();
	int x, y;

	ai_lib_free_course();
	ai_lib_course = (int **)malloc(course_height * sizeof(*ai_lib_course));
	for(y=0;y<course_height;y++)
	{
		ai_lib_course[y] = (int *)malloc(course_width * sizeof(**ai_lib_course));
		for(x=0;x<course_width;x++)
			ai_lib_course[y][x] = course[y][x].type;
	}

	return ai_lib_course;
}


void ai_lib_free_course(void)
{
	int i;

	if(ai_lib_course)
	{
		for(i=ai_course_get_height()-1;i>=0;i--)
			free(ai_lib_course[i]);
		free(ai_lib_course);
		ai_lib_course = NULL;
	}
}


void ai_lib_reset(void)
{
	ai_main();
}
