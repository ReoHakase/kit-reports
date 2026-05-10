#include "epuck.h"
#include "../etc/output.h"

/* 前準備 */
int epuck_prepare(void)
{
    char port[32];
    sprintf(port, "%d", (unsigned int)(_COM_PORT_));
    if (!comm_openPort(port)) {
	fprintf(stderr, "\nPress any key to quit.\n");
	fflush(stderr);
	/* _getch(); */
	return 0;
    }
    epuck_reset();
    _sleep_(200);
	return 1;
}


/* 近接センサの値を得る */
int epuck_get_prox_sensor(Sensor *sensor)
{
	int i;
	int succeeded;

	while (1) {
		if (!epuck_getProxSensor(sensor->ir)) {
			fprintf(stderr, "Error: cannot get proxsensor data.\n");
			fflush(stderr);
			succeeded = 0;
			break;
		}
		for (i = 0; i < 8; i++) {
			if (sensor->ir[i] < 0)  continue;
			if (sensor->ir[i]) {
				sensor->log_ir[i] = log((double)sensor->ir[i]);
			} else {
				sensor->log_ir[i] = 0;
			}
		}
		if(_PRINT_PROX_SENSOR_VALUES_)
		{
			fprintf(stderr, "Sensor: ");
	//			for (i = 0; i < 8; i++)  fprintf(stderr, "%d ", sensor->ir[i]);
			for (i = 0; i < 8; i++)  fprintf(stderr, "%.2f ", sensor->log_ir[i]);
			fprintf(stderr, "\n");
			fflush(stderr);
		}
		succeeded = 1;
		break;
	}

	return succeeded;
}


/* 行動する */
int epuck_act(Actuator *previous, Actuator *current, Sensor *sensor)
{
	int succeeded;

	succeeded = 1;

	switch (current->type) {
	    case ACT_CRUISE:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_CRUISE [%d]\n", current->val);
	    	fflush(stderr);
	    }
		if (!epuck_move(current->val))  succeeded = 0;
		break;
	    case ACT_AVOID:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_AVOID [%d]\n", current->val);
	    	fflush(stderr);
	    }
		if (!epuck_curve(current->val))  succeeded = 0;
		break;
	    case ACT_KEEPDIST:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_KEEPDIST [%d|%d]\n", sensor->ir[FL], sensor->ir[FR]);
	    	fflush(stderr);
	    }
		if (!epuck_moveUntil(current->val, CAP_DIST))  succeeded = 0;
		break;
	    case ACT_FACEFRONT:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_FACEFRONT [%d|%d]\n", sensor->ir[FL], sensor->ir[FR]);
	    	fflush(stderr);
	    }
		if (!epuck_faceFront(current->val))  succeeded = 0;
		break;
	    case ACT_TURN_L:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_TURN_L [%d]\n", current->val);
	    	fflush(stderr);
	    }
		if (!epuck_turnNdegrees(current->val, _TURN_L_DEGREE_))  succeeded = 0;
		break;
	    case ACT_TURN_R:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_TURN_R [%d]\n", current->val);
	    	fflush(stderr);
	    }
		if (!epuck_turnNdegrees(-current->val, _TURN_R_DEGREE_))  succeeded = 0;
		break;
	    case ACT_TURN_B:
	    if(_PRINT_AGENT_ACTIONS_)
	    {
	    	fprintf(stderr, "ACT_TURN_B [%d]\n", current->val);
	    	fflush(stderr);
	    }
		if (!epuck_turnNdegrees(current->val, _TURN_B_DEGREE_))  succeeded = 0;
		break;
		case ACT_STOP:
		if(_PRINT_AGENT_ACTIONS_)
		{
			fprintf(stderr, "ACT_STOP\n");
			fflush(stderr);
		}
		break;
	    default:
		break;
	}

	memcpy(previous, current, sizeof(*current));

	return succeeded;
}


/* エネルギー値の更新 */
int epuck_energy_update(void)
{
	return ai_agent_get_state()->energy = epuck_energyUpdate();
}


/* スリープ */
void epuck_sleep(int ms)
{
	/* fprintf(stderr, "\n."); */
	_sleep_(ms);
	/* fprintf(stderr, ".\n\n"); */
}
