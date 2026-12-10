#ifndef MINA_SCORE_H
#define MINA_SCORE_H

#include <stdint.h>

#include "chess_board.h"

/* Call after loading the chess program and weights and calling
 * init_interrupts(). Pass scratchpad vector addresses from the chess program.
 * Input is 98 tiles of eight vectors each. The score is in lane 0 of
 * output_vector, the first batch row of the final output tile. */
void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector);

void MINA_interrupt_handler(void);

/* Blocking, single caller. Relies on the chess program triggering an IRQ
 * after writing its result. Returns signed centipawns for the side to move. */
int MINA_get_score(const struct chessboard *board);

#endif
