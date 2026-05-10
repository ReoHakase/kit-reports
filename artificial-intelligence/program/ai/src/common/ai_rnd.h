#ifndef _AI_RND_H_
#define _AI_RND_H_

#include "../etc/rand.h"

#define DEFAULT_SEED ((unsigned int)time(NULL))

/* 0～x-1の乱数を返すマクロ */
#define RAND(x)  ((int)((x) * (rand_uint32(RAND_ID_COMMON) / (UINT_RAND_MAX + 1.0))))

/* 0以上1未満の乱数を返すマクロ */
#define RAND_R(x) (rand_uint32(RAND_ID_COMMON) / (UINT_RAND_MAX + 1.0))

#endif
