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

#define SM_RA 0b00000000
#define SM_LA 0b00000001
#define SM_RL 0b00000010
#define SM_LL 0b00000011

#define BC_A 0b0000
#define BC_VF 0b1000
#define BC_NZ 0b0001
#define BC_Z 0b1001
#define BC_ZP 0b0010
#define BC_N 0b1010
#define BC_P 0b0011
#define BC_ZN 0b1011
#define BC_NI 0b0100
#define BC_NO 0b1100
#define BC_NC 0b0101
#define BC_C 0b1101
#define BC_GE 0b0110
#define BC_LT 0b1110
#define BC_GT 0b0111
#define BC_LE 0b1111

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

  // ========== NOP, HLT, OUT, IN, RCF, SCF ==========

  // NOP: do nothing
  if ((*ir1 & 0b11111000) == 0b00000000) {
    return RUN_STEP;
  }

  // HLT: halt
  if ((*ir1 & 0b11111100) == 0b00001100) {
    return RUN_HALT;
  }

  // OUT: ACC -> OBUF
  if ((*ir1 & 0b11111000) == 0b00010000) {
    cpub->obuf.buf = cpub->acc;
    cpub->obuf.flag = 1;
    return RUN_STEP;
  }

  // IN: IBUF -> ACC
  if ((*ir1 & 0b11111000) == 0b00011000) {
    cpub->acc = cpub->ibuf->buf;
    cpub->ibuf->flag = 0;
    return RUN_STEP;
  }

  // RCF: CF = 0
  if ((*ir1 & 0b11111000) == 0b00100000) {
    cpub->cf = 0;
    return RUN_STEP;
  }

  // SCF: CF = 1
  if ((*ir1 & 0b11111000) == 0b00101000) {
    cpub->cf = 1;
    return RUN_STEP;
  }

  // ========== Ssm, Rsm, Bbc, JAL, JR ==========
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
  if (A_ptr == NULL) {
    fprintf(stderr, "Resolving address for A failed. A: %p\n", A_ptr);
    return RUN_HALT;
  }
  Uword shift_mode = (*ir1 & 0b00000011);

  // Ssm: A -> Shift -> A
  if ((*ir1 & 0b11110000) == 0b01000000 && (*ir1 & 0b00000100) == 0b00000000) {
    switch (shift_mode) {
      case SM_RA:
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1;
        *A_ptr = *A_ptr | ((*A_ptr & 0b01000000) << 1);
        break;
      case SM_LA:
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1;
        break;
      case SM_RL:
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1;
        break;
      case SM_LL:
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1;
        break;
      default:
        break;
    }
    return RUN_STEP;
  }

  // Rsm: A -> Shift -> A
  if ((*ir1 & 0b11110000) == 0b01000000 && (*ir1 & 0b00000100) == 0b00000100) {
    Bit prev_cf = cpub->cf, temp = 0;
    switch (shift_mode) {
      case SM_RA:
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1;
        *A_ptr = *A_ptr | (prev_cf << 7);
        break;
      case SM_LA:
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1 | (prev_cf << 7);
        break;
      case SM_RL:
        temp = *A_ptr & 0b00000001;
        cpub->cf = *A_ptr & 0b00000001;
        *A_ptr = *A_ptr >> 1 | (temp << 7);
        break;
      case SM_LL:
        temp = (*A_ptr & 0b10000000) >> 7;
        cpub->cf = (*A_ptr & 0b10000000) >> 7;
        *A_ptr = *A_ptr << 1 | temp;
        break;
      default:
        break;
    }
    return RUN_STEP;
  }

  // Bbc: B' -> PC
  if ((*ir1 & 0b11110000) == 0b00110000) {
    Uword bc = (*ir1 & 0b00001111);
    Bit flag =
        (bc == BC_A) || (bc == BC_VF && cpub->vf == 1) ||
        (bc == BC_NZ && cpub->zf == 0) || (bc == BC_Z && cpub->zf == 1) ||
        (bc == BC_ZP && cpub->nf == 0) || (bc == BC_N && cpub->nf == 1) ||
        (bc == BC_P && (cpub->nf == 0 && cpub->zf == 0)) ||
        (bc == BC_ZN && (cpub->nf == 1 || cpub->zf == 1)) ||
        (bc == BC_NI && cpub->ibuf->flag == 0) ||
        (bc == BC_NO && cpub->obuf.flag == 0) ||
        (bc == BC_NC && cpub->cf == 0) || (bc == BC_C && cpub->cf == 1) ||
        (bc == BC_GE && (cpub->vf ^ cpub->nf) == 0) ||
        (bc == BC_LT && (cpub->vf ^ cpub->nf) == 1) ||
        (bc == BC_GT && ((cpub->vf ^ cpub->nf) == 0 && cpub->zf == 0)) ||
        (bc == BC_LE && ((cpub->vf ^ cpub->nf) == 1 || cpub->zf == 1));
    Uword b_prime = cpub->mem[cpub->pc++];
    if (flag) {
      cpub->pc = b_prime;
    }
    return RUN_STEP;
  }

  // JAL: PC+2 -> ACC; B' -> PC
  if (*ir1 == 0b00001010) {
    cpub->acc = cpub->pc + 2;
    Uword b_prime = cpub->mem[cpub->pc++];
    cpub->pc = b_prime;
    return RUN_STEP;
  }

  // JR: ACC -> PC
  if (*ir1 == 0b00001011) {
    cpub->pc = cpub->acc;
    return RUN_STEP;
  }

  // ========== LD, ST, ADD, ADC, SUB, SBC, CMP, AND, OR, EOR
  Uword *B_ptr = NULL, *ir2 = NULL;
  switch (B) {
    case B_ACC:
      B_ptr = &cpub->acc;
      break;
    case B_IX:
      B_ptr = &cpub->ix;
      break;
    case B_LITERAL_D:
    case B_LITERAL_D | 0b00000001:
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = ir2;
      break;
    case B_ABS_PROG_D: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2];
    } break;
    case B_ABS_DATA_D: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + 0x100];
    } break;
    case B_REL_PROG_IXD: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + cpub->ix];
    } break;
    case B_REL_DATA_IXD: {
      ir2 = &cpub->mem[cpub->pc++];
      B_ptr = &cpub->mem[*ir2 + cpub->ix + 0x100];
    } break;
    default:
      break;
  }
  if (B_ptr == NULL) {
    fprintf(stderr, "Resolving address for B failed. B: %p\n", B_ptr);
    return RUN_HALT;
  }

  // LD: B -> A
  if ((*ir1 & 0b11110000) == 0b01100000) {
    *A_ptr = *B_ptr;
    return RUN_STEP;
  }

  // ST: A -> B
  if ((*ir1 & 0b11110000) == 0b01110000) {
    *B_ptr = *A_ptr;
    return RUN_STEP;
  }

  // ADD: A + B -> A
  if ((*ir1 & 0b11110000) == 0b10110000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A + B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // ADC: A + B + CF -> A
  if ((*ir1 & 0b11110000) == 0b10010000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A + B + cpub->cf);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->cf = ((Am & Bm) | ((Am | Bm) & (~Sm & 0x80))) ? 1 : 0;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // SUB: A - B -> A
  if ((*ir1 & 0b11110000) == 0b10100000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A - B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // SBC: A - B - CF -> A
  if ((*ir1 & 0b11110000) == 0b10000000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A - B - cpub->cf);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->cf = ((Am & Bm) | ((Am | Bm) & (~Sm & 0x80))) ? 1 : 0;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // CMP: A - B
  if ((*ir1 & 0b11110000) == 0b11110000) {
    Uword A = *A_ptr, B = *B_ptr;
    Uword S = (Uword)(A - B);
    Uword Am = A & 0x80, Bm = B & 0x80, Sm = S & 0x80;
    cpub->vf = (((A ^ S) & 0x80) && ((B ^ S) & 0x80)) ? 1 : 0;
    cpub->nf = (Sm != 0);
    cpub->zf = (S == 0);
    return RUN_STEP;
  }

  // AND: A & B -> A
  if ((*ir1 & 0b11110000) == 0b11100000) {
    Uword S = *A_ptr & *B_ptr;
    cpub->nf = (S & 0x80) != 0;
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // OR: A | B -> A
  if ((*ir1 & 0b11110000) == 0b11010000) {
    Uword S = *A_ptr | *B_ptr;
    cpub->nf = (S & 0x80) != 0;
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  // EOR: A ^ B -> A
  if ((*ir1 & 0b11110000) == 0b11000000) {
    Uword S = *A_ptr ^ *B_ptr;
    cpub->nf = (S & 0x80) != 0;
    cpub->zf = (S == 0);
    *A_ptr = S;
    return RUN_STEP;
  }

  return RUN_HALT;
}
