#ifndef IMPROC_H_INCLUDED
#define IMPROC_H_INCLUDED

#include <stdio.h>
#include "../e-puck_sample/opencv.h"
#include "../common/ai_common.h"
#include "../common/ai_print.h"
#include "control.h"

typedef int marker_value;
typedef float feature_value;
typedef unsigned short feature_count;

#define MARKER_UNKNOWN     ((marker_value)0x0000)
#define MARKER_WHITE_BLACK ((marker_value)0x0001)
#define MARKER_WHITE_RED   ((marker_value)0x0002)
#define MARKER_BLACK_BLUE  ((marker_value)0x0004)
#define MARKER_BLACK       ((marker_value)0x0010)
#define MARKER_RED         ((marker_value)0x0020)
#define MARKER_GREEN       ((marker_value)0x0040)
#define MARKER_BLUE        ((marker_value)0x0080)
#define MARKER_YELLOW      ((marker_value)0x0100)
#define MARKER_HORIZONTAL  ((marker_value)0x1000)
#define MARKER_VERTICAL    ((marker_value)0x2000)
#define MARKER_CHECKER     ((marker_value)0x4000)
#define MARKER_SOLID       ((marker_value)0x8000)

#pragma pack(push, 1)
typedef struct {
	feature_value avg_red;
	feature_value avg_green;
	feature_value avg_blue;
	feature_value var_horizontal_red;
	feature_value var_horizontal_green;
	feature_value var_horizontal_blue;
	feature_value var_vertical_red;
	feature_value var_vertical_green;
	feature_value var_vertical_blue;
} epuck_image_feature;

typedef struct {
	epuck_image_feature features;
	feature_count red_pixels;
	feature_count green_pixels;
	feature_count blue_pixels;
	feature_count black_pixels;
	feature_count white_pixels;
} epuck_image_feature_2;

typedef struct {
	epuck_image_feature features;
	feature_count red_pixels;
	feature_count green_pixels;
	feature_count blue_pixels;
	feature_count yellow_pixels;
} epuck_image_feature_3;
#pragma pack(pop)

void epuck_image_RawImageToRGBImage(const BYTE *input /* raw image (by BTcom.c) */, BYTE *output /* RGB image */);
void epuck_image_RawImageToRGBBitmap(const BYTE *input /* raw image (by BTcom.c) */, BYTE *output /* 24bit BMP image */);
void epuck_image_GrayImageToGrayBitmap(const BYTE *input /* grayscale image */, BYTE *output /* 8bit BMP image */);
void epuck_image_RGBImageToGrayImage(const BYTE *input /* RGB image */, BYTE *output /* grayscale image */);
void epuck_image_RGBImageToRGBBitmap(const BYTE *input /* RGB image */, BYTE *output /* 24bit bitmap */);
int epuck_image_SaveAsGrayBMP(const char *filename, const BYTE *buf /* grayscale image */);
int epuck_image_SaveAsRGBBMP(const char *filename, const BYTE *buf /* RGB image */);
int epuck_image_ReadRGBBMP(const char *filename, BYTE *buf /* 24bit BMP */);
void epuck_image_ContrastStretchForEachChannel(BYTE *buf /* RGB Image */);
void epuck_image_HorizontalSobel(const BYTE *input /* grayscale image */, BYTE *output /* filtered image (grayscale image) */);
void epuck_image_VerticalSobel(const BYTE *input /* grayscale image */, BYTE *output /* filtered image (grayscale image) */);
void epuck_image_GetFeature(const BYTE *input /* RGB image */, epuck_image_feature *feature);
void epuck_image_GetFeature2(const BYTE *input /* RGB image */, epuck_image_feature_2 *feature);
void epuck_image_GetFeature3(const BYTE *input /* RGB image */, epuck_image_feature_3 *feature);
marker_value epuck_image_RecognizeMarker(void);
marker_value epuck_image_RecognizeMarker2(void);
marker_value epuck_image_RecognizeMarker3(void);
marker_value epuck_image_RecognizeMarker4(void);
marker_value epuck_image_RecognizeTexture(const epuck_image_feature *feature);
marker_value epuck_image_RecognizeTexture2(const epuck_image_feature *feature, marker_value color);
marker_value epuck_image_RecognizeColor(const epuck_image_feature *feature);
marker_value epuck_image_RecognizeColor2(const epuck_image_feature_2 *feature);
marker_value epuck_image_RecognizeColor3(const epuck_image_feature_3 *feature);
marker_value epuck_image_RecognizeColor4(const BYTE *raw_image);
marker_value epuck_image_RecognizeColorAndTexture(const BYTE *raw_image);
const char *epuck_image_GetMarkerDesc(marker_value marker_flags);

#endif
