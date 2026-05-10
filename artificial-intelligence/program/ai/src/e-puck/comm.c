/*
 *   comm.c - シリアル通信関係 for 人工知能実験
 */

#define _CRT_SECURE_NO_DEPRECATE

#include "comm.h"
#include "../etc/output.h"

// Static変数
static HANDLE comm_;
static int opened_ = 0;

/* ポートをオープンしてe-puckと接続 */
int
comm_openPort(const char *port)
{
    DCB dcb;
    COMMTIMEOUTS timeOuts;
    char portname[64];

    if (opened_) {
	fprintf(stderr, "[comm_openPort] the port is already opened.\n");
	return 1;
    }

    // ポート設定
    sprintf(portname, "\\\\.\\COM%s", port);
    comm_ = CreateFile(portname, GENERIC_READ | GENERIC_WRITE, 0, NULL,
		       OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (comm_ == INVALID_HANDLE_VALUE) {
	/* fprintf(stderr, "[comm_openPort] open failed. (port: %s)\n", portname); */
	fprintf(stderr, "[comm_openPort] open failed. (port: %s)\n", port);
	fflush(stderr);
	return 0;
    }
    fprintf(stderr, "[comm_openPort] The port [ %s ] has sucessfully opened.\n",
	    portname);
    fflush(stderr);

    // DCB を設定
    if (!GetCommState(comm_, &dcb)) {
        CloseHandle(comm_);
	fprintf(stderr, "[comm_openPort] getting DCB properties failed.\n");
	fflush(stderr);
	return 0;
    }
    dcb.BaudRate = 115200;
    dcb.ByteSize = 8;
    dcb.Parity   = NOPARITY;
    dcb.StopBits = ONESTOPBIT;
    dcb.fRtsControl = RTS_CONTROL_DISABLE;
    dcb.fDtrControl = DTR_CONTROL_DISABLE;
    dcb.fBinary = 1;
    dcb.fParity = NOPARITY;
    dcb.fAbortOnError = 0;
    if (!SetCommState(comm_, &dcb)) {
        CloseHandle(comm_);
	fprintf(stderr, "[comm_openPort] setting DCB properties failed.\n");
	fflush(stderr);
	return 0;
    }

    // 転送サイズの設定
    if (!SetupComm(comm_, 1024*32, 1024*9)) {
        CloseHandle(comm_);
	fprintf(stderr, "[comm_openPort] setting I/O size failed.\n");
	fflush(stderr);
	return 0;
    }

    // タイムアウトの設定
    timeOuts.ReadIntervalTimeout         =  15;
    timeOuts.ReadTotalTimeoutMultiplier  =   1;
    timeOuts.ReadTotalTimeoutConstant    = 250;
    timeOuts.WriteTotalTimeoutMultiplier =   1;
    timeOuts.WriteTotalTimeoutConstant   = 250;
    if (!SetCommTimeouts(comm_, &timeOuts)) {
	CloseHandle(comm_);
	fprintf(stderr, "[comm_openPort] setting timeout failed.\n");
	fflush(stderr);
	return 0;
    }

    // スタートの合図
    comm_sendCommand("\r");
    _sleep_(50);
    PurgeComm(comm_, PURGE_RXCLEAR);

    opened_ = 1;
    return 1;
}


/* ポートをクローズ */
void
comm_closePort(void)
{
    if (opened_)  CloseHandle(comm_);
    opened_ = 0;
}


/* ASCIIモードでepuckにコマンドを送信する */
int
comm_sendCommand(const char *cmd)
{
    DWORD dummy;

    if (cmd == NULL) {
	fprintf(stderr, "[comm_sendCommand] wrong argument.\n");
	return 0;
    }

    comm_exitBinaryMode();  // バイナリモード終了

    _sleep_(TXRX_INTERVAL);
    if (!WriteFile(comm_, cmd, strlen(cmd), &dummy, NULL)) {
	fprintf(stderr, "[comm_sendCommand] cannot write message.\n");
	return 0;
    }

    FlushFileBuffers(comm_);

    return 1;
}


/* バイナリモードでepuckにコマンドを送信する */
int
comm_sendCommandBuffer(const unsigned char *buf, const unsigned int buf_size)
{
    DWORD dummy;

    if (!opened_)  return 0;

    if (buf == NULL || buf_size == 0) {
	fprintf(stderr, "[comm_sendCommandBuffer] wrong argument.\n");
	return 0;
    }

    _sleep_(TXRX_INTERVAL);
    if (!WriteFile(comm_, buf, buf_size, &dummy, NULL)) {
	fprintf(stderr, "[comm_sendCommandBuffer] cannot write buffer.\n");
	comm_closePort();
	return 0;
    }

    FlushFileBuffers(comm_);

    return 1;
}


/* ASCIIモードでepuckからデータを受信する */
int
comm_receiveData(char *data, const unsigned int data_len)
{
    unsigned int i = 0;
    char c;
    DWORD n_read = 0;

    if (!opened_)  return 0;

    if ((data_len == 0) || (data == NULL)) {
	fprintf(stderr, "[comm_receiveData] wrong argument.\n");
	return 0;
    }

    while (1) {
	_sleep_(TXRX_INTERVAL);
	if (!ReadFile(comm_, &c, 1, &n_read, NULL)) {
	    fprintf(stderr, "[comm_receiveData] cannnot read message.\n");
	    comm_closePort();
	    return 0;
	}
	data[i++] = c;
	if (i > data_len) {
	    fprintf(stderr, "[comm_receiveData] buffer overflow.\n");
	    comm_closePort();
	    return 0;
	}
	if (c == '\n' || c == '\r') break;
    }
    data[i] = '\0';

    PurgeComm(comm_, PURGE_RXCLEAR);

    return i;
}


/* バイナリモードでepuckからデータを受信する */
int
comm_receiveDataBuffer(unsigned char *buf, unsigned int buf_size)
{
    unsigned int trial = 0;
    DWORD n_read = 0;

    if (!opened_)  return 0;

    if (buf == NULL || buf_size == 0) {
	fprintf(stderr, "[comm_receiveDataBuffer] wrong argument.\n");
	return 0;
    }

    while (1) {
        buf_size -= n_read;
	buf += n_read;
	_sleep_(TXRX_INTERVAL);
	if (!ReadFile(comm_, buf, buf_size, &n_read, NULL)) {
	    fprintf(stderr, "[comm_receiveDataBuffer] cannnot read buffer.\n");
	    comm_closePort();
	    return 0;
	}
	if (++trial > 100) {
	    fprintf(stderr, "[comm_receiveDataBuffer] time out.");
	    fprintf(stderr, "(%d bytes are remained.)\n", buf_size);
	    comm_closePort();
	    return 0;
	}
	if (n_read >= buf_size) break;
    }

    return 1;
}


/* バイナリモードでepuckからデータを受信する（1byteずつ読込） */
int
comm_receiveDataBufferSlowly(unsigned char *buf, const unsigned int buf_size)
{
    unsigned int n_read_sum = 0;
    DWORD n_read = 0;

    if (!opened_)  return 0;

    if (buf == NULL || buf_size == 0) {
	fprintf(stderr, "[comm_receiveDataBufferSlowly] wrong argument.\n");
	return 0;
    }

    while (1) {
	_sleep_(TXRX_INTERVAL);
	if (!ReadFile(comm_, buf, 1, &n_read, NULL)) {
	    fprintf(stderr, "[comm_receiveDataBufferSlowly] cannnot read buffer.\n");
	    comm_closePort();
	    return 0;
	}
	buf += n_read;
	n_read_sum += n_read;
	if (n_read_sum >= buf_size) break;
    }

    return 1;
}


/* BTcomのバイナリモードから抜け出す */
void
comm_exitBinaryMode(void)
{
    unsigned char cmd[1];

    cmd[0] = 0;
    comm_sendCommandBuffer(cmd, 1);
}


/* 不要なデータを破棄する */
void
comm_purge(void) {  PurgeComm(comm_, PURGE_RXCLEAR);  }


/* バッファに残っているデータを掃き出す */
void
comm_flush(void) {  FlushFileBuffers(comm_);  }
