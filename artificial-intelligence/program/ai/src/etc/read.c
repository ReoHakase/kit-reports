#include "read.h"

char *fgets_crlf(char *s, int size, FILE *stream)
{
	int c;
	char *p;

	p = s;
	while(1)
	{
		if(p - s >= size - 1)
		{
			*p = 0;
			break;
		}
		c = fgetc(stream);
		if(c == 0x0A)
		{
			*p++ = 0x0A;
			*p = 0;
			break;
		}
		if(c == EOF)
		{
			*p = 0;
			if(s == p)
				return NULL;
			break;
		}
		if(c != 0x0D)
			*p++ = (char)c;
	}

	return s;
}
