/*
 *   e-puck動作確認用サンプルプログラム for 人工知能実験
 *
 *   2013-09-05
 */

#include "epuck_sample.h"

/*** メインプログラム ***/
int epuck_sample_main(void)
{
	esstate = ess_initial;
	epuck_sample_update_time();
	return libai_console_initialize(epuck_sample_keydown_callback, ai_lib_get_message, "Press any key to start.\n\n");
}


/* 初期化 */
void epuck_sample_initialize(void)
{
	char port[32];

	if(esstate != ess_initial)
		return;

#ifdef DISP
	img = cvCreateImage(cvSize(IMG_W, IMG_H), IPL_DEPTH_8U, 3);
	cvSetZero(img);
#endif

    /* epuckに接続 */
    sprintf(port, "%d", _COM_PORT_);
    if(!comm_openPort(port))
    {
    	ai_printf("\nPress any key to quit.\n");
    	esstate = ess_error;
    	return;
    }

#ifdef DISP
    cvNamedWindow("Captured Image", CV_WINDOW_AUTOSIZE);
#endif

    /* epuckをリセット */
    epuck_reset();
    _sleep_(100);
	epuck_energyStart();
	_sleep_(100);
    /* コマンド一覧 */
    epuck_sample_show_help();

    esstate = ess_command;
}


/* e-puckにコマンドを送信 */
void epuck_sample_send_command(int key)
{
    int i, energy = 0;
	int data[8];
    BYTE buf[IMG_BYTES+3];

	switch(key)
	{
	case KEYCODE_T:
		epuck_getSpeed(&data[0], &data[1]);
		ai_printf("%d %d\n", data[0], data[1]);
		break;
	case KEYCODE_I:
		epuck_move(300);
		break;
	case KEYCODE_K:
		epuck_move(-300);
		break;
	case KEYCODE_J:
		epuck_turn(300);
		break;
	case KEYCODE_L:
		epuck_turn(-300);
		break;
	case KEYCODE_S:
		epuck_move(0);
		break;
	case KEYCODE_U:
		epuck_turnNdegrees(300, 90);
		break;
	case KEYCODE_O:
		epuck_turnNdegrees(-300, 90);
		break;
	case KEYCODE_A:
		epuck_faceFront(50);
		break;
	case KEYCODE_B:
		epuck_moveUntil(-50, 100);
		break;
	case KEYCODE_D:
		epuck_turnSideways(100);
		break;
	case KEYCODE_F:
		epuck_turnSideways(-100);
		break;
	case KEYCODE_H:
		epuck_curve(50);
		break;
	case KEYCODE_SEMICOLON: /* ; */
		epuck_curve(-50);
		break;
	case KEYCODE_P:
		if(epuck_getProxSensor(data) == -1)  break;
		for(i = 0; i < 8; i++)  ai_printf("%d ", data[i]);
		ai_printf("\n");
		break;
	case KEYCODE_C:
		i = epuck_getImage(buf);
		if(i > 0)
		{
			ai_printf("[main] an image has been captured and saved.\n");
#ifdef DISP
			epuck_sample_convert_image(buf, img);
#endif
		}
		else
			ai_printf("[main] capturing image failed.\n");
		break;
	case KEYCODE_RIGHT_SQUARE_BRACKET: /* ] */
		epuck_energyConsume(1);
		break;
	case KEYCODE_LEFT_SQUARE_BRACKET: /* [ */
		epuck_energySupply(1);
		break;
	case KEYCODE_R:
		epuck_reset();
		break;
/*
	case KEYCODE_E:
		for (i = 0; i < 8; i++)  epuck_LED(i, TOGGLE);
		break;
	case KEYCODE_B:
		epuck_bodyLED(TOGGLE);
		break;
	case KEYCODE_F:
		epuck_frontLED(TOGGLE);
		break;
*/
	case KEYCODE_M:
		ai_printf("recognizing marker ... ");
		ai_printf("%s\n", epuck_image_GetMarkerDesc(epuck_image_RecognizeMarker4()));
		break;
	case KEYCODE_Q:
	/* case KEYCODE_ESCAPE: */
		epuck_move(0);
		for (i = 0; i < 8; i++)  epuck_LED(i, 0);
		esstate = ess_finish;
		break;
	default:
		epuck_sample_show_help();
		break;
	}

	energy = epuck_energyUpdate();
	ai_printf("Energy: %ds\n", energy);
	if(!energy)  esstate = ess_finish;

#ifdef DISP
	cvShowImage("Captured Image", img);
	cvWaitKey(100);
#else
	_sleep_(100);
#endif

	if(esstate == ess_finish)
	{
		/* 後処理 */
		comm_closePort();
#ifdef DISP
		cvDestroyWindow("Captured Image");
		cvReleaseImage(&img);
#endif
		ai_printf("\nPress any key to quit.\n");
	}
}


/* ヘルプ */
void epuck_sample_show_help(void)
{
	ai_printf(
			"\n"
			"- Command -\n"
			"i/k - move forward/backward\n"
			"j/l - turn left/right\n"
			"s   - stop\n"
			"u/o - turn left/right 90 degrees\n"
			"h/; - curve to left/right\n"
			"c   - capture image\n"
			"m   - recognize marker\n"
			"p   - get proxymity sensors\n"
			"a   - face front to the wall\n"
			"b   - keep away from the wall\n"
			"d/f - turn sideways (left/right)\n"
			"[ - energy supply\n"
			"] - energy consume\n"
			"r   - reset epuck\n"
			"q   - quit\n"
			);
}


/* キー操作時の処理 */
void epuck_sample_keydown_callback(int key)
{
	/* 短時間に連続して呼び出される場合があるので、一度キー入力を処理した後は少なくとも0.5秒待つ */
	if(epuck_sample_get_time_elapsed() < .5)
		return;
	epuck_sample_update_time();
	if(esstate == ess_initial)
		epuck_sample_initialize();
	else if(esstate == ess_command)
		epuck_sample_send_command(key);
	else if(esstate == ess_finish)
		libai_console_close();
	else if (esstate == ess_error)
		libai_console_close();
}


/* 経過時間を取得 */
double epuck_sample_get_time_elapsed(void)
{
	return get_time() - es_prev_time;
}


/* 時間を更新 */
void epuck_sample_update_time(void)
{
	es_prev_time = get_time();
}


#ifdef DISP
void epuck_sample_convert_image(BYTE *buf, IplImage *img)
{
	int u, v;
	char *p;
	BYTE *q;

	buf += 3;
	for (v = 0; v < IMG_H; v++) {
	for (u = 0; u < IMG_W; u++) {
		p = img->imageData + v*img->widthStep + u*img->nChannels;
		q = (buf + (u * IMG_W + v) * 2);
		p[2] = (char)(q[0] & 0xF8);
		p[1] = (char)((q[0] & 0x07) << 5 | (q[1] & 0xE0) >> 3);
		p[0] = (char)((q[1] & 0x1F) << 3);
	}
    }

	cvFlip(img, img, 1);
}
#endif
