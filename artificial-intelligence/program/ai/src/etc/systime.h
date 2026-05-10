#ifndef SYSTIME_H_
#define SYSTIME_H_

#ifdef MINGW
#include <windows.h>
#else
#define USE_CLOCK_GETTIME

#ifdef USE_CLOCK_GETTIME
#include <time.h>
#else
#include <sys/times.h>
#include <stdlib.h>
#endif
#endif

double get_time(void);

#endif /* SYSTIME_H_ */
