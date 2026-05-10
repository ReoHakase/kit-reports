/*
 *   comm.h - epuck制御関係 for 人工知能実験
 */

#include <windows.h>
#include <stdio.h>
#include "../etc/sleep.h"

#ifndef COMM_H_INCLUDED
#define COMM_H_INCLUDED

#define TXRX_INTERVAL  10  // コマンド送信とデータ受信のインターバル（ミリ秒）

// 画像用の型定義
//typedef unsigned char BYTE;

// epuckのポートをオープン
int comm_openPort(const char *port);

// epuckのポートをクローズ
void comm_closePort(void);

// ASCIIモードでepuckへコマンドを送信する
int comm_sendCommand(const char *cmd);

// バイナリモードでepuckへコマンドを送信する
int comm_sendCommandBuffer(const BYTE *buf, const unsigned int buf_size);

// ASCIIモードでepuckからデータを受信する
int comm_receiveData(char *data, const unsigned int data_len);

// バイナリモードでepuckからデータを受信する
int comm_receiveDataBuffer(BYTE *buf, unsigned int buf_size);

// バイナリモードでepuckからデータを受信する（1byteずつ）
int comm_receiveDataBufferSlowly(BYTE *buf, const unsigned int buf_size);

// BTcomのバイナリモードから抜け出す
void comm_exitBinaryMode(void);

// 不要なデータを破棄する
void comm_purge(void);

// バッファに残っているデータを掃き出す
void comm_flush(void);

#endif
