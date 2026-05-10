#include "opencv.h"

void opencv_init(void)
{
	int succeeded;

	succeeded = 0;
	if(!opencv_core246)
	{
		do
		{
			opencv_core246 = LoadLibrary(TEXT("opencv_core246.dll"));
			if(!opencv_core246)
			{
				fprintf(stderr, "Can't load opencv_core246.dll\nError code by GetLastError(): %d\n", GetLastError());
				break;
			}
			opencv_highgui246 = LoadLibrary(TEXT("opencv_highgui246.dll"));
			if(!opencv_highgui246)
			{
				fprintf(stderr, "Can't load opencv_highgui246.dll\nError code by GetLastError(): %d\n", GetLastError());
				break;
			}
			opencv_imgproc246 = LoadLibrary(TEXT("opencv_imgproc246.dll"));
			if(!opencv_imgproc246)
			{
				fprintf(stderr, "Can't load opencv_imgproc246.dll\nError code by GetLastError(): %d\n", GetLastError());
				break;
			}
			succeeded = 1;
		}while(0);

		if(!succeeded)
		{
			opencv_uninit();
			exit(EXIT_FAILURE);
		}

		if(!_atexit_opencv)
		{
			ATEXIT(opencv_uninit);
			_atexit_opencv = 1;
		}
	}
}


ATEXIT_TYPE opencv_uninit(void)
{
	if(opencv_highgui246)
	{
		FreeLibrary(opencv_highgui246);
		opencv_highgui246 = NULL;
	}
	if(opencv_core246)
	{
		FreeLibrary(opencv_core246);
		opencv_core246 = NULL;
	}
	if(opencv_imgproc246)
	{
		FreeLibrary(opencv_imgproc246);
		opencv_imgproc246 = NULL;
	}
	return ATEXIT_RETURN(0);
}


IplImage *cvCreateImage(CvSize size, int depth, int channels)
{
	if(!opencv_core246)
		opencv_init();
	
	if(!_cvCreateImage)
	{
		_cvCreateImage = (__cvCreateImage)GetProcAddress(opencv_core246, "cvCreateImage");
		if(!_cvCreateImage)
		{
			fprintf(stderr, "Can't get address of \"cvCreateImage\"\n");
			exit(EXIT_FAILURE);
		}
	}

	return _cvCreateImage(size, depth, channels);
}


void cvSetZero(IplImage *arr)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvSetZero)
	{
		_cvSetZero = (__cvSetZero)GetProcAddress(opencv_core246, "cvSetZero");
		if(!_cvSetZero)
		{
			fprintf(stderr, "Can't get address of \"cvSetZero\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvSetZero(arr);
}


int cvNamedWindow(const char *name, int flags)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvNamedWindow)
	{
		_cvNamedWindow = (__cvNamedWindow)GetProcAddress(opencv_highgui246, "cvNamedWindow");
		if(!_cvNamedWindow)
		{
			fprintf(stderr, "Can't get address of \"cvNamedWindow\"\n");
			exit(EXIT_FAILURE);
		}
	}

	return _cvNamedWindow(name, flags);
}


void cvShowImage(const char *name, const IplImage *image)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvShowImage)
	{
		_cvShowImage = (__cvShowImage)GetProcAddress(opencv_highgui246, "cvShowImage");
		if(!_cvShowImage)
		{
			fprintf(stderr, "Can't get address of \"cvShowImage\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvShowImage(name, image);
}


int cvWaitKey(int delay)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvWaitKey)
	{
		_cvWaitKey = (__cvWaitKey)GetProcAddress(opencv_highgui246, "cvWaitKey");
		if(!_cvWaitKey)
		{
			fprintf(stderr, "Can't get address of \"cvWaitKey\"\n");
			exit(EXIT_FAILURE);
		}
	}

	return _cvWaitKey(delay);
}


void cvDestroyWindow(const char *name)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvDestroyWindow)
	{
		_cvDestroyWindow = (__cvDestroyWindow)GetProcAddress(opencv_highgui246, "cvDestroyWindow");
		if(!_cvDestroyWindow)
		{
			fprintf(stderr, "Can't get address of \"cvDestroyWindow\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvDestroyWindow(name);
}


void cvReleaseImage(IplImage **image)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvReleaseImage)
	{
		_cvReleaseImage = (__cvReleaseImage)GetProcAddress(opencv_core246, "cvReleaseImage");
		if(!_cvReleaseImage)
		{
			fprintf(stderr, "Can't get address of \"cvReleaseImage\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvReleaseImage(image);
}


void cvFlip(const IplImage *src, IplImage *dst, int flip_mode)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvFlip)
	{
		_cvFlip = (__cvFlip)GetProcAddress(opencv_core246, "cvFlip");
		if(!_cvFlip)
		{
			fprintf(stderr, "Can't get address of \"cvFlip\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvFlip(src, dst, flip_mode);
}


IplImage *cvLoadImage(const char *filename, int flags)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvLoadImage)
	{
		_cvLoadImage = (__cvLoadImage)GetProcAddress(opencv_highgui246, "cvLoadImage");
		if(!_cvLoadImage)
		{
			fprintf(stderr, "Can't get address of \"cvLoadImage\"\n");
			exit(EXIT_FAILURE);
		}
	}

	return _cvLoadImage(filename, flags);
}


CvSize cvGetSize(const IplImage *arr)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvGetSize)
	{
		_cvGetSize = (__cvGetSize)GetProcAddress(opencv_core246, "cvGetSize");
		if(!_cvGetSize)
		{
			fprintf(stderr, "Can't get address of \"cvGetSize\"\n");
			exit(EXIT_FAILURE);
		}
	}

	return _cvGetSize(arr);
}


void cvCvtColor(const IplImage *src, IplImage *dst, int code)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvCvtColor)
	{
		_cvCvtColor = (__cvCvtColor)GetProcAddress(opencv_imgproc246, "cvCvtColor");
		if(!_cvCvtColor)
		{
			fprintf(stderr, "Can't get address of \"cvCvtColor\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvCvtColor(src, dst, code);
}


void cvSplit(const IplImage *src, IplImage *dst0, IplImage *dst1, IplImage *dst2, IplImage *dst3)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvSplit)
	{
		_cvSplit = (__cvSplit)GetProcAddress(opencv_core246, "cvSplit");
		if(!_cvSplit)
		{
			fprintf(stderr, "Can't get address of \"cvSplit\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvSplit(src, dst0, dst1, dst2, dst3);
}


int cvSaveImage(const char *filename, const IplImage *image)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvSaveImage)
	{
		_cvSaveImage = (__cvSaveImage)GetProcAddress(opencv_highgui246, "cvSaveImage");
		if(!_cvSaveImage)
		{
			fprintf(stderr, "Can't get address of \"cvSaveImage\"\n");
			exit(EXIT_FAILURE);
		}
	}

	return _cvSaveImage(filename, image);
}


void cvThreshold(const IplImage *src, IplImage *dst, double threshold, double max_value, int threshold_type)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvThreshold)
	{
		_cvThreshold = (__cvThreshold)GetProcAddress(opencv_imgproc246, "cvThreshold");
		if(!_cvThreshold)
		{
			fprintf(stderr, "Can't get address of \"cvThreshold\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvThreshold(src, dst, threshold, max_value, threshold_type);
}


void cvInRangeS(IplImage *arr, CvScalar lower, CvScalar upper, IplImage *dst)
{
	if(!opencv_core246)
		opencv_init();

	if(!_cvInRangeS)
	{
		_cvInRangeS = (__cvInRangeS)GetProcAddress(opencv_core246, "cvInRangeS");
		if(!_cvInRangeS)
		{
			fprintf(stderr, "Can't get address of \"cvInRangeS\"\n");
			exit(EXIT_FAILURE);
		}
	}

	_cvInRangeS(arr, lower, upper, dst);
}

CvSize cvSize( int width, int height )
{
    CvSize s;

    s.width = width;
    s.height = height;

    return s;
}
