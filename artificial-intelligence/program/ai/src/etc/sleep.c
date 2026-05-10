#include "sleep.h"

#ifdef USE_USLEEP
void _sleep_(int milliseconds)
{
	usleep(milliseconds * 1000);
}
#else
void _sleep_(int milliseconds)
{
	Sleep(milliseconds);
}
#endif
