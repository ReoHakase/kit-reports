#ifndef RAND_H_
#define RAND_H_

#include <stdlib.h>
#include <string.h>
#include <time.h>

#define RND_N 624
#define RND_M 397
#define MATRIX_A 0x9908b0dfUL   /* constant vector a */
#define UPPER_MASK 0x80000000UL /* most significant w-r bits */
#define LOWER_MASK 0x7fffffffUL /* least significant r bits */

#define INT_RAND_MAX 0x7fffffff
#define UINT_RAND_MAX 0xffffffffU

/*
#define RAND_ID_COMMON 0
#define RAND_ID_RL 1
#define RAND_ID_PS 2
#define RAND_ID_BI 3
*/
#define RAND_ID_COMMON 0
#define RAND_ID_RL 0
#define RAND_ID_PS 0
#define RAND_ID_BI 0

struct _rand_mt {
	unsigned int mt[RND_N];
	int mti;
};
typedef struct _rand_mt rand_mt;

static const unsigned int mag01[] = {0x0UL, MATRIX_A};
static int n_randomizers = 0;
static rand_mt **randomizer = NULL;


void rand_initialize(void);
void rand_finalize(void);
void rand_create(int id);
void rand_srand(int id, unsigned int seed);
unsigned int rand_uint32(int id);
int rand_int32(int id);

#endif /* RAND_H_ */
