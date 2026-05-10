#ifndef SLEEP_H_
#define SLEEP_H_

#define USE_USLEEP

#ifdef USE_USLEEP
#include <unistd.h>
#else
#include <windows.h>
#endif

void _sleep_(int milliseconds);

#endif /* SLEEP_H_ */
