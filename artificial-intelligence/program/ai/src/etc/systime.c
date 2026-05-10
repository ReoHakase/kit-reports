#include "systime.h"

#ifdef MINGW
double get_time(void)
{
	return (double)GetTickCount() / 1000;
}
#else
#ifdef USE_CLOCK_GETTIME
double get_time(void)
{
	struct timespec t;
	clock_gettime(CLOCK_MONOTONIC, &t);
	return (double)t.tv_sec + (double)t.tv_nsec * 1E-9;
}
#else
double get_time(void)
{
	struct timeval t;
	gettimeofday(&t, NULL);
	return (double)t.tv_sec + (double)t.tv_usec * 1E-6;
}
#endif
#endif
