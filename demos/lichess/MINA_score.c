#include "MINA_score.h"

#include "drivers.h"

#include <stdbool.h>

enum {
  BOARD_SIZE = 8,
  PLANES_PER_SIDE = 6,
  PLANES_PER_SQUARE = 2 * PLANES_PER_SIDE,
  INPUT_VALUES = 784,
  TILE_LANES = 8,
  TILE_VECTORS = 8,
  LANES_PER_WORD = 4,
  WORDS_PER_VECTOR = TILE_LANES / LANES_PER_WORD,
  INPUT_TILES = INPUT_VALUES / TILE_LANES,
  CP_PER_UNIT = 10,
};

static volatile bool MINA_data_ready;
static uint32_t input_base;
static uint32_t output_vector_addr;

static void wait_halted(void) {
  while (!NPU_IS_HALTED()) {
  }
}

static void reset_halted(void) {
  NPU_RESET();
  NPU_HALT();
#ifdef NPU_RESET_BUSY
  while (NPU_RESET_BUSY()) {
  }
#endif
  wait_halted();
  NPU_CLEAR_IRQ();
}

void MINA_interrupt_handler(void) {
  NPU_HALT();
  NPU_CLEAR_IRQ();
  MINA_data_ready = true;
}

void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
  input_base = input_vector_base;
  output_vector_addr = output_vector;
  NPU_HALT();
  wait_halted();
  reset_halted();
  MINA_data_ready = false;
  reg_NPU_irq(MINA_interrupt_handler, 1);

  /* Clear unused batch rows once, as in the MNIST scratchpad layout. */
  volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const uint32_t first_word = input_base * WORDS_PER_VECTOR;
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    sp[first_word + i] = 0;
}

static void encode_board(const struct chessboard *board,
                         uint8_t input[INPUT_VALUES]) {
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
  const unsigned white_rights =
      CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE;
  const unsigned black_rights =
      CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE;

  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
      const unsigned piece = chessboard_get_piece(board, rank, file);
      const unsigned type = piece & CHESS_TYPE_MASK;
      if (type < CHESS_PAWN || type > CHESS_KING)
        continue;

      const bool black = (piece & CHESS_BLACK) != 0;
      unsigned plane = CHESS_KING - type;
      if (black != black_to_move)
        plane += PLANES_PER_SIDE;

      const unsigned rights = black ? black_rights : white_rights;
      const bool can_castle =
          type == CHESS_KING && (board->flags & rights) != 0;
      const unsigned index = (row * BOARD_SIZE + file) * PLANES_PER_SQUARE;
      input[index + plane] = can_castle ? 2u : 1u;
    }
  }
}

static void write_input(const uint8_t input[INPUT_VALUES]) {
  volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    const unsigned tile_offset = tile * TILE_LANES;
    for (unsigned word = 0; word < WORDS_PER_VECTOR; ++word) {
      uint32_t packed = 0;
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
        const unsigned index = tile_offset + word * LANES_PER_WORD + lane;
        packed |= (uint32_t)input[index] << (8u * lane);
      }
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    }
  }
}

int MINA_get_score(const struct chessboard *board) {
  uint8_t input[INPUT_VALUES] = {0};
  encode_board(board, input);

  NPU_HALT();
  wait_halted();
  write_input(input);

  MINA_data_ready = false;
  reset_halted();
  NPU_START();
  while (!MINA_data_ready) {
  }

  wait_halted();
  const volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
  return signed_score * CP_PER_UNIT;
}
