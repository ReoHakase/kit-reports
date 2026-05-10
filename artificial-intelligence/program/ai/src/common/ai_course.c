#include "ai_course.h"

/* 初期化 */
void ai_course_initialize(void)
{
	if(_USE_SIMULATOR_)
		ai_course_finalize();
}


/* 終了処理 */
void ai_course_finalize(void)
{
	if(_USE_SIMULATOR_)
	{
		int i;

		if(course_height)
		{
			for(i=0;i<course_height;i++)
				free(course[i]);
			free(course);
		}
		course_width = 0;
		course_height = 0;
		course = NULL;
	}
}


/* コースを読み込む */
int ai_course_read(const char *filename)
{
	FILE *f;
	char buf[256];
	int w, h;
	int i;
	int line;
	int x, y;
	int n;
	int blank;
	char marker, dir;
	ai_agent *state;
	int init_pos_set;
	int init_dir_set;

	if(_USE_SIMULATOR_)
	{
		ai_course_initialize();

		if((f = fopen(filename, "r")) == NULL)
		{
			ai_print_fatal_error("Can't open %s\n", filename);
			return 0;
		}

		line = 0;
		while(fgets_crlf(buf, sizeof(buf), f))
		{
			++line;
			if(ai_course_trim(buf))
			{
				if(sscanf(buf, "%d %d", &w, &h) < 2)
				{
					ai_print_fatal_error("Error in %s:\nCan't read course width/height.\n", filename);
					fclose(f);
					return 0;
				}
				if(w <= 0 || h <= 0)
				{
					ai_print_fatal_error("Error in %s:\nInvalid course width/height.\n", filename);
					fclose(f);
					return 0;
				}
				break;
			}
		}

		course_width = w;
		course_height = h;
		course = (ai_course **)malloc(h * sizeof(*course));
		if(!course)
		{
			ai_print_fatal_error("Memory allocation failed.");
			fclose(f);
			return 0;
		}

		for(i=0;i<h;i++)
		{
			course[i] = (ai_course *)malloc(w * sizeof(**course));
			if(!course[i])
			{
				ai_print_fatal_error("Memory allocation failed.");
				fclose(f);
				while(--i >= 0)
					free(course[i]);
				free(course);
				return 0;
			}
		}

		blank = MAKE_COURSE(ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank, ai_course_blank);
		for(y=0;y<h;y++)
		{
			for(x=0;x<w;x++)
			{
				course[y][x].type = blank;
				course[y][x].last_marker_recognition_time = NOT_RECOGNIZED_ALL;
				course[y][x].last_point_recognition_time = NOT_RECOGNIZED_ALL;
			}
		}

		init_pos_set = 0;
		init_dir_set = 0;
		state = ai_agent_get_state();
		while(1)
		{
			while(fgets_crlf(buf, sizeof(buf), f))
			{
				++line;
				if(ai_course_trim(buf))
					break;
			}
			if(feof(f))
				break;
			n = sscanf(buf, "%d %d %c %c", &x, &y, &marker, &dir);
			if(n < 3 || x < 0 || x >= w || y < 0 || y >= h)
			{
				ai_print_fatal_error("Error in %s:\nInvalid course description at line %d.\n", filename, line);
				fclose(f);
				ai_course_finalize();
				return 0;
			}
			if(n == 3)
				dir = 0;
			if(marker == AI_DESC_CRS_INIT_POS)
			{
				state->x = x;
				state->y = y;
				init_pos_set = 1;
			}
			else if(marker == AI_DESC_CRS_INIT_DIR)
			{
				init_dir_set = 1;
				switch(x)
				{
				case 0:
					state->way = ai_way_east; break;
				case 4:
					state->way = ai_way_west; break;
				case 8:
					state->way = ai_way_south; break;
				case 12:
					state->way = ai_way_north; break;
				default:
					init_dir_set = 0;
				}
			}
			else if(marker == AI_DESC_CRS_DUMMY)
			{
				/* ignored */
			}
			else if(!ai_course_set_course(&course[y][x], marker, dir))
			{
				ai_print_fatal_error("Error in %s:\nInvalid course description at line %d.\n", filename, line);
				fclose(f);
				ai_course_finalize();
				return 0;
			}
		}

		for(y=0;y<h;y++)
		{
			for(x=0;x<w;x++)
				ai_course_modify_course(&course[y][x]);
		}

		if(!init_pos_set)
			ai_course_get_init_pos(&state->x, &state->y);
		if(!init_dir_set)
			state->way = RAND(4);

		state->initx = state->x;
		state->inity = state->y;
		state->initway = state->way;

		fclose(f);
	}
	return 1;
}


/* (設定ファイルの記述から)コースのマスの種類を取得・設定する */
int ai_course_set_course(ai_course *course, char marker, char dir)
{
	const int wall = MAKE_COURSE(ai_course_wall, ai_course_wall, ai_course_wall, ai_course_wall, ai_course_wall);
	int lsh;
	int mask;
	int flag;

	if(_USE_SIMULATOR_)
	{
		if(marker == AI_DESC_CRS_WALL_S)
		{
			course->type = wall;
			return 1;
		}

		switch(dir)
		{
		case AI_DESC_CRS_DIR_NORTH_S:
			lsh = SH_NORTH;
			break;
		case AI_DESC_CRS_DIR_SOUTH_S:
			lsh = SH_SOUTH;
			break;
		case AI_DESC_CRS_DIR_WEST_S:
			lsh = SH_WEST;
			break;
		case AI_DESC_CRS_DIR_EAST_S:
			lsh = SH_EAST;
			break;
		case AI_DESC_CRS_DIR_FLOOR_S:
			lsh = SH_FLOOR;
			break;
		default:
			return 0;
		}

		mask = COURSE_MASK << lsh;

		switch(marker)
		{
		case AI_DESC_CRS_ENERGY_S:
			flag = ai_course_energy << lsh;
			break;
		case AI_DESC_CRS_POINT_S:
			flag = ai_course_point << lsh;
			break;
		case AI_DESC_CRS_ENERGY_LEFT_S:
			flag = ai_course_hint_energy_left << lsh;
			break;
		case AI_DESC_CRS_ENERGY_RIGHT_S:
			flag = ai_course_hint_energy_right << lsh;
			break;
		case AI_DESC_CRS_ENERGY_BACKWARD_S:
			flag = ai_course_hint_energy_backward << lsh;
			break;
		case AI_DESC_CRS_POINT_LEFT_S:
			flag = ai_course_hint_point_left << lsh;
			break;
		case AI_DESC_CRS_POINT_RIGHT_S:
			flag = ai_course_hint_point_right << lsh;
			break;
		case AI_DESC_CRS_POINT_BACKWARD_S:
			flag = ai_course_hint_point_backward << lsh;
			break;
		default:
			return 0;
		}

		if(course->type == wall)
			course->type = flag;
		else
			course->type = (course->type & ~mask) | flag;

		return 1;
	}
	return 0;
}


/* コースのマスの種類を修正する（マーカがあるマスのマーカが設置されていない方向を壁扱いに）*/
void ai_course_modify_course(ai_course *course)
{
	const int north = COURSE_NORTH(course->type);
	const int south = COURSE_SOUTH(course->type);
	const int west = COURSE_WEST(course->type);
	const int east = COURSE_EAST(course->type);
	const int flr = COURSE_FLOOR(course->type);

	if((north == ai_course_blank && south == ai_course_blank && west == ai_course_blank && east == ai_course_blank && flr == ai_course_blank) || (north == ai_course_wall && south == ai_course_wall && west == ai_course_wall && east == ai_course_wall && flr == ai_course_wall))
		return;

	if(north != ai_course_blank || south != ai_course_blank || west != ai_course_blank || east != ai_course_blank)
		course->type = MAKE_COURSE(east == ai_course_blank ? ai_course_wall : east, west == ai_course_blank ? ai_course_wall : west, south == ai_course_blank ? ai_course_wall : south, north == ai_course_blank ? ai_course_wall : north, ai_course_blank);
}


/* コースのマスの種類を取得する */
int ai_course_get_desc(char marker, char dir)
{
	int ret;
	int lsh;

	if(marker == AI_DESC_CRS_WALL_S)
		return MAKE_COURSE(ai_course_wall, ai_course_wall, ai_course_wall, ai_course_wall, ai_course_wall);

	switch(dir)
	{
	case AI_DESC_CRS_DIR_NORTH_S:
		lsh = SH_NORTH;
		break;
	case AI_DESC_CRS_DIR_SOUTH_S:
		lsh = SH_SOUTH;
		break;
	case AI_DESC_CRS_DIR_WEST_S:
		lsh = SH_WEST;
		break;
	case AI_DESC_CRS_DIR_EAST_S:
		lsh = SH_EAST;
		break;
	case AI_DESC_CRS_DIR_FLOOR_S:
		lsh = SH_FLOOR;
		break;
	default:
		return ai_course_invalid;
	}

	switch(marker)
	{
	case AI_DESC_CRS_ENERGY_S:
		ret = ai_course_energy << lsh;
		break;
	case AI_DESC_CRS_POINT_S:
		ret = ai_course_point << lsh;
		break;
	case AI_DESC_CRS_ENERGY_LEFT_S:
		ret = ai_course_hint_energy_left << lsh;
		break;
	case AI_DESC_CRS_ENERGY_RIGHT_S:
		ret = ai_course_hint_energy_right << lsh;
		break;
	case AI_DESC_CRS_ENERGY_BACKWARD_S:
		ret = ai_course_hint_energy_backward << lsh;
		break;
	case AI_DESC_CRS_POINT_LEFT_S:
		ret = ai_course_hint_point_left << lsh;
		break;
	case AI_DESC_CRS_POINT_RIGHT_S:
		ret = ai_course_hint_point_right << lsh;
		break;
	case AI_DESC_CRS_POINT_BACKWARD_S:
		ret = ai_course_hint_point_backward << lsh;
		break;
	default:
		return ai_course_invalid;
	}

	return ret;
}


/* コースの記述からコメントや余分なスペースを除去する */
char *ai_course_trim(char *string)
{
	char *p = strchr(string, ';');

	if(p)	/* セミコロン以下はコメント */
		*p-- = 0;
	else
		p = string + strlen(string) - 1;

	while(p >= string)
	{
		if(*p != ' ' && *p != '\t' && *p != '\n')
			break;
		*p-- = 0;
	}

	p = string;
	while(*p == ' ' || *p == '\t')
		++p;

	if(!*p)
		return NULL;

	if(p > string)
		memmove(string, p, strlen(string) - (p - string));

	return string;
}


/* 初期位置を得る */
void ai_course_get_init_pos(int *x, int *y)
{
	if(_USE_SIMULATOR_)
	{
		do
		{
			*x = RAND(course_width);
			*y = RAND(course_height);
		}while(!IS_COURSE_BLANK(course[*y][*x].type));
	}
	else
	{
		*x = 0;
		*y = 0;
	}
}


/* 進入可能な方向を得る */
int ai_course_get_movable_flags(const ai_agent *state)
{
	int flags;

	if(_USE_SIMULATOR_)
	{
		flags = 0;

		switch(state->way)
		{
		case ai_way_north:
			if(state->y > 0 && IS_COURSE_MOVABLE(course[state->y - 1][state->x].type))
				flags |= MOVABLE_FORWARD;
			if(state->y < course_height - 1 && IS_COURSE_MOVABLE(course[state->y + 1][state->x].type))
				flags |= MOVABLE_BACKWARD;
			if(state->x > 0 && IS_COURSE_MOVABLE(course[state->y][state->x - 1].type))
				flags |= MOVABLE_LEFT;
			if(state->x < course_width - 1 && IS_COURSE_MOVABLE(course[state->y][state->x + 1].type))
				flags |= MOVABLE_RIGHT;
			break;
		case ai_way_south:
			if(state->y < course_height - 1 && IS_COURSE_MOVABLE(course[state->y + 1][state->x].type))
				flags |= MOVABLE_FORWARD;
			if(state->y > 0 && IS_COURSE_MOVABLE(course[state->y - 1][state->x].type))
				flags |= MOVABLE_BACKWARD;
			if(state->x < course_width - 1 && IS_COURSE_MOVABLE(course[state->y][state->x + 1].type))
				flags |= MOVABLE_LEFT;
			if(state->x > 0 && IS_COURSE_MOVABLE(course[state->y][state->x - 1].type))
				flags |= MOVABLE_RIGHT;
			break;
		case ai_way_east:
			if(state->x < course_width - 1 && IS_COURSE_MOVABLE(course[state->y][state->x + 1].type))
				flags |= MOVABLE_FORWARD;
			if(state->x > 0 && IS_COURSE_MOVABLE(course[state->y][state->x - 1].type))
				flags |= MOVABLE_BACKWARD;
			if(state->y > 0 && IS_COURSE_MOVABLE(course[state->y - 1][state->x].type))
				flags |= MOVABLE_LEFT;
			if(state->y < course_height - 1 && IS_COURSE_MOVABLE(course[state->y + 1][state->x].type))
				flags |= MOVABLE_RIGHT;
			break;
		case ai_way_west:
			if(state->x > 0 && IS_COURSE_MOVABLE(course[state->y][state->x - 1].type))
				flags |= MOVABLE_FORWARD;
			if(state->x < course_width - 1 && IS_COURSE_MOVABLE(course[state->y][state->x + 1].type))
				flags |= MOVABLE_BACKWARD;
			if(state->y < course_height - 1 && IS_COURSE_MOVABLE(course[state->y + 1][state->x].type))
				flags |= MOVABLE_LEFT;
			if(state->y > 0 && IS_COURSE_MOVABLE(course[state->y - 1][state->x].type))
				flags |= MOVABLE_RIGHT;
			break;
		}

		return flags;
	}
	else if(_USE_EPUCK_)
	{
		Sensor *sensor = &(ai_agent_get_state()->sensor);

		if(!epuck_get_prox_sensor(sensor))
			return MOVABLE_LEFT | MOVABLE_RIGHT | MOVABLE_FORWARD | MOVABLE_BACKWARD;

		flags = 0;

		if(sensor->log_ir[FL] < _AVOID_TH_ && sensor->log_ir[FR] < _AVOID_TH_)
			flags |= MOVABLE_FORWARD;
		if(sensor->log_ir[BL] < _AVOID_TH_ && sensor->log_ir[BR] < _AVOID_TH_)
			flags |= MOVABLE_BACKWARD;
		if(sensor->log_ir[L] < _AVOID_TH_)
			flags |= MOVABLE_LEFT;
		if(sensor->log_ir[R] < _AVOID_TH_)
			flags |= MOVABLE_RIGHT;

		return flags;
	}
	return 0;
}


/* 正面（シミュレータの場合は正面または床）にあるものを得る */
ai_course_info ai_course_get_front(const ai_agent *state)
{
	ai_course_info info;
	/*
	double f_distance;
	Sensor *sensor;
	*/
	ai_course_value course_floor;
	int is_floor_marker;
	int is_wall_marker_recognized;

	if(_USE_SIMULATOR_)
	{
		/* 床と壁の両方にマーカがある場合は壁のマーカが優先される（床のマーカを優先すると壁のマーカが読めなくなるので） */
		course_floor = COURSE_FLOOR(course[state->y][state->x].type);
		if(course_floor == ai_course_wall)
			course_floor = ai_course_blank; /* 床にマーカが無い場合は info.floor に ai_course_blank を設定する（ai_course_wall は設定不可）のでここで念のためにチェックしておく */

		is_floor_marker = IS_FLOOR_MARKER(course[state->y][state->x].type);
		is_wall_marker_recognized = 0;

		info.front = ai_course_wall;
		info.floor = ai_course_blank;

		switch(state->way)
		{
		case ai_way_north:
			if(state->y > 0)
			{
				info.front = COURSE_SOUTH(course[state->y - 1][state->x].type);
				if(!is_floor_marker || IS_SOUTH_MARKER(course[state->y - 1][state->x].type))
					is_wall_marker_recognized = 1;
			}
			break;
		case ai_way_south:
			if(state->y < course_height - 1)
			{
				info.front = COURSE_NORTH(course[state->y + 1][state->x].type);
				if(!is_floor_marker || IS_NORTH_MARKER(course[state->y + 1][state->x].type))
					is_wall_marker_recognized = 1;
			}
			break;
		case ai_way_east:
			if(state->x < course_width - 1)
			{
				info.front = COURSE_WEST(course[state->y][state->x + 1].type);
				if(!is_floor_marker || IS_WEST_MARKER(course[state->y][state->x + 1].type))
					is_wall_marker_recognized = 1;
			}
			break;
		case ai_way_west:
			if(state->x > 0)
			{
				info.front = COURSE_EAST(course[state->y][state->x - 1].type);
				if(!is_floor_marker || IS_EAST_MARKER(course[state->y][state->x - 1].type))
					is_wall_marker_recognized = 1;
			}
			break;
		}

		if(course_floor != ai_course_blank)
		{
			/* 床マーカの上で曲がった時の多重認識防止 */
			if(GET_LAST_MARKER_RECOGNITION_TIME_FLOOR(state->x, state->y) != NOT_RECOGNIZED && GET_LAST_MARKER_RECOGNITION_TIME_FLOOR(state->x, state->y) >= state->total_actions - 1)
			{
				/* 一つ前のステップで床マーカを認識していた場合は，床マーカの認識時間を更新して多重に認識されない（次にこの関数が呼ばれた時に上の if の条件が成立する）ようにする */
				SET_LAST_MARKER_RECOGNITION_TIME_FLOOR(state->x, state->y, state->total_actions);
				if(course_floor == ai_course_point)
					SET_LAST_POINT_RECOGNITION_TIME_FLOOR(state->x, state->y, state->total_actions);
				course_floor = ai_course_blank; /* 前のステップで既にこのマーカを認識していた場合は，多重認識防止のためここの床には何もないとみなす */
			}
		}

		if(!is_wall_marker_recognized)
			info.floor = course_floor;

		return info;
	}
	else if(_USE_EPUCK_)
	{
		info.floor = ai_course_blank;
		/*
		sensor = &ai_agent_get_state()->sensor;
		if(!ai_agent_get_state()->is_going_forward && epuck_get_prox_sensor(sensor))
		{
			f_distance = (sensor->log_ir[FL] > sensor->log_ir[FR]) ? sensor->log_ir[FL] : sensor->log_ir[FR];
			if(f_distance <= SURVEY_TH)
				return ai_course_blank;
		}
		*/

		/* 撮影 */
		/*
		epuck_LED(4, LED_ON);
		fprintf(stderr, "Recognizing marker ... ");
		fflush(stderr);
		ai_agent_get_state()->sensor.img = epuck_image_RecognizeMarker4();
		fprintf(stderr, "%s\n", epuck_image_GetMarkerDesc(ai_agent_get_state()->sensor.img));
		epuck_LED(4, LED_OFF);
		*/
		ai_agent_recognize_marker_s();

		switch(ai_agent_get_state()->sensor.img)
		{
		case MK_POINT:
			info.front = ai_course_point;
			break;
		case MK_POINT_LEFT:
			info.front = ai_course_hint_point_left;
			break;
		case MK_POINT_RIGHT:
			info.front = ai_course_hint_point_right;
			break;
		case MK_POINT_BACKWARD:
			info.front = ai_course_hint_point_backward;
			break;
		case MK_ENERGY:
			info.front = ai_course_energy;
			break;
		case MK_ENERGY_LEFT:
			info.front = ai_course_hint_energy_left;
			break;
		case MK_ENERGY_RIGHT:
			info.front = ai_course_hint_energy_right;
			break;
		case MK_ENERGY_BACKWARD:
			info.front = ai_course_hint_energy_backward;
			break;
		default:	/* case MK_OTHERS: */
			info.front = ai_course_wall;
			break;
		}

		return info;
	}
	memset(&info, 0, sizeof(info));
	return info;
}


/* コースの幅を得る */
int ai_course_get_width(void)
{
	return course_width;
}


/* コースの高さを得る */
int ai_course_get_height(void)
{
	return course_height;
}


/* コースを得る */
const ai_course * const *ai_course_get_course(void)
{
	return (const ai_course * const *)course;
}


/* マーカの最終認識時刻を更新する */
void ai_course_update_last_marker_recognition_time(const ai_agent *state)
{
	if(_USE_SIMULATOR_)
	{
		if(state->floor != ai_course_blank)
			SET_LAST_MARKER_RECOGNITION_TIME_FLOOR(state->x, state->y, state->total_actions);
		else
		{
			switch(state->way)
			{
			case ai_way_north:
				if(state->y > 0)
					SET_LAST_MARKER_RECOGNITION_TIME_SOUTH(state->x, state->y - 1, state->total_actions);
				break;
			case ai_way_south:
				if(state->y < course_height - 1)
					SET_LAST_MARKER_RECOGNITION_TIME_NORTH(state->x, state->y + 1, state->total_actions);
				break;
			case ai_way_east:
				if(state->x < course_width - 1)
					SET_LAST_MARKER_RECOGNITION_TIME_WEST(state->x + 1, state->y, state->total_actions);
				break;
			case ai_way_west:
				if(state->x > 0)
					SET_LAST_MARKER_RECOGNITION_TIME_EAST(state->x - 1, state->y, state->total_actions);
				break;
			}
		}
	}
}


/* マーカの最終認識時刻を更新する */
void ai_course_update_last_point_recognition_time(const ai_agent *state)
{
	if(_USE_SIMULATOR_)
	{
		if(state->floor == ai_course_point)
			SET_LAST_POINT_RECOGNITION_TIME_FLOOR(state->x, state->y, state->total_actions);
		else
		{
			switch(state->way)
			{
			case ai_way_north:
				if(state->y > 0)
					SET_LAST_POINT_RECOGNITION_TIME_SOUTH(state->x, state->y - 1, state->total_actions);
				break;
			case ai_way_south:
				if(state->y < course_height - 1)
					SET_LAST_POINT_RECOGNITION_TIME_NORTH(state->x, state->y + 1, state->total_actions);
				break;
			case ai_way_east:
				if(state->x < course_width - 1)
					SET_LAST_POINT_RECOGNITION_TIME_WEST(state->x + 1, state->y, state->total_actions);
				break;
			case ai_way_west:
				if(state->x > 0)
					SET_LAST_POINT_RECOGNITION_TIME_EAST(state->x - 1, state->y, state->total_actions);
				break;
			}
		}
	}
}


/* ポイントマーカの得点を得る */
int ai_course_get_point(const ai_agent *state)
{
	if(_USE_SIMULATOR_)
	{
		int last_recognition_time;

		if(state->floor != ai_course_blank)
			last_recognition_time = (int)GET_LAST_POINT_RECOGNITION_TIME_FLOOR(state->x, state->y);
		else
		{
			switch(state->way)
			{
			case ai_way_north:
				last_recognition_time = (int)GET_LAST_POINT_RECOGNITION_TIME_SOUTH(state->x, state->y - 1);
				break;
			case ai_way_south:
				last_recognition_time = (int)GET_LAST_POINT_RECOGNITION_TIME_NORTH(state->x, state->y + 1);
				break;
			case ai_way_east:
				last_recognition_time = (int)GET_LAST_POINT_RECOGNITION_TIME_WEST(state->x + 1, state->y);
				break;
			default: /* case ai_way_west: */
				last_recognition_time = (int)GET_LAST_POINT_RECOGNITION_TIME_EAST(state->x - 1, state->y);
				break;
			}
		}

		if(last_recognition_time == NOT_RECOGNIZED)
			return _MAX_POINT_MARKER_SCORE_;

		return state->total_actions - last_recognition_time >= _MAX_POINT_MARKER_SCORE_ ? _MAX_POINT_MARKER_SCORE_ :  state->total_actions - last_recognition_time;
	}
	return 0;
}


/* マーカの最終認識時刻をリセットする */
void ai_course_reset_last_recognition_time(void)
{
	int x, y;

	for(y=0;y<course_height;y++)
	{
		for(x=0;x<course_width;x++)
		{
			course[y][x].last_marker_recognition_time = NOT_RECOGNIZED_ALL;
			course[y][x].last_point_recognition_time = NOT_RECOGNIZED_ALL;
		}
	}
}
