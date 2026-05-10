/*
 *   control.c - epuck制御関係 for 人工知能実験
 */

#define _CRT_SECURE_NO_DEPRECATE

#include "control.h"
#include "../etc/output.h"

// Static変数
static char txBuf_[16];
static BYTE rxBuf_[64];

// ローカル関数
int setMotorSpeed(int, int);
int getMotorSpeed(int *, int *);
int getMotorStep(int *, int *);
void resetMotorStep(void);


/** 移動・回転 **/

/* 前進／後進／停止（正／負／ゼロ） */
int
epuck_move(const int speed)
{
    if (!setMotorSpeed(speed, speed))  return 0;

    return 1;
}

/* 特定のステップだけ前進／後進（正／負） */
int
epuck_moveNsteps(const int speed, const int n_step)
{
    int n_stepped = 0;

    if (!speed)  return 0;
    if (!epuck_move(speed))  return 0;

    resetMotorStep();
    while (1) {
	if (!getMotorStep(&n_stepped, NULL))  {
	    epuck_move(0);
	    return 0;
	}
	if (abs(n_stepped) >= abs(n_step)) break;
    }
    epuck_move(0);

    return 1;
}

/* 前方センサの和が特定の値になるまで前進／後進（正／負） */
int
epuck_moveUntil(const int speed, const int sensor_val)
{
    int sensor[8];
    int f_sensors;

    if (!speed)  return 0;

    if (!epuck_getProxSensor(sensor))  return 0;
    f_sensors = sensor[7] + sensor[0];
    if ((speed > 0 && f_sensors >= sensor_val) ||
	(speed < 0 && f_sensors <= sensor_val))  return 1;

    if (!epuck_move(speed))  return 0;

    while (1) {
	if (!epuck_getProxSensor(sensor))  {
	    epuck_move(0);
	    return 0;
	}
	f_sensors = sensor[7] + sensor[0];
	if ((speed > 0 && f_sensors >= sensor_val) ||
	    (speed < 0 && f_sensors <= sensor_val))  break;
    }
    epuck_move(0);

    return 1;
}


/* 停止して，左／右に回転（正／負） */
int
epuck_turn(const int speed)
{
    if (!speed)  return 0;
    if (!setMotorSpeed(-speed, speed))  return 0;

    return 1;
}

/* 停止して，特定のステップ数だけ回転 */
int
epuck_turnNsteps(const int speed, const int n_step)
{
    int n_stepped = 0;

    if (!epuck_turn(speed))  return 0;

    resetMotorStep();
    while (abs(n_stepped) < abs(n_step)) {
	if (!getMotorStep(&n_stepped, NULL)) {
	    epuck_move(0);
	    return 0;
	}
    }
    epuck_move(0);

    return 1;
}

/* 停止して，特定の角度だけ回転（角度はおおよその値） */
int
epuck_turnNdegrees(const int speed, const int n_degree)
{
    if (!epuck_turnNsteps(speed, (int)(n_degree * _STEPS_PER_DEGREE_)))  return 0;

    return 1;
}

/* 停止して，障害物に対して正面を向く（速度の符号は無効） */
int
epuck_faceFront(int speed)
{
    int remaining_time = TIME_LIMIT;
    int sensor[8];

    if (!epuck_getProxSensor(sensor))  return 0;
    if (sensor[0] > sensor[7])  speed = abs(speed) * -1;

    if (!epuck_turn(speed))  return 0;

    resetMotorStep();
    while (remaining_time--) {
	if (sensor[0] == 0)  continue;
	if (fabs((double)sensor[7]/sensor[0] - 1.0) < 0.3)  break;
	if (!epuck_getProxSensor(sensor)) {
	    remaining_time = 0;
	    break;
	}
    }
    epuck_move(0);

    if (remaining_time)  return 1;
    else  {
	fprintf(stderr, "epuck_faceFront: time out.\n");
	return 0;
    }
}

/* 停止して，障害物に対して真横を向く（左／右：正／負） */
int
epuck_turnSideways(const int speed)
{
    int remaining_time = TIME_LIMIT;
    int sensor[8], p_sensor;
    int SN =  (speed > 0) ? 2 : 5;  // 回転方向によって調べるセンサが異なる
    int n_times = 0;

    if (!epuck_getProxSensor(sensor))  return 0;
    p_sensor = sensor[SN];
    if (!epuck_turn(speed))  return 0;

    while (remaining_time--) {
	if (!epuck_getProxSensor(sensor)) {
	    remaining_time = 0;
	    break;
	}

	/* 1発判定 */
	// if (sensor[SN] > WALL_TH && sensor[SN] < p_sensor)  break;
	/* 2連続で直前のセンサ値を越えた時に真横を向いたと判定 */
	if (sensor[SN] > WALL_TH && sensor[SN] < p_sensor)  n_times++;
	else n_times = 0;
	if (n_times >= 2)  break;

	p_sensor = sensor[SN];
    };
    epuck_move(0);

    if (remaining_time)  return 1;
    else  {
	fprintf(stderr, "epuck_turnSideways: time out.\n");
	return 0;
    }
}

/* 移動しながら左／右に旋回（正／負，相対速度で旋回度合を指定） */
int
epuck_curve(const int adj_speed)
{
    int l_speed, r_speed;

    if (!getMotorSpeed(&l_speed, &r_speed))  return 0;
    if (!setMotorSpeed(l_speed - adj_speed, r_speed + adj_speed))  return 0;

    return 1;
}



/** LED **/

/* 指定したLEDを設定する */
void
epuck_LED(const int led_num, const int opt)
{
    sprintf(txBuf_, "L,%1d,%1d\r", led_num, opt);
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[epuck_LED] sending command failed.\n");
    }
    if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	fprintf(stderr, "[epuck_LED] receiving data failed.\n");
    }
}

/* 本体内部のLEDを設定する */
void
epuck_bodyLED(const int opt)
{
    sprintf(txBuf_, "B,%d\r", opt);
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[epuck_bodyLED] sending command failed.\n");
    }
    if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	fprintf(stderr, "[epuck_bodyLED] reading data failed.\n");
    }
}

/* 前方LEDを設定する */
void
epuck_frontLED(const int opt)
{
    sprintf(txBuf_, "F,%1d\r", opt);
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[epuck_frontLED] sending command failed.\n");
    }
    if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	fprintf(stderr, "[epuck_frontLED] receiving data failed.\n");
    }
}


/** その他のデータ **/

/* epuckをリセットする */
void
epuck_reset(void)
{
    int dummy[8];

    sprintf(txBuf_, "R\r");
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[epuck_reset] sending command failed.\n");
    }
    if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	fprintf(stderr, "[epuck_reset] receiving data failed.\n");
    }
    epuck_getProxSensor(dummy);
    // なぜかリセット後の初回だけ近接センサの値がおかしい
}


/* カメラのデータを取得する */
int
epuck_getImage(BYTE *buf)
{
    if (buf == NULL) {
	fprintf(stderr, "[epuck_getImage] wrong argument.\n");
	return 0;
    }

    comm_purge();
    txBuf_[0] = 'I';
    txBuf_[0] = -txBuf_[0];
    txBuf_[1] = 0;

    if (!comm_sendCommandBuffer((BYTE *)txBuf_, 2)) {
	fprintf(stderr, "[epuck_getImage] sending command failed.\n");
	return 0;
    }
    _sleep_(50);
    if (!comm_receiveDataBuffer(buf, 3)) {
	fprintf(stderr, "[epuck_getImage] receiving options failed.\n");
	return 0;
    }
    if (!comm_receiveDataBuffer(buf+3, IMG_BYTES)) {
	fprintf(stderr, "[epuck_getImage] receiving data failed.\n");
	return 0;
    }

    return 1;
}


/* 近接センサのデータを取得する */
int
epuck_getProxSensor(int *data)
{
    if (data == NULL) {
	fprintf(stderr, "[epuck_getProxSensor] wrong argument.\n");
	return 0;
    }

    while (1) {
	sprintf(txBuf_, "N\r");
	if (!comm_sendCommand(txBuf_)) {
	    fprintf(stderr, "[epuck_getProxSensor] sending command failed.\n");
	    return 0;
	}
	if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	    fprintf(stderr, "[epuck_getProxSensor] receiving data failed.\n");
	    return 0;
	}
	if (sscanf((char *)rxBuf_, "n,%d,%d,%d,%d,%d,%d,%d,%d",
		   &data[0], &data[1], &data[2], &data[3],
		   &data[4], &data[5], &data[6], &data[7]) > 0)  break;
    }

    return 1;
}


/* 近接センサのデータを取得する（N回計測した平均を返す） */
int
epuck_getProxSensorAve(int *data, int n_times)
{
    int i, n = n_times;
    int sensor[8];

    if (data == NULL) {
	fprintf(stderr, "[epuck_getProxSensorAve] wrong argument.\n");
	return 0;
    }

    for (i = 0; i < 8; i++)  data[i] = 0;
    while (n--) {

	sprintf(txBuf_, "N\r");
	if (!comm_sendCommand(txBuf_)) {
	    fprintf(stderr, "[epuck_getProxSensorAve] sending command failed.\n");
	    return 0;
	}
	if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	    fprintf(stderr, "[epuck_getProxSensorAve] receiving data failed.\n");
	    return 0;
	}
	if (sscanf((char *)rxBuf_, "n,%d,%d,%d,%d,%d,%d,%d,%d",
		   &sensor[0], &sensor[1], &sensor[2], &sensor[3],
		   &sensor[4], &sensor[5], &sensor[6], &sensor[7]) == 0) {
	    n++;
	    continue;
	}
	for (i = 0; i < 8; i++) {
	    data[i] += (int)((double)sensor[i]/n_times + 0.5);
	}
    }

    return 1;
}

/* 速度を取得する */
int
epuck_getSpeed(int *l_speed, int *r_speed)
{
    if (!getMotorSpeed(l_speed, r_speed))  return 0;

    return 1;
}



/*** Private ***/

/* モータ速度を設定する */
int
setMotorSpeed(int l_speed, int r_speed)
{
    sprintf(txBuf_, "D,%d,%d\r", l_speed, r_speed);
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[setMotorSpeed] sending command failed.\n");
	return 0;
    }
    if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	fprintf(stderr, "[setMotorSpeed] receiving data failed.\n");
	return 0;
    }

    return 1;
}

/* モータ速度を取得する */
int
getMotorSpeed(int *l_speed, int *r_speed)
{
    sprintf(txBuf_, "E\r");
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[getMotorSpeed] sending command failed.\n");
	return 0;
    }
    while (1) {
	if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	    fprintf(stderr, "[getMotorSpeed] receiving data failed.\n");
	    return 0;
	}
	if (sscanf((char *)rxBuf_, "e,%d,%d", l_speed, r_speed) > 0)  break;
    }

    return 1;
}

/* 車輪のステップ数を取得する */
// 計測前にリセットするのを忘れずに
int
getMotorStep(int *l_step, int *r_step)
{
    sprintf(txBuf_, "Q\r");
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[getMotorStep] sending command failed.\n");
	return 0;
    }
    while (1) {
	if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	    fprintf(stderr, "[getMotorStep] receiving data failed.\n");
	    return 0;
	}
	if (sscanf((char *)rxBuf_, "q,%d", l_step) > 0) {
		if (r_step != NULL)  sscanf((char *)rxBuf_, "%d", r_step);
	    break;
	}
    }

    return 1;
}


/* 車輪のステップ数をリセットする */
void
resetMotorStep(void)
{
    sprintf(txBuf_, "P,0,0\r");
    if (!comm_sendCommand(txBuf_)) {
	fprintf(stderr, "[resetMotorStep] sending command failed.\n");
    }
    if (!comm_receiveData((char *)rxBuf_, sizeof(rxBuf_))) {
	fprintf(stderr, "[resetMotorStep] receiving command failed.\n");
    }
}
