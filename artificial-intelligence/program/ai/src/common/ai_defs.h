#ifndef _AI_DEFS_H_
#define _AI_DEFS_H_

/* 行動の記述に関する定義 */
#define AI_DESC_ACT_GO_FORWARD "go_forward"
#define AI_DESC_ACT_TURN_LEFT "turn_left"
#define AI_DESC_ACT_TURN_RIGHT "turn_right"
#define AI_DESC_ACT_TURN_AROUND "turn_around"
#define AI_DESC_ACT_TURN_AT_RANDOM "turn_at_random"
#define AI_DESC_ACT_ACT_AT_RANDOM "act_at_random"
#define AI_DESC_ACT_HALT "halt"
/* 行動のIDに関する定義 */
#define AI_ID_ACT_GO_FORWARD 0
#define AI_ID_ACT_TURN_LEFT 1
#define AI_ID_ACT_TURN_RIGHT 2
#define AI_ID_ACT_TURN_AROUND 3
#define AI_ID_ACT_TURN_AT_RANDOM 4
#define AI_ID_ACT_ACT_AT_RANDOM 5
#define AI_ID_ACT_HALT 6

/* コースの記述に関する定義 */
#define AI_DESC_CRS_BLANK "_"
#define AI_DESC_CRS_WALL "#"
#define AI_DESC_CRS_ENERGY "E"
#define AI_DESC_CRS_ENERGY_LEFT "A"
#define AI_DESC_CRS_ENERGY_RIGHT "B"
#define AI_DESC_CRS_ENERGY_BACKWARD "C"
#define AI_DESC_CRS_POINT "P"
#define AI_DESC_CRS_POINT_LEFT "X"
#define AI_DESC_CRS_POINT_RIGHT "Y"
#define AI_DESC_CRS_POINT_BACKWARD "Z"
#define AI_DESC_CRS_DIR_NORTH "n"
#define AI_DESC_CRS_DIR_SOUTH "s"
#define AI_DESC_CRS_DIR_EAST "e"
#define AI_DESC_CRS_DIR_WEST "w"
/* 以下設定ファイル内での表記 */
#define AI_DESC_CRS_BLANK_S ' '
#define AI_DESC_CRS_WALL_S '#'
#define AI_DESC_CRS_ENERGY_S 'E'
#define AI_DESC_CRS_ENERGY_LEFT_S 'A'
#define AI_DESC_CRS_ENERGY_RIGHT_S 'B'
#define AI_DESC_CRS_ENERGY_BACKWARD_S 'C'
#define AI_DESC_CRS_POINT_S 'P'
#define AI_DESC_CRS_POINT_LEFT_S 'X'
#define AI_DESC_CRS_POINT_RIGHT_S 'Y'
#define AI_DESC_CRS_POINT_BACKWARD_S 'Z'
#define AI_DESC_CRS_DIR_NORTH_S 'n'
#define AI_DESC_CRS_DIR_SOUTH_S 's'
#define AI_DESC_CRS_DIR_EAST_S 'e'
#define AI_DESC_CRS_DIR_WEST_S 'w'
#define AI_DESC_CRS_DIR_FLOOR_S '_'
#define AI_DESC_CRS_INIT_POS '@'
#define AI_DESC_CRS_INIT_DIR '>'
#define AI_DESC_CRS_DUMMY '%'

/* 優先マーカに関する定義 */
#define MARKER_WALL  0
#define MARKER_FLOOR 1

/* atexit/_onexit の型等の定義 */
#ifdef _MSC_VER
#define ATEXIT _onexit
#define ATEXIT_TYPE int
#define ATEXIT_RETURN(retval) return (retval)
#else
#define ATEXIT atexit
#define ATEXIT_TYPE void
#define ATEXIT_RETURN(retval)
#endif

#endif
