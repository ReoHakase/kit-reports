#ifndef _OPENCV_H_
#define _OPENCV_H_

#include <Windows.h>
#include <stdio.h>
#include "../common/ai_defs.h"

struct _IplROI
{
    int  coi; /* 0 - no COI (all channels are selected), 1 - 0th channel is selected ...*/
    int  xOffset;
    int  yOffset;
    int  width;
    int  height;
};
typedef struct _IplROI IplROI;

struct _IplImage
{
    int  nSize;             /* sizeof(IplImage) */
    int  ID;                /* version (=0)*/
    int  nChannels;         /* Most of OpenCV functions support 1,2,3 or 4 channels */
    int  alphaChannel;      /* Ignored by OpenCV */
    int  depth;             /* Pixel depth in bits: IPL_DEPTH_8U, IPL_DEPTH_8S, IPL_DEPTH_16S,
                               IPL_DEPTH_32S, IPL_DEPTH_32F and IPL_DEPTH_64F are supported.  */
    char colorModel[4];     /* Ignored by OpenCV */
    char channelSeq[4];     /* ditto */
    int  dataOrder;         /* 0 - interleaved color channels, 1 - separate color channels.
                               cvCreateImage can only create interleaved images */
    int  origin;            /* 0 - top-left origin,
                               1 - bottom-left origin (Windows bitmaps style).  */
    int  align;             /* Alignment of image rows (4 or 8).
                               OpenCV ignores it and uses widthStep instead.    */
    int  width;             /* Image width in pixels.                           */
    int  height;            /* Image height in pixels.                          */
    struct _IplROI *roi;    /* Image ROI. If NULL, the whole image is selected. */
    struct _IplImage *maskROI;      /* Must be NULL. */
    void  *imageId;                 /* "           " */
    /* struct _IplTileInfo *tileInfo; */  /* "           " */
	void *tileinfo;
    int  imageSize;         /* Image data size in bytes
                               (==image->height*image->widthStep
                               in case of interleaved data)*/
    char *imageData;        /* Pointer to aligned image data.         */
    int  widthStep;         /* Size of aligned image row in bytes.    */
    int  BorderMode[4];     /* Ignored by OpenCV.                     */
    int  BorderConst[4];    /* Ditto.                                 */
    char *imageDataOrigin;  /* Pointer to very origin of image data
                               (not necessarily aligned) -
                               needed for correct deallocation */
};
typedef struct _IplImage IplImage;

typedef struct
{
    int width;
    int height;
}
CvSize;
CvSize cvSize( int width, int height );

typedef struct CvScalar
{
    double val[4];
}
CvScalar;

static HMODULE opencv_core246 = NULL;
static HMODULE opencv_highgui246 = NULL;
static HMODULE opencv_imgproc246 = NULL;

static int _atexit_opencv = 0;

void opencv_init(void);
ATEXIT_TYPE opencv_uninit(void);

#define IPL_DEPTH_8U 8
typedef IplImage * (*__cvCreateImage)(CvSize, int, int);
static __cvCreateImage _cvCreateImage = NULL;
IplImage *cvCreateImage(CvSize size, int depth, int channels);

typedef void (*__cvSetZero)(IplImage *);
static __cvSetZero _cvSetZero = NULL;
void cvSetZero(IplImage *arr);

#define CV_WINDOW_AUTOSIZE 0x00000001
typedef int (*__cvNamedWindow)(const char *, int);
static __cvNamedWindow _cvNamedWindow = NULL;
int cvNamedWindow(const char *name, int flags);

typedef int (*__cvShowImage)(const char *, const IplImage *);
static __cvShowImage _cvShowImage = NULL;
void cvShowImage(const char *name, const IplImage *image);

typedef int (*__cvWaitKey)(int);
static __cvWaitKey _cvWaitKey = NULL;
int cvWaitKey(int delay);

typedef void (*__cvDestroyWindow)(const char *);
static __cvDestroyWindow _cvDestroyWindow = NULL;
void cvDestroyWindow(const char *name);

typedef void (*__cvReleaseImage)(IplImage **);
static __cvReleaseImage _cvReleaseImage = NULL;
void cvReleaseImage(IplImage **image);

typedef void (*__cvFlip)(const IplImage *, IplImage *, int);
static __cvFlip _cvFlip = NULL;
void cvFlip(const IplImage *src, IplImage *dst, int flip_mode);

#define CV_LOAD_IMAGE_COLOR 1
typedef IplImage * (*__cvLoadImage)(const char *, int);
static __cvLoadImage _cvLoadImage = NULL;
IplImage *cvLoadImage(const char *filename, int flags);

typedef CvSize (*__cvGetSize)(const IplImage *);
static __cvGetSize _cvGetSize = NULL;
CvSize cvGetSize(const IplImage *arr);

#define CV_BGR2HSV 40
typedef void (*__cvCvtColor)(const IplImage *, IplImage *, int);
static __cvCvtColor _cvCvtColor = NULL;
void cvCvtColor(const IplImage *src, IplImage *dst, int code);

typedef void (*__cvSplit)(const IplImage *, IplImage *, IplImage *, IplImage *, IplImage *);
static __cvSplit _cvSplit = NULL;
void cvSplit(const IplImage *src, IplImage *dst0, IplImage *dst1, IplImage *dst2, IplImage *dst3);

typedef int (*__cvSaveImage)(const char *, const IplImage *);
static __cvSaveImage _cvSaveImage = NULL;
int cvSaveImage(const char *filename, const IplImage *image);

typedef void (*__cvInRangeS)(IplImage *arr, CvScalar lower, CvScalar upper, IplImage *dst);
static __cvInRangeS _cvInRangeS = NULL;
void cvInRangeS(IplImage *arr, CvScalar lower, CvScalar upper, IplImage *dst);

#define CV_THRESH_BINARY 0
#define CV_THRESH_BINARY_INV 1
#define CV_THRESH_OTSU 8
#define CV_THRESH_TOZERO 3
#define CV_THRESH_TOZERO_INV 4
typedef void (*__cvThreshold)(const IplImage *, IplImage *, double, double, int);
static __cvThreshold _cvThreshold = NULL;
void cvThreshold(const IplImage *src, IplImage *dst, double threshold, double max_value, int threshold_type);

#endif
