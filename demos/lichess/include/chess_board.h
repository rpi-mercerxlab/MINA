#ifndef CHESS_BOARD_H
#define CHESS_BOARD_H

#include <stdbool.h>
#include <stdint.h>

#define CHESS_EMPTY 0u
#define CHESS_PAWN 1u
#define CHESS_KNIGHT 2u
#define CHESS_BISHOP 3u
#define CHESS_ROOK 4u
#define CHESS_QUEEN 5u
#define CHESS_KING 6u

#define CHESS_WHITE 0x00u
#define CHESS_BLACK 0x08u
#define CHESS_TYPE_MASK 0x07u
#define CHESS_PIECE_MASK 0x0Fu

#define CHESS_CASTLE_WHITE_KINGSIDE 0x01u
#define CHESS_CASTLE_WHITE_QUEENSIDE 0x02u
#define CHESS_CASTLE_BLACK_KINGSIDE 0x04u
#define CHESS_CASTLE_BLACK_QUEENSIDE 0x08u
#define CHESS_BLACK_TO_MOVE 0x10u

#define CHESS_EN_PASSANT_BASE 248u

struct chessboard {
  /* a1 = 0 through h8 = 63. Even squares use the low four bits. */
  uint8_t squares[32];
  uint8_t flags; /* Castling rights and turn. */
  uint8_t ep;    /* Zero, or CHESS_EN_PASSANT_BASE + file (a = 0). */
};

static inline uint8_t chessboard_get_piece(const struct chessboard *board,
                                           unsigned rank, unsigned file) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
}

static inline void chessboard_set_piece(struct chessboard *board, unsigned rank,
                                        unsigned file, uint8_t piece) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  unsigned mask = CHESS_PIECE_MASK << shift;
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
  uint8_t *packed = &board->squares[byte_index];
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
}

/* 64-bit position key for the pieces, turn, castling rights, and ep file. */
uint64_t chessboard_hash(const struct chessboard *cb);

/* Positions are equivalent for repetition if their legal en passant rights
 * match. A double pawn push with no legal capture leaves no such right. */
uint64_t chessboard_repetition_key(const struct chessboard *cb);

struct chess_move {
  int8_t rank;
  int8_t file;
  uint8_t promotion;
};

struct chess_move get_new_move(const struct chessboard *cb, int rank, int file,
                               int last_pos_r, int last_pos_f,
                               uint8_t last_promotion);

/* color is CHESS_WHITE or CHESS_BLACK. */
bool chessboard_in_check(const struct chessboard *cb, unsigned color);

/* Check a pseudo-legal destination from get_new_move() for king safety.
 * On success, write the resulting board to next if it is non-null. */
bool chessboard_try_generated_move(const struct chessboard *cb, int from_rank,
                                   int from_file, struct chess_move move,
                                   struct chessboard *next);

/* Both boards must be related by a legal move. Pawn moves, captures, and
 * changes to castling rights prevent any earlier position from recurring. */
bool chessboard_move_is_irreversible(const struct chessboard *before,
                                     int from_rank, int from_file,
                                     struct chess_move move,
                                     const struct chessboard *after);

#endif
