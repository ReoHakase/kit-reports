/*
 *	Project-based Learning II (CPU)
 *
 *	Program:	instruction set simulator of the Educational CPU Board
 *	File Name:	cpuboard.c
 *	Descrioption:	simulation(emulation) of an instruction
 */

#include "cpuboard.h"

#include <stdio.h>

#define A_ACC 0b00000000
#define A_IX 0b00000001
#define B_ACC 0b00000000
#define B_IX 0b00000001
#define B_LITERAL_D 0b00000010
#define B_ABS_PROG_D 0b00000100
#define B_ABS_DATA_D 0b00000101
#define B_REL_PROG_IXD 0b00000110
#define B_REL_DATA_IXD 0b00000111

/*=============================================================================
 *   Simulation of a Single Instruction
 *===========================================================================*/
int step(Cpub *cpub) {
  /*
   *   [ add codes here for the simulation of an instruction ]
   *   [ return RUN_STEP or RUN_HALT ]
   */

  Uword *ir1 = &cpub->mem[cpub->pc++];
  Uword A = (*ir1 & 0b00001000) >> 3;  // 0000000A
  Uword B = (*ir1 & 0b00000111);       // 00000BBB
  printf("IR1: 0x%x, IR2: 0x%x, A: 0x%x, B: 0x%x\n", *ir1, *ir1 + 1, A, B);

  // NOP
  if ((*ir1 & 0b11111000) == 0b00000000) {
    return RUN_STEP;
  }

  // ST 0111ABBB
  if ((*ir1 & 0b11110000) == 0b01110000) {
    Uword *A_ptr = NULL;
    switch (A) {
      case A_ACC:
        A_ptr = &cpub->acc;
        break;
      case A_IX:
        A_ptr = &cpub->ix;
        break;
      default:
        break;
    }
    Uword *B_ptr = NULL;
    switch (B) {
      case B_ACC:
        B_ptr = &cpub->acc;
        break;
      case B_IX:
        B_ptr = &cpub->ix;
        break;
      case B_LITERAL_D:
      case B_LITERAL_D | 0b00000001:
        fprintf(stderr,
                "A ST instruction with literal target is not supported.\n");
        return RUN_HALT;
        break;
      case B_ABS_PROG_D: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2];
      } break;
      case B_ABS_DATA_D: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2 + 0x100];
      } break;
      case B_REL_PROG_IXD: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2 + cpub->ix];
      } break;
      case B_REL_DATA_IXD: {
        Uword *ir2 = &cpub->mem[cpub->pc++];
        B_ptr = &cpub->mem[*ir2 + cpub->ix + 0x100];
      } break;
      default:
        break;
    }

    if (A_ptr != NULL && B_ptr != NULL) {
      *B_ptr = *A_ptr;
    } else {
      fprintf(stderr,
              "Resolving address for either A or B failed. A: %p, B: %p\n",
              A_ptr, B_ptr);
      return RUN_HALT;
    }
    return RUN_STEP;
  }

  return RUN_HALT;
}
