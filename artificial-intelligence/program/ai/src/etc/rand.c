#include "rand.h"

void rand_initialize(void)
{
	rand_srand(RAND_ID_COMMON, time(NULL));
}

void rand_finalize(void)
{
	int i;
	for(i=0;i<n_randomizers;i++)
	{
		if(randomizer[i])
			free(randomizer[i]);
	}
	n_randomizers = 0;
	randomizer = NULL;
}

void rand_create(int id)
{
	if(n_randomizers <= id)
	{
		rand_mt **tmp = (rand_mt **)calloc(id + 1, sizeof(*tmp));
		if(n_randomizers)
		{
			memcpy(tmp, randomizer, n_randomizers * sizeof(*randomizer));
			free(randomizer);
		}
		randomizer = tmp;
	}
	else if(randomizer[id])
		return;
	randomizer[id] = (rand_mt *)malloc(sizeof(**randomizer));
}

void rand_srand(int id, unsigned int seed)
{
	rand_mt *r;

	if(n_randomizers <= id || !randomizer[id])
		rand_create(id);

	r = randomizer[id];

	r->mt[0]= seed & 0xffffffffUL;
	for (r->mti=1; r->mti<RND_N; r->mti++)
	{
    	r->mt[r->mti] = (1812433253UL * (r->mt[r->mti-1] ^ (r->mt[r->mti-1] >> 30)) + r->mti);
        r->mt[r->mti] &= 0xffffffffUL;
    }
}

unsigned int rand_uint32(int id)
{
	unsigned int y;
	rand_mt *r = randomizer[id];

	/* mag01[x] = x * MATRIX_A  for x=0,1 */

	if (r->mti >= RND_N) { /* generate N words at one time */
		int kk;

		for (kk=0;kk<RND_N-RND_M;kk++)
		{
			y = (r->mt[kk] & UPPER_MASK) | (r->mt[kk + 1] & LOWER_MASK);
			r->mt[kk] = r->mt[kk + RND_M] ^ (y >> 1) ^ mag01[y & 0x1UL];
		}
		for (;kk<RND_N-1;kk++)
		{
			y = (r->mt[kk] & UPPER_MASK) | (r->mt[kk + 1] & LOWER_MASK);
			r->mt[kk] = r->mt[kk + (RND_M - RND_N)] ^ (y >> 1) ^ mag01[y & 0x1UL];
		}
		y = (r->mt[RND_N - 1] & UPPER_MASK) | (r->mt[0] & LOWER_MASK);
		r->mt[RND_N - 1] = r->mt[RND_M - 1] ^ (y >> 1) ^ mag01[y & 0x1UL];

		r->mti = 0;
    }

	y = r->mt[r->mti++];

	/* Tempering */
	y ^= (y >> 11);
	y ^= (y << 7) & 0x9d2c5680UL;
	y ^= (y << 15) & 0xefc60000UL;
	y ^= (y >> 18);

	return y;
}

int rand_int32(int id)
{
	return (int)(rand_uint32(id) & 0x7fffffff);
}

