#ifndef OUTPUT_H_
#define OUTPUT_H_

#include <stdio.h>
#include "../common/ai_print.h"

int _fflush(FILE *stream);

#ifndef fprintf
#define fprintf ai_fprintf
#endif

#ifndef printf
#define printf ai_printf
#endif

#ifndef fflush
#define fflush _fflush
#endif

#endif /* OUTPUT_H_ */
