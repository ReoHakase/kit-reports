#include <assert.h>
#include <math.h>
#include "improc.h"
#include "../etc/output.h"

#define RECOGNITION_METHOD 2

#if 0
void epuck_image_RawImageToRGBImage(const BYTE *input /* raw image (by BTcom.c) */, BYTE *output /* RGB image */)
{
	/* const int mode = (int)input[0]; */
	const int width = (int)input[1];
	const int height = (int)input[2];
	const int pixels = width * height;
	int i;
	const BYTE *p_in = input + 3;	/* これが正しいはずだが何故か認識率が非常に悪くなる */
	BYTE *p_out = output;

	for(i=0;i<pixels;i++)
	{
		p_out[0] = (p_in[1] & 0x1F) << 3;
		p_out[1] = ((p_in[0] & 0x07) << 5) | ((p_in[1] & 0xE0) >> 3);
		p_out[2] = p_in[0] & 0xF1;
		p_in += 2;
		p_out += 3;
	}
}
#else
void epuck_image_RawImageToRGBImage(const BYTE *input /* raw image (by BTcom.c) */, BYTE *output /* RGB image */)
{
	/* const int mode = (int)input[0]; */
	const int width = (int)input[1];
	const int height = (int)input[2];
	const int pixels = width * height;
	int i;
	const BYTE *p_in = input;
	BYTE *p_out = output;	/* これは間違っているが認識率は高い */

	for(i=0;i<pixels;i++)
	{
		p_out[0] = (p_in[0] & 0x1F) << 3;
		p_out[1] = ((p_in[1] & 0x07) << 5) | ((p_in[0] & 0xE0) >> 3);
		p_out[2] = p_in[1] & 0xF1;
		p_in += 2;
		p_out += 3;
	}
}
#endif

void epuck_image_RawImageToRGBBitmap(const BYTE *input /* raw image (by BTcom.c) */, BYTE *output /* 24bit BMP image */)
{
	/* const int mode = (int)input[0]; */
	const int width = (int)input[1];
	const int height = (int)input[2];
	const int pixels = width * height;
	const int pad = width & 3;
	int x, y;
	const BYTE *p_in = input;
	BYTE *p_out = output;

	if(!pad)
	{
		epuck_image_RawImageToRGBImage(input, output);
		return;
	}

	for(y=0;y<height;y++)
	{
		for(x=0;x<width;x++)
		{
			p_out[0] = (p_in[0] & 0x1F) << 3;
			p_out[1] = ((p_in[1] & 0x07) << 5) | ((p_in[0] & 0xE0) >> 3);
			p_out[2] = p_in[1] & 0xF1;
			p_in += 2;
			p_out += 3;
		}
		memset(p_out, 0, pad);
		p_out += pad;
	}
}

void epuck_image_GrayImageToGrayBitmap(const BYTE *input /* grayscale image */, BYTE *output /* 8bit BMP image */)
{
	const int pad = (4 - (IMG_W & 3)) & 3;
	int y;
	const BYTE *p_in = input;
	BYTE *p_out = output;

	if(pad)
	{
		for(y=0;y<IMG_H;y++)
		{
			memcpy(p_out, p_in, IMG_W);
			p_out += IMG_W;
			memset(p_out, 0, pad);
			p_out += pad;
			p_in += IMG_W;
		}
	}
	else
		memcpy(p_out, p_in, IMG_W * IMG_H);
}

void epuck_image_RGBImageToGrayImage(const BYTE *input /* RGB image */, BYTE *output /* grayscale image */)
{
	int x, y;
	const BYTE *p_input = input;
	BYTE *p_output = output;

	for(y=0;y<IMG_H;y++)
	{
		for(x=0;x<IMG_W;x++)
		{
			*p_output++ = (BYTE)(((int)p_input[0] + (int)p_input[1] + (int)p_input[2]) / 3);
			p_input += 3;
		}
	}
}

void epuck_image_RGBImageToRGBBitmap(const BYTE *input /* RGB image */, BYTE *output /* 24bit bitmap */)
{
	int y;
	const int pad = IMG_W & 3;
	const int bpl = IMG_W * 3;
	const BYTE *p_in = input;
	BYTE *p_out = output;

	if(pad)
	{
		for(y=0;y<IMG_H;y++)
		{
			memcpy(p_out, p_in, bpl);
			p_out += bpl;
			memset(p_out, 0, pad);
			p_out += pad;
			p_in += bpl;
		}
	}
	else
		memcpy(output, input, IMG_W * IMG_H * 3);
}

int epuck_image_SaveAsGrayBMP(const char *filename, const BYTE *buf /* grayscale image */)
{
	BITMAPFILEHEADER bmf;
	BITMAPINFOHEADER bmi;
	BYTE *tmpbuf;
	DWORD tmp;
	RGBQUAD pal[256];
	HANDLE hFile;
	int pad = (4 - (IMG_W & 3)) & 3;
	int i;
	int result = 0;

	memset(&bmi, 0, sizeof(bmi));
	memset(&bmf, 0, sizeof(bmf));

	bmi.biBitCount = 8;
	bmi.biClrImportant = 0;
	bmi.biClrUsed = 256;
	bmi.biHeight = IMG_H;
	bmi.biPlanes = 1;
	bmi.biSize = sizeof(bmi);
	bmi.biSizeImage = (IMG_W + pad) * IMG_H;
	bmi.biWidth = IMG_W;
	bmf.bfOffBits = sizeof(bmf) + sizeof(bmi) + 256 * sizeof(RGBQUAD);
	bmf.bfSize = bmf.bfOffBits + bmi.biSizeImage;
	bmf.bfType = *(WORD *)"BM";

	for(i=0;i<256;i++)
	{
		pal[i].rgbBlue = pal[i].rgbGreen = pal[i].rgbRed = (BYTE)i;
		pal[i].rgbReserved = 0;
	}

	tmpbuf = (BYTE *)malloc(bmi.biSizeImage);
	assert(tmpbuf);
	epuck_image_GrayImageToGrayBitmap(buf, tmpbuf);

	if((hFile = CreateFile(filename, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL)) == INVALID_HANDLE_VALUE)
		fprintf(stderr, "cannot open %s\n", filename);
	else
	{
		result = 1;
		WriteFile(hFile, &bmf, sizeof(bmf), &tmp, NULL);
		result = result && (tmp == sizeof(bmf));
		WriteFile(hFile, &bmi, sizeof(bmi), &tmp, NULL);
		result = result && (tmp == sizeof(bmi));
		WriteFile(hFile, pal, sizeof(pal), &tmp, NULL);
		result = result && (tmp == sizeof(pal));
		WriteFile(hFile, tmpbuf, bmi.biSizeImage, &tmp, NULL);
		result = result && (tmp == bmi.biSizeImage);
		CloseHandle(hFile);
	}

	free(tmpbuf);

	return result;
}

int epuck_image_SaveAsRGBBMP(const char *filename, const BYTE *buf /* RGB image */)
{
	BITMAPFILEHEADER bmf;
	BITMAPINFOHEADER bmi;
	BYTE *tmpbuf;
	HANDLE hFile;
	DWORD tmp;
	int result = 0;

	memset(&bmi, 0, sizeof(bmi));
	memset(&bmf, 0, sizeof(bmf));

	bmi.biBitCount = 24;
	bmi.biHeight = IMG_H;
	bmi.biPlanes = 1;
	bmi.biSize = sizeof(bmi);
	bmi.biSizeImage = (IMG_W * 3 + (IMG_W & 3)) * IMG_H;
	bmi.biWidth = IMG_W;
	bmf.bfOffBits = sizeof(bmi) + sizeof(bmf);
	bmf.bfSize = bmf.bfOffBits + bmi.biSizeImage;
	bmf.bfType = *(WORD *)"BM";

	tmpbuf = (BYTE *)malloc(bmi.biSizeImage);
	assert(tmpbuf);
	epuck_image_RGBImageToRGBBitmap(buf, tmpbuf);

	if((hFile = CreateFile(filename, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL)) == INVALID_HANDLE_VALUE)
		fprintf(stderr, "cannot open %s\n", filename);
	else
	{
		result = 1;
		WriteFile(hFile, &bmf, sizeof(bmf), &tmp, NULL);
		result = result && (tmp == sizeof(buf));
		WriteFile(hFile, &bmi, sizeof(bmi), &tmp, NULL);
		result = result && (tmp == sizeof(bmi));
		WriteFile(hFile, tmpbuf, bmi.biSizeImage, &tmp, NULL);
		result = result && (tmp == bmi.biSizeImage);
		CloseHandle(hFile);
	}

	free(tmpbuf);

	return result;
}

int epuck_image_ReadRGBBMP(const char *filename, BYTE *buf /* 24bit BMP */)
{
	HANDLE hFile;
	BITMAPFILEHEADER *bmf;
	BITMAPINFOHEADER *bmi;
	DWORD tmp;
	BYTE *tmpbuf = NULL;
	const BYTE *p_in;
	BYTE *p_out;
	int y, pad, bpl;
	int result = 0;

	if((hFile = CreateFile(filename, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL)) == INVALID_HANDLE_VALUE)
	{
		fprintf(stderr, "cannot open %s\n", filename);
		return 0;
	}
	do
	{
		tmp = GetFileSize(hFile, NULL);
		tmpbuf = (BYTE *)malloc(tmp);
		assert(tmpbuf);
		if(!ReadFile(hFile, tmpbuf, tmp, &tmp, NULL))
			break;
		bmf = (BITMAPFILEHEADER *)tmpbuf;
		bmi = (BITMAPINFOHEADER *)(tmpbuf + sizeof(*bmf));
		if(bmf->bfType != *(DWORD *)"BM" || bmi->biBitCount != 24 || bmf->bfOffBits != sizeof(*bmf) + sizeof(*bmi))
			break;
		assert(bmi->biWidth == IMG_W && bmi->biHeight == IMG_H);
		pad = bmi->biWidth & 3;
		bpl = bmi->biWidth * 3;
		p_in = tmpbuf + bmf->bfOffBits;
		p_out = buf;
		for(y=0;y<bmi->biHeight;y++)
		{
			memcpy(p_out, p_in, bpl);
			p_out += bpl;
			p_in += bpl + pad;
		}
		result = 1;
	}while(0);

	if(tmpbuf)
		free(tmpbuf);
	CloseHandle(hFile);

	return result;
}

void epuck_image_ContrastStretchForEachChannel(BYTE *buf /* RGB Image */)
{
	int min_i[3], max_i[3], d_i[3];
	const int imgsize = IMG_W * IMG_H;
	const BYTE *p_in = buf;
	BYTE *p_out = buf;
	int i, j;

	for(i=0;i<3;i++)
		min_i[i] = max_i[i] = p_in[i];

	p_in += 3;
	for(i=1;i<imgsize;i++,p_in+=3)
	{
		for(j=0;j<3;j++)
		{
			if(p_in[j] < min_i[j])
				min_i[j] = p_in[j];
			else if(p_in[j] > max_i[j])
				max_i[j] = p_in[j];
		}
	}

	for(i=0;i<3;i++)
		d_i[i] = max_i[i] - min_i[i];

	for(i=0;i<imgsize;i++,p_out+=3)
	{
		for(j=0;j<3;j++)
		{
			p_out[j] = d_i[j] ? (BYTE)((int)(p_out[j] - min_i[j]) * 255 / (int)d_i[j]) : 0;
		}
	}
}

void epuck_image_VerticalSobel(const BYTE *input /* grayscale image */, BYTE *output /* filtered image (grayscale image) */)
{
	int x, y;
	int tmp;
	const BYTE *p_input;
	BYTE *p_output;

	memset(output, 0, IMG_W * IMG_H);

	for(y=1;y<IMG_H-1;y++)
	{
		p_input = input + y * IMG_W + 1;
		p_output = output + (p_input - input);
		for(x=1;x<IMG_W-1;x++,p_input++)
		{
			tmp = -(int)p_input[-IMG_W-1] + (int)p_input[-IMG_W+1] - 2 * (int)p_input[-1] + 2 * (int)p_input[1] - (int)p_input[IMG_W-1] + (int)p_input[IMG_W+1];
			*p_output++ = tmp <= 0 ? 0 : (tmp >= 255 ? 255 : (BYTE)tmp);
		}
	}
}

void epuck_image_HorizontalSobel(const BYTE *input /* grayscale image */, BYTE *output /* filtered image (grayscale image) */)
{
	int x, y;
	int tmp;
	const BYTE *p_input;
	BYTE *p_output;

	memset(output, 0, IMG_W * IMG_H);

	for(y=1;y<IMG_H-1;y++)
	{
		p_input = input + y * IMG_W + 1;
		p_output = output + (p_input - input);
		for(x=1;x<IMG_W-1;x++,p_input++)
		{
			tmp = -(int)p_input[-IMG_W-1] - 2 * (int)p_input[-IMG_W] - (int)p_input[-IMG_W+1] + (int)p_input[IMG_W-1] + 2 * (int)p_input[IMG_W] + (int)p_input[IMG_W+1];
			*p_output++ = tmp <= 0 ? 0 : (tmp >= 255 ? 255 : (BYTE)tmp);
		}
	}
}

#define THRESHOLD_RED 100
#define THRESHOLD_RED_COEF_R  4
#define THRESHOLD_RED_COEF_GB 3
#define THRESHOLD_GREEN 100
#define THRESHOLD_GREEN_COEF_G  4
#define THRESHOLD_GREEN_COEF_RB 3
#define THRESHOLD_BLUE 100
#define THRESHOLD_BLUE_COEF_B  4
#define THRESHOLD_BLUE_COEF_RG 3
#define THRESHOLD_YELLOW_RED 100
#define THRESHOLD_YELLOW_GREEN 100
#define THRESHOLD_YELLOW_COEF_RG 1
#define THRESHOLD_YELLOW_COEF_B 3
void epuck_image_GetFeature3(const BYTE *input /* RGB image */, epuck_image_feature_3 *feature)
{
	int x, y;
	const BYTE *p_input = input;
	unsigned char r, g, b;
	memset(feature, 0, sizeof(*feature));

	epuck_image_GetFeature(input, &(feature->features));

	for(y=0;y<IMG_H;y++)
	{
		for(x=0;x<IMG_W;x++)
		{
			b = p_input[0];
			g = p_input[1];
			r = p_input[2];
			if(r >= THRESHOLD_YELLOW_RED && g >= THRESHOLD_YELLOW_GREEN && (r + g) * THRESHOLD_YELLOW_COEF_RG >= b * THRESHOLD_YELLOW_COEF_B)
				(feature->yellow_pixels)++;
			else if(r >= THRESHOLD_RED && r * THRESHOLD_RED_COEF_R >= (g + b) * THRESHOLD_RED_COEF_GB)
				(feature->red_pixels)++;
			else if(g >= THRESHOLD_GREEN && g * THRESHOLD_GREEN_COEF_G >= (r + b) * THRESHOLD_GREEN_COEF_RB)
				(feature->green_pixels)++;
			else if(b >= THRESHOLD_BLUE && b * THRESHOLD_BLUE_COEF_B >= (r + g) * THRESHOLD_BLUE_COEF_RG)
				(feature->blue_pixels)++;
			p_input += 3;
		}
	}
}
#undef THRESHOLD_YELLOW_COEF_B
#undef THRESHOLD_YELLOW_COEF_RG
#undef THRESHOLD_YELLOW_GREEN
#undef THRESHOLD_YELLOW_RED
#undef THRESHOLD_BLUE_COEF_RG
#undef THRESHOLD_BLUE_COEF_B
#undef THRESHOLD_BLUE
#undef THRESHOLD_GREEN_COEF_RB
#undef THRESHOLD_GREEN_COEF_G
#undef THRESHOLD_GREEN
#undef THRESHOLD_RED_COEF_GB
#undef THRESHOLD_RED_COEF_R
#undef THRESHOLD_RED


#define THRESHOLD_WHITE 100
#define THRESHOLD_BLACK  64
#define THRESHOLD_RED 100
#define THRESHOLD_RED_COEF_R  4
#define THRESHOLD_RED_COEF_GB 3
#define THRESHOLD_GREEN 100
#define THRESHOLD_GREEN_COEF_G  4
#define THRESHOLD_GREEN_COEF_RB 3
#define THRESHOLD_BLUE 100
#define THRESHOLD_BLUE_COEF_B  4
#define THRESHOLD_BLUE_COEF_RG 3
void epuck_image_GetFeature2(const BYTE *input /* RGB image */, epuck_image_feature_2 *feature)
{
	int x, y;
	const BYTE *p_input = input;
	unsigned char r, g, b;
	memset(feature, 0, sizeof(*feature));

	epuck_image_GetFeature(input, &(feature->features));

	for(y=0;y<IMG_H;y++)
	{
		for(x=0;x<IMG_W;x++)
		{
			b = p_input[0];
			g = p_input[1];
			r = p_input[2];
			if(b >= THRESHOLD_WHITE && g >= THRESHOLD_WHITE && r >= THRESHOLD_WHITE)
				(feature->white_pixels)++;
			else if(b <= THRESHOLD_BLACK && g <= THRESHOLD_BLACK && r <= THRESHOLD_BLACK)
				(feature->black_pixels)++;
			else
			{
				if(r >= THRESHOLD_RED && r * THRESHOLD_RED_COEF_R >= (g + b) * THRESHOLD_RED_COEF_GB)
					(feature->red_pixels)++;
				else if(g >= THRESHOLD_GREEN && g * THRESHOLD_GREEN_COEF_G >= (r + b) * THRESHOLD_GREEN_COEF_RB)
					(feature->green_pixels)++;
				else if(b >= THRESHOLD_BLUE && b * THRESHOLD_BLUE_COEF_B >= (r + g) * THRESHOLD_BLUE_COEF_RG)
					(feature->blue_pixels)++;
			}
			p_input += 3;
		}
	}
}
#undef THRESHOLD_BLUE_COEF_RG
#undef THRESHOLD_BLUE_COEF_B
#undef THRESHOLD_BLUE
#undef THRESHOLD_GREEN_COEF_RB
#undef THRESHOLD_GREEN_COEF_G
#undef THRESHOLD_GREEN
#undef THRESHOLD_RED_COEF_GB
#undef THRESHOLD_RED_COEF_R
#undef THRESHOLD_RED
#undef THRESHOLD_BLACK
#undef THRESHOLD_WHITE

void epuck_image_GetFeature(const BYTE *input /* RGB image */, epuck_image_feature *feature)
{
	int x, y;
	unsigned int r = 0;
	unsigned int g = 0;
	unsigned int b = 0;
	unsigned int h_r[IMG_H], h_g[IMG_H], h_b[IMG_H];
	unsigned int v_r[IMG_W], v_g[IMG_W], v_b[IMG_W];
	unsigned int v_h_r = 0, v_h_g = 0, v_h_b = 0;
	unsigned int v_v_r = 0, v_v_g = 0, v_v_b = 0;
	const unsigned int pixels = IMG_W * IMG_H;
	const BYTE *p_input = input;
	int tmp;

	memset(h_r, 0, sizeof(h_r));
	memset(h_g, 0, sizeof(h_g));
	memset(h_b, 0, sizeof(h_b));
	memset(v_r, 0, sizeof(v_r));
	memset(v_g, 0, sizeof(v_g));
	memset(v_b, 0, sizeof(v_b));

	for(y=0;y<IMG_H;y++)
	{
		for(x=0;x<IMG_W;x++)
		{
			b += p_input[0];
			h_b[y] += p_input[0];
			v_b[x] += p_input[0];
			g += p_input[1];
			h_g[y] += p_input[1];
			v_g[x] += p_input[1];
			r += p_input[2];
			h_r[y] += p_input[2];
			v_r[x] += p_input[2];
			p_input += 3;
		}
	}

	feature->avg_red = (feature_value)r / (feature_value)pixels;
	feature->avg_green = (feature_value)g / (feature_value)pixels;
	feature->avg_blue = (feature_value)b / (feature_value)pixels;

	for(x=0;x<IMG_W;x++)
	{
		v_r[x] /= IMG_H;
		v_g[x] /= IMG_H;
		v_b[x] /= IMG_H;
	}
	for(y=0;y<IMG_H;y++)
	{
		h_r[y] /= IMG_W;
		h_g[y] /= IMG_W;
		h_b[y] /= IMG_W;
	}

	p_input = input;
	for(y=0;y<IMG_H;y++)
	{
		for(x=0;x<IMG_W;x++)
		{
			b = p_input[0];
			g = p_input[1];
			r = p_input[2];
			tmp = (int)b - (int)h_b[y];
			v_h_b += tmp >= 0 ? tmp : -tmp;
			tmp = (int)g - (int)h_g[y];
			v_h_g += tmp >= 0 ? tmp : -tmp;
			tmp = (int)r - (int)h_r[y];
			v_h_r += tmp >= 0 ? tmp : -tmp;
			tmp = (int)b - (int)v_b[x];
			v_v_b += tmp >= 0 ? tmp : -tmp;
			tmp = (int)g - (int)v_g[x];
			v_v_g += tmp >= 0 ? tmp : -tmp;
			tmp = (int)r - (int)v_r[x];
			v_v_r += tmp >= 0 ? tmp : -tmp;
			p_input += 3;
		}
	}

	feature->var_horizontal_red = (feature_value)v_h_r / (feature_value)pixels;
	feature->var_horizontal_green = (feature_value)v_h_g / (feature_value)pixels;
	feature->var_horizontal_blue = (feature_value)v_h_b / (feature_value)pixels;
	feature->var_vertical_red = (feature_value)v_v_r / (feature_value)pixels;
	feature->var_vertical_green = (feature_value)v_v_g / (feature_value)pixels;
	feature->var_vertical_blue = (feature_value)v_v_b / (feature_value)pixels;
}

marker_value epuck_image_RecognizeMarker4(void)
{
	/* BYTE buf_raw[IMG_W * IMG_H * 2 + 4]; */
	BYTE buf_raw[IMG_W * IMG_H * 2 + 3];
	/* #if defined(YV) && defined(GV) && defined(BV) && defined(N_COLOR_PIXELS) && defined(HUE_TH) && defined(VARIANCE_TH) */
#if 1
	marker_value marker_flags;
#else
	BYTE buf_rgb[IMG_W * IMG_H * 3];
	epuck_image_feature_3 feature;
	marker_value marker_flags_t, marker_flags_c;
#endif

	epuck_getImage(buf_raw);

	/* #if defined(YV) && defined(GV) && defined(BV) && defined(N_COLOR_PIXELS) && defined(HUE_TH) && defined(VARIANCE_TH) */
#if 1
	marker_flags = epuck_image_RecognizeColorAndTexture(buf_raw);
	if(marker_flags == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	return marker_flags;
#else
	epuck_image_RawImageToRGBImage(buf_raw, buf_);
	epuck_image_SaveAsRGBBMP("capturedImage.bmp", buf_rgb);
	epuck_image_ContrastStretchForEachChannel(buf_rgb);
	epuck_image_GetFeature3(buf_rgb, &feature);
	//	printf("R=%d, G=%d, B=%d, Y=%d\n", feature.red_pixels, feature.green_pixels, feature.blue_pixels, feature.yellow_pixels);

	marker_flags_c = epuck_image_RecognizeColor3(&feature);
	if(marker_flags_c == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	marker_flags_t = epuck_image_RecognizeTexture2(&(feature.features), marker_flags_c);
	if(marker_flags_t == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	return marker_flags_t | marker_flags_c;
#endif
}

marker_value epuck_image_RecognizeMarker3(void)
{
	/* BYTE buf_raw[IMG_W * IMG_H * 2 + 4]; */
	BYTE buf_raw[IMG_W * IMG_H * 2 + 3];
	BYTE buf_rgb[IMG_W * IMG_H * 3];
	epuck_image_feature_3 feature;
	marker_value marker_flags_t, marker_flags_c;

	epuck_getImage(buf_raw);
	epuck_image_RawImageToRGBImage(buf_raw, buf_rgb);
	/* epuck_image_SaveAsRGBBMP("out.bmp", buf_rgb); */
	epuck_image_ContrastStretchForEachChannel(buf_rgb);
	epuck_image_GetFeature3(buf_rgb, &feature);
	/* printf("R=%d, G=%d, B=%d, Y=%d\n", feature.red_pixels, feature.green_pixels, feature.blue_pixels, feature.yellow_pixels); */

	marker_flags_t = epuck_image_RecognizeTexture(&(feature.features));
	if(marker_flags_t == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	marker_flags_c = epuck_image_RecognizeColor3(&feature);
	if(marker_flags_c == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	return marker_flags_t | marker_flags_c;
}

marker_value epuck_image_RecognizeMarker2(void)
{
	BYTE buf_raw[IMG_W * IMG_H * 2 + 4];
	BYTE buf_rgb[IMG_W * IMG_H * 3];
	epuck_image_feature_2 feature;
	marker_value marker_flags_t, marker_flags_c;

	epuck_getImage(buf_raw);
	epuck_image_RawImageToRGBImage(buf_raw, buf_rgb);
	epuck_image_ContrastStretchForEachChannel(buf_rgb);
	epuck_image_GetFeature2(buf_rgb, &feature);
	/*
	printf("R=%d, G=%d, B=%d, Bk=%d\n", feature.red_pixels, feature.green_pixels, feature.blue_pixels, feature.black_pixels);
	epuck_image_SaveAsRGBBMP("C:\\tmp\\out.bmp", buf_rgb);
	 */

	marker_flags_t = epuck_image_RecognizeTexture(&(feature.features));
	/* printf(", Tx=%d\n", marker_flags_t); */
	if(marker_flags_t == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	marker_flags_c = epuck_image_RecognizeColor2(&feature);
	if(marker_flags_c == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	return marker_flags_t | marker_flags_c;
}

marker_value epuck_image_RecognizeMarker(void)
{
	BYTE buf_raw[IMG_W * IMG_H * 2 + 4];
	BYTE buf_rgb[IMG_W * IMG_H * 3];
	epuck_image_feature feature;
	marker_value marker_flags;

	epuck_getImage(buf_raw);
	epuck_image_RawImageToRGBImage(buf_raw, buf_rgb);
	epuck_image_ContrastStretchForEachChannel(buf_rgb);
	epuck_image_GetFeature(buf_rgb, &feature);

	marker_flags = epuck_image_RecognizeTexture(&feature);
	if(marker_flags == MARKER_UNKNOWN)
		return MARKER_UNKNOWN;

	marker_flags |= epuck_image_RecognizeColor(&feature);

	return marker_flags;
}

#define VARIANCE_THRESHOLD ((feature_value)64)
marker_value epuck_image_RecognizeTexture(const epuck_image_feature *feature)
{
	feature_value var_h, var_v;

	var_h = feature->var_horizontal_blue + feature->var_horizontal_green + feature->var_horizontal_red;
	var_v = feature->var_vertical_blue + feature->var_vertical_green + feature->var_vertical_red;

	if(var_h >= VARIANCE_THRESHOLD)
	{
		if(var_v >= VARIANCE_THRESHOLD)
			return MARKER_CHECKER;
		else
			return MARKER_HORIZONTAL;
	}
	return var_v >= VARIANCE_THRESHOLD ? MARKER_VERTICAL : MARKER_UNKNOWN;
}
#undef VARIANCE_THRESHOLD

#define VARIANCE_THRESHOLD ((feature_value)64)
#define VARIANCE_THRESHOLD_YELLOW ((feature_value)48)
marker_value epuck_image_RecognizeTexture2(const epuck_image_feature *feature, marker_value color)
{
	feature_value var_h, var_v;
	const feature_value threshold = color == MARKER_YELLOW ? VARIANCE_THRESHOLD_YELLOW : VARIANCE_THRESHOLD;

	var_h = feature->var_horizontal_blue + feature->var_horizontal_green + feature->var_horizontal_red;
	var_v = feature->var_vertical_blue + feature->var_vertical_green + feature->var_vertical_red;

	if(var_h >= threshold)
	{
		if(var_v >= threshold)
			return MARKER_CHECKER;
		else
			return MARKER_HORIZONTAL;
	}
	return var_v >= VARIANCE_THRESHOLD ? MARKER_VERTICAL : MARKER_UNKNOWN;
}
#undef VARIANCE_THRESHOLD_YELLOW
#undef VARIANCE_THRESHOLD


#define COLOR_THRESHOLD_WHITE_BLACK ((feature_value)420)
#define COLOR_THRESHOLD_RED ((feature_value)40)
marker_value epuck_image_RecognizeColor(const epuck_image_feature *feature)
{
	feature_value intensity;

	intensity = feature->avg_blue + feature->avg_green + feature->avg_red;
	if(intensity < COLOR_THRESHOLD_WHITE_BLACK)
		return MARKER_WHITE_BLACK;

	intensity -= feature->avg_red;
	if(feature->avg_red - intensity >= COLOR_THRESHOLD_RED)
		return MARKER_WHITE_RED;

	return MARKER_BLACK_BLUE;
}
#undef COLOR_THRESHOLD_RED
#undef COLOR_THRESHOLD_WHITE_BLACK

#define THRESHOLD_COUNT_R 64
#define THRESHOLD_COUNT_G 64
#define THRESHOLD_COUNT_B 64
#define THRESHOLD_COUNT_Y 64
#define THRESHOLD_COEF_R 2
#define THRESHOLD_COEF_G 2
#define THRESHOLD_COEF_B 2
#define THRESHOLD_COEF_Y 2
marker_value epuck_image_RecognizeColor3(const epuck_image_feature_3 *feature)
{
	const feature_count r = feature->red_pixels;
	const feature_count g = feature->green_pixels;
	const feature_count b = feature->blue_pixels;
	const feature_count y = feature->yellow_pixels;
	if(r >= THRESHOLD_COUNT_R && r >= g * THRESHOLD_COEF_R && r >= b * THRESHOLD_COEF_R && r >= y * THRESHOLD_COEF_R)
		return MARKER_RED;
	if(g >= THRESHOLD_COUNT_G && g >= r * THRESHOLD_COEF_G && g >= b * THRESHOLD_COEF_G && g >= y * THRESHOLD_COEF_G)
		return MARKER_GREEN;
	if(b >= THRESHOLD_COUNT_B && b >= r * THRESHOLD_COEF_B && b >= g * THRESHOLD_COEF_B && b >= y * THRESHOLD_COEF_B)
		return MARKER_BLUE;
	if(y >= THRESHOLD_COUNT_Y && y >= r * THRESHOLD_COEF_Y && y >= g * THRESHOLD_COEF_Y && y >= b * THRESHOLD_COEF_Y)
		return MARKER_YELLOW;
	return MARKER_UNKNOWN;
}
#undef THRESHOLD_COEF_Y
#undef THRESHOLD_COEF_B
#undef THRESHOLD_COEF_G
#undef THRESHOLD_COEF_R
#undef THRESHOLD_COUNT_Y
#undef THRESHOLD_COUNT_B
#undef THRESHOLD_COUNT_G
#undef THRESHOLD_COUNT_R

#define THRESHOLD_COUNT_R  64
#define THRESHOLD_COUNT_G  64
#define THRESHOLD_COUNT_B  64
#define THRESHOLD_COUNT_Bk_Bk 32
#define THRESHOLD_COUNT_Bk_R 64
#define THRESHOLD_COUNT_Bk_G 64
#define THRESHOLD_COUNT_Bk_B 64
#define THRESHOLD_COUNT_Bk 128
#define THRESHOLD_COEF_R  4
#define THRESHOLD_COEF_G  4
#define THRESHOLD_COEF_B  4
marker_value epuck_image_RecognizeColor2(const epuck_image_feature_2 *feature)
{
	const feature_count r = feature->red_pixels;
	const feature_count g = feature->green_pixels;
	const feature_count b = feature->blue_pixels;
	const feature_count bk = feature->black_pixels;
	if(r >= THRESHOLD_COUNT_R && r >= g * THRESHOLD_COEF_R && r >= b * THRESHOLD_COEF_R && r >= bk * THRESHOLD_COEF_R)
		return MARKER_RED;
	if(g >= THRESHOLD_COUNT_G && g >= r * THRESHOLD_COEF_G && g >= b * THRESHOLD_COEF_G && g >= bk * THRESHOLD_COEF_G)
		return MARKER_GREEN;
	if(b >= THRESHOLD_COUNT_B && b >= r * THRESHOLD_COEF_B && b >= g * THRESHOLD_COEF_B && b >= bk * THRESHOLD_COEF_B)
		return MARKER_BLUE;
	if(bk >= THRESHOLD_COUNT_Bk || (bk >= THRESHOLD_COUNT_Bk_Bk && r < THRESHOLD_COUNT_Bk_R && g < THRESHOLD_COUNT_Bk_G && b < THRESHOLD_COUNT_Bk_B))
		return MARKER_BLACK;
	return MARKER_UNKNOWN;
}
#undef THRESHOLD_COEF_B
#undef THRESHOLD_COEF_G
#undef THRESHOLD_COEF_R
#undef THRESHOLD_COUNT_Bk
#undef THRESHOLD_COUNT_Bk_B
#undef THRESHOLD_COUNT_Bk_G
#undef THRESHOLD_COUNT_Bk_R
#undef THRESHOLD_COUNT_Bk_Bk
#undef THRESHOLD_COUNT_B
#undef THRESHOLD_COUNT_G
#undef THRESHOLD_COUNT_R


#define _SAT_TH_ 30
#define _VAL_TH_ 50

marker_value epuck_image_RecognizeColorAndTexture(const BYTE *raw_image)
{
	int width, height;
	char *p;
	IplImage *src_img = 0, *hsv_img;
	IplImage *h_img, *v_img; //  *s_img;
	int i, j, k, cnt = 0;
	unsigned char val;
	long int sum = 0;
	int diff_y, diff_b, diff_p;
	int v_hrz[40], v_vrt[40];
	int v_hrz_var, v_vrt_var;
	int hue, tmp;
	const BYTE *q;
	marker_value marker = 0;

	/* OpenCVのデータ構造にコピー */
	width = (int)raw_image[1];
	height = (int)raw_image[2];
	src_img = cvCreateImage(cvSize(width, height), IPL_DEPTH_8U, 3);
	cvSetZero(src_img);
	raw_image += 3;
	for (i = 0; i < height; i++) {
		for (j = 0; j < width; j++) {
			p = src_img->imageData + i * src_img->widthStep + j * src_img->nChannels;
			q = (raw_image + (j * width + i) * 2);
			p[2] = (char)(q[0] & 0xF8);
			p[1] = (char)((q[0] & 0x07) << 5 | (q[1] & 0xE0) >> 3);
			p[0] = (char)((q[1] & 0x1F) << 3);
		}
	}

	/* 色相・彩度・明度の抽出 */
	hsv_img = cvCreateImage(cvGetSize(src_img), IPL_DEPTH_8U, 3);
	cvCvtColor(src_img, hsv_img, CV_BGR2HSV);
	h_img = cvCreateImage(cvGetSize(src_img), IPL_DEPTH_8U, 1);
	//	s_img = cvCreateImage(cvGetSize(src_img), IPL_DEPTH_8U, 1);
	v_img = cvCreateImage(cvGetSize(src_img), IPL_DEPTH_8U, 1);
	//	cvSplit(hsv_img, h_img, s_img, v_img, NULL);
	cvSplit(hsv_img, h_img, NULL, v_img, NULL);


	/* 分散の算出 */
	memset(v_vrt, 0, sizeof(v_vrt));
	q = (BYTE *)v_img->imageData;
	for (i = 0; i < v_img->height ; i++) {
		for (j = 0; j < v_img->width ; j++)
			v_vrt[j] += q[j];
		q += v_img->widthStep;
	}
	memset(v_hrz, 0, sizeof(v_hrz));
	q = (BYTE *)v_img->imageData;
	for (i = 0; i < v_img->width ; i++) {
		for (j = 0; j < v_img->height ; j++)
			v_hrz[j] += q[j * v_img->widthStep];
		++q;
	}
	for(i = 0; i < v_img->width ; i++)
		v_vrt[i] /= v_img->height;
	for(i = 0; i < v_img->height ; i++)
		v_hrz[i] /= v_img->width;
	v_vrt_var = 0;
	for (i = 0; i < v_img->width ; i++) {
		tmp = 0;
		q = (BYTE *)v_img->imageData + i;
		for (j = 0; j < v_img->height ; j++) {
			tmp += (*q - v_vrt[i]) * (*q - v_vrt[i]);
			q += v_img->widthStep;
		}
		v_vrt_var += tmp / v_img->height;
	}
	v_vrt_var /= v_img->width;

	v_hrz_var = 0;
	for (i = 0; i < v_img->height ; i++) {
		tmp = 0;
		q = (BYTE *)v_img->imageData + i * v_img->widthStep;
		for (j = 0; j < v_img->width ; j++) {
			tmp += (*q - v_hrz[i]) * (*q - v_hrz[i]);
			++q;
		}
		v_hrz_var += tmp / v_img->width;
	}
	v_hrz_var /= v_img->height;

	ai_printf("hrz_var:%d, vrt_var:%d\n", v_hrz_var, v_vrt_var);

	/* 分散の大きさによって縞模様を判別 */
	if (v_hrz_var >= _VARIANCE_TH_) {
		if (v_vrt_var >= _VARIANCE_TH_)
			//ai_printf("Checker\n");
			marker = MARKER_CHECKER;
		else {
			//ai_printf("Vertical Line\n");
			marker = MARKER_VERTICAL;
		}
	}
	else {
		if (v_vrt_var >= _VARIANCE_TH_) {
			//ai_printf("Horizontal Line\n");
			marker = MARKER_HORIZONTAL;
		}
		else {
			//ai_printf("Wall\n");
			marker = MARKER_UNKNOWN;
			return marker;
		}
	}

	/* 色の判別 */
	cvThreshold(v_img, v_img, 0, 255, CV_THRESH_TOZERO_INV|CV_THRESH_OTSU);
	for (i = 0; i < v_img->height ; i++) {
		for (j = 0; j < v_img->width ; j++) {
			k = i * v_img->widthStep + j;
			val = (unsigned char)v_img->imageData[k];
			if (val > 0) {
				sum += (unsigned char)h_img->imageData[k];
				cnt++;
			}
		}
	}

	if (cnt > _N_COLOR_PIXELS_) {
		hue = sum/cnt;
		ai_printf("Hue:%d (%d pixels)\n", hue, cnt);
	}
	else {
		ai_printf("Too few color pixels. (%d)\n", cnt);
		marker = MARKER_UNKNOWN;
	}

	/* 各代表値との距離を計算 */
	if (hue > _YV_)
		diff_y = (hue-_YV_ < 180-hue+_YV_) ? hue-_YV_ : 180-hue+_YV_;
	else
		diff_y = (_YV_-hue < 180-_YV_+hue) ? _YV_-hue : 180-_YV_+hue;
	if (hue > _BV_)
		diff_b = (hue-_BV_ < 180-hue+_BV_) ? hue-_BV_ : 180-hue+_BV_;
	else
		diff_b = (_BV_-hue < 180-_BV_+hue) ? _BV_-hue : 180-_BV_+hue;
	if (hue > _PV_)
		diff_p = (hue-_PV_ < 180-hue+_PV_) ? hue-_PV_ : 180-hue+_PV_;
	else
		diff_p = (_PV_-hue < 180-_PV_+hue) ? _PV_-hue : 180-_PV_+hue;

	/* 色の識別 */
	if (diff_y < diff_b && diff_y < diff_p) {
//		ai_printf("Yellow maker (Diff:%d)\n", diff_y);
		marker |= MARKER_YELLOW;
	}
	else if (diff_b < diff_y && diff_b < diff_p) {
//		ai_printf("Blue maker (Diff:%d)\n", diff_b);
		marker |= MARKER_BLUE;
	}
	else if (diff_p < diff_y && diff_p < diff_b) {
//		ai_printf("Purple maker (Diff:%d)\n", diff_p);
		marker |= MARKER_GREEN;
	}
	else {
//		ai_printf("Wall");
		marker = MARKER_UNKNOWN;
	}

	cvReleaseImage(&src_img);
	cvReleaseImage(&hsv_img);
	cvReleaseImage(&h_img);
	//	cvReleaseImage(&s_img);
	cvReleaseImage(&v_img);

	return marker;
}

const char *epuck_image_GetMarkerDesc(marker_value marker_flags)
{
	static char buf[64];
	if(marker_flags == MARKER_UNKNOWN)
		strcpy(buf, "unknown");
	else
	{
		if(marker_flags & MARKER_HORIZONTAL)
			strcpy(buf, "horizontal");
		else if(marker_flags & MARKER_VERTICAL)
			strcpy(buf, "vertical");
		else if(marker_flags & MARKER_CHECKER)
			strcpy(buf, "checker");
		else if(marker_flags & MARKER_SOLID)
			strcpy(buf, "solid");
		else
			strcpy(buf, "???");

		if(marker_flags & MARKER_YELLOW)
			strcat(buf, " red");
		else if(marker_flags & MARKER_BLUE)
			strcat(buf, " blue");
		else if(marker_flags & MARKER_GREEN)
			strcat(buf, " purple");
		else
			strcat(buf, " ???");
	}
	return buf;
}
