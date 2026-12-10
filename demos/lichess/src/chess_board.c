#include "chess_board.h"

#include <stddef.h>

struct offset {
  int8_t rank;
  int8_t file;
};

static const struct offset ray_directions[] = {
    {1, 0},  {1, 1},   {0, 1},  {-1, 1}, /* N, NE, E, SE */
    {-1, 0}, {-1, -1}, {0, -1}, {1, -1}, /* S, SW, W, NW */
};

static const struct offset knight_steps[] = {
    {2, 1}, {1, 2}, {-1, 2}, {-2, 1}, {-2, -1}, {-1, -2}, {1, -2}, {2, -1},
};

static struct chess_move exhausted(void) {
  return (struct chess_move){-1, -1, CHESS_EMPTY};
}

static struct chess_move destination(int rank, int file, uint8_t promotion) {
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
}

static bool on_board(int rank, int file) {
  return (unsigned)rank < 8u && (unsigned)file < 8u;
}

static uint8_t piece_at(const struct chessboard *cb, int rank, int file) {
  return chessboard_get_piece(cb, (unsigned)rank, (unsigned)file);
}

static bool can_capture(uint8_t target, unsigned color) {
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
         (target & CHESS_TYPE_MASK) != CHESS_KING;
}

static bool can_land(uint8_t target, unsigned color) {
  return target == CHESS_EMPTY || can_capture(target, color);
}

static struct chess_move next_slider(const struct chessboard *cb, int rank,
                                     int file, int last_rank, int last_file,
                                     unsigned type, unsigned color) {
  const int stride = type == CHESS_QUEEN ? 1 : 2;
  int ray = type == CHESS_BISHOP ? 1 : 0;
  int base_rank = rank;
  int base_file = file;

  if (last_rank != rank || last_file != file) {
    const int dr = last_rank - rank;
    const int df = last_file - file;
    if (dr != 0 && df != 0 && dr != df && dr != -df)
      return exhausted();

    const int ray_rank = (dr > 0) - (dr < 0);
    const int ray_file = (df > 0) - (df < 0);
    for (; ray < 8; ray += stride) {
      if (ray_directions[ray].rank == ray_rank &&
          ray_directions[ray].file == ray_file)
        break;
    }
    if (ray >= 8)
      return exhausted();

    if (piece_at(cb, last_rank, last_file) == CHESS_EMPTY) {
      base_rank = last_rank;
      base_file = last_file;
    } else {
      ray += stride; /* A capture ended this ray. */
    }
  }

  for (; ray < 8; ray += stride) {
    const int to_rank = base_rank + ray_directions[ray].rank;
    const int to_file = base_file + ray_directions[ray].file;
    if (on_board(to_rank, to_file) &&
        can_land(piece_at(cb, to_rank, to_file), color))
      return destination(to_rank, to_file, CHESS_EMPTY);

    base_rank = rank;
    base_file = file;
  }
  return exhausted();
}

/* The caller checks king safety on all three king squares. */
static bool castle_path_clear(const struct chessboard *cb, int rank, int file,
                              unsigned color, bool kingside) {
  const bool black = color == CHESS_BLACK;
  const int home_rank = black ? 7 : 0;
  if (rank != home_rank || file != 4)
    return false;

  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
                                           : CHESS_CASTLE_WHITE_KINGSIDE)
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
                                           : CHESS_CASTLE_WHITE_QUEENSIDE);
  const int rook_file = kingside ? 7 : 0;
  if ((cb->flags & right) == 0u ||
      piece_at(cb, home_rank, rook_file) != (CHESS_ROOK | color))
    return false;

  const int step = kingside ? 1 : -1;
  for (int f = file + step; f != rook_file; f += step) {
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
      return false;
  }
  return true;
}

static struct chess_move next_knight_or_king(const struct chessboard *cb,
                                             int rank, int file, int last_rank,
                                             int last_file, unsigned type,
                                             unsigned color) {
  static const struct offset king[] = {
      {1, 0},  {1, 1},  {0, 1}, {-1, 1}, {-1, 0}, {-1, -1},
      {0, -1}, {1, -1}, {0, 2}, {0, -2}, /* Kingside, queenside castling. */
  };
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
  const unsigned count = type == CHESS_KING ? 10u : 8u;
  bool past_last = last_rank == rank && last_file == file;

  for (unsigned i = 0; i < count; ++i) {
    const int to_rank = rank + steps[i].rank;
    const int to_file = file + steps[i].file;
    if (!past_last) {
      past_last = to_rank == last_rank && to_file == last_file;
      continue;
    }
    if (!on_board(to_rank, to_file))
      continue;

    const bool available =
        i < 8u ? can_land(piece_at(cb, to_rank, to_file), color)
               : castle_path_clear(cb, rank, file, color, to_file > file);
    if (available)
      return destination(to_rank, to_file, CHESS_EMPTY);
  }
  return exhausted();
}

static struct chess_move next_pawn(const struct chessboard *cb, int rank,
                                   int file, int last_rank, int last_file,
                                   uint8_t last_promotion, unsigned color) {
  static const struct offset steps[] = {{1, 0}, {2, 0}, {1, -1}, {1, 1}};
  static const uint8_t promotions[] = {
      CHESS_QUEEN,
      CHESS_ROOK,
      CHESS_BISHOP,
      CHESS_KNIGHT,
  };
  const bool black = color == CHESS_BLACK;
  const int forward = black ? -1 : 1;
  const int home_rank = black ? 6 : 1;
  const int promotion_rank = black ? 0 : 7;
  const int en_passant_rank = black ? 3 : 4;
  bool past_last = last_rank == rank && last_file == file;

  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
    const struct offset step = steps[i];
    const int to_rank = rank + forward * step.rank;
    const int to_file = file + step.file;
    if (!past_last) {
      if (to_rank == last_rank && to_file == last_file) {
        past_last = true;
        if (to_rank == promotion_rank) {
          for (unsigned p = 1; p < sizeof promotions / sizeof promotions[0];
               ++p) {
            if (promotions[p - 1u] == last_promotion)
              return destination(to_rank, to_file, promotions[p]);
          }
        }
      }
      continue;
    }
    if (!on_board(to_rank, to_file))
      continue;

    const uint8_t target = piece_at(cb, to_rank, to_file);
    if (step.file == 0) {
      if (target != CHESS_EMPTY)
        continue;
      if (step.rank == 2 && (rank != home_rank ||
                             piece_at(cb, rank + forward, file) != CHESS_EMPTY))
        continue;
    } else if (!can_capture(target, color)) {
      const unsigned opponent = color ^ CHESS_BLACK;
      const bool en_passant =
          target == CHESS_EMPTY && rank == en_passant_rank &&
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
          piece_at(cb, rank, to_file) == (CHESS_PAWN | opponent);
      if (!en_passant)
        continue;
    }

    const uint8_t promotion =
        to_rank == promotion_rank ? promotions[0] : CHESS_EMPTY;
    return destination(to_rank, to_file, promotion);
  }
  return exhausted();
}

struct chess_move get_new_move(const struct chessboard *cb, int rank, int file,
                               int last_pos_r, int last_pos_f,
                               uint8_t last_promotion) {
  if (!on_board(rank, file) || !on_board(last_pos_r, last_pos_f))
    return exhausted();

  const unsigned color =
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
  const uint8_t piece = piece_at(cb, rank, file);
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
    return exhausted();

  const unsigned type = piece & CHESS_TYPE_MASK;
  switch (type) {
  case CHESS_ROOK:
  case CHESS_BISHOP:
  case CHESS_QUEEN:
    return next_slider(cb, rank, file, last_pos_r, last_pos_f, type, color);
  case CHESS_KNIGHT:
  case CHESS_KING:
    return next_knight_or_king(cb, rank, file, last_pos_r, last_pos_f, type,
                               color);
  case CHESS_PAWN:
    return next_pawn(cb, rank, file, last_pos_r, last_pos_f, last_promotion,
                     color);
  default:
    return exhausted();
  }
}

static bool square_attacked(const struct chessboard *cb, int rank, int file,
                            unsigned attacker) {
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
    const int pawn_file = file + file_offset;
    if (on_board(pawn_rank, pawn_file) &&
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
      return true;
  }

  for (unsigned i = 0; i < 8; ++i) {
    const int knight_rank = rank + knight_steps[i].rank;
    const int knight_file = file + knight_steps[i].file;
    if (on_board(knight_rank, knight_file) &&
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
      return true;
  }

  for (unsigned ray = 0; ray < 8; ++ray) {
    const struct offset direction = ray_directions[ray];
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
    int r = rank + direction.rank;
    int f = file + direction.file;
    unsigned distance = 1;
    for (; on_board(r, f);
         r += direction.rank, f += direction.file, ++distance) {
      const uint8_t piece = piece_at(cb, r, f);
      if (piece == CHESS_EMPTY)
        continue;
      if ((piece & CHESS_BLACK) == attacker) {
        const unsigned type = piece & CHESS_TYPE_MASK;
        if (type == slider || type == CHESS_QUEEN ||
            (type == CHESS_KING && distance == 1))
          return true;
      }
      break;
    }
  }
  return false;
}

bool chessboard_in_check(const struct chessboard *cb, unsigned color) {
  const unsigned king = CHESS_KING | color;
  for (int rank = 0; rank < 8; ++rank) {
    for (int file = 0; file < 8; ++file) {
      if (piece_at(cb, rank, file) == king)
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    }
  }
  return true; /* A board without the moving side's king is invalid. */
}

static uint8_t rook_castling_right(int rank, int file, unsigned color) {
  const bool black = color == CHESS_BLACK;
  if (rank != (black ? 7 : 0))
    return 0;
  if (file == 0)
    return black ? CHESS_CASTLE_BLACK_QUEENSIDE : CHESS_CASTLE_WHITE_QUEENSIDE;
  if (file == 7)
    return black ? CHESS_CASTLE_BLACK_KINGSIDE : CHESS_CASTLE_WHITE_KINGSIDE;
  return 0;
}

static void set_piece_at(struct chessboard *cb, int rank, int file,
                         uint8_t piece) {
  chessboard_set_piece(cb, (unsigned)rank, (unsigned)file, piece);
}

bool chessboard_try_generated_move(const struct chessboard *cb, int from_rank,
                                   int from_file, struct chess_move move,
                                   struct chessboard *next) {
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    return false;

  const unsigned color =
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
  const unsigned opponent = color ^ CHESS_BLACK;
  const uint8_t piece = piece_at(cb, from_rank, from_file);
  const uint8_t captured = piece_at(cb, move.rank, move.file);
  const unsigned type = piece & CHESS_TYPE_MASK;

  struct chessboard child = *cb;
  child.ep = 0;
  set_piece_at(&child, from_rank, from_file, CHESS_EMPTY);

  if (type == CHESS_KING) {
    const int file_change = move.file - from_file;
    if (file_change == 2 || file_change == -2) {
      const int transit_file = (from_file + move.file) / 2;
      const int rook_file = file_change > 0 ? 7 : 0;
      if (square_attacked(cb, from_rank, from_file, opponent) ||
          square_attacked(&child, from_rank, transit_file, opponent))
        return false;
      set_piece_at(&child, from_rank, rook_file, CHESS_EMPTY);
      set_piece_at(&child, from_rank, transit_file,
                   (uint8_t)(CHESS_ROOK | color));
    }
    const unsigned rights =
        color == CHESS_WHITE
            ? CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE
            : CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE;
    child.flags &= (uint8_t)~rights;
  } else if (type == CHESS_ROOK) {
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
  } else if (type == CHESS_PAWN) {
    const int rank_change = move.rank - from_rank;
    if (rank_change == 2 || rank_change == -2)
      child.ep = (uint8_t)(CHESS_EN_PASSANT_BASE + (unsigned)from_file);
    if (move.file != from_file && captured == CHESS_EMPTY)
      set_piece_at(&child, from_rank, move.file, CHESS_EMPTY);
  }

  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    child.flags &=
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);

  const uint8_t placed =
      move.promotion == CHESS_EMPTY ? piece : (uint8_t)(color | move.promotion);
  set_piece_at(&child, move.rank, move.file, placed);
  if (type == CHESS_KING
          ? square_attacked(&child, move.rank, move.file, opponent)
          : chessboard_in_check(&child, color))
    return false;

  child.flags ^= CHESS_BLACK_TO_MOVE;
  if (next != NULL)
    *next = child;
  return true;
}

bool chessboard_move_is_irreversible(const struct chessboard *before,
                                     int from_rank, int from_file,
                                     struct chess_move move,
                                     const struct chessboard *after) {
  const uint8_t castling = CHESS_CASTLE_WHITE_KINGSIDE |
                           CHESS_CASTLE_WHITE_QUEENSIDE |
                           CHESS_CASTLE_BLACK_KINGSIDE |
                           CHESS_CASTLE_BLACK_QUEENSIDE;
  return (piece_at(before, from_rank, from_file) & CHESS_TYPE_MASK) ==
             CHESS_PAWN ||
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
         ((before->flags ^ after->flags) & castling) != 0;
}

uint64_t chessboard_repetition_key(const struct chessboard *cb) {
  if (cb->ep == 0)
    return chessboard_hash(cb);

  const bool black = (cb->flags & CHESS_BLACK_TO_MOVE) != 0;
  const int rank = black ? 3 : 4;
  const int to_rank = black ? 2 : 5;
  const int to_file = (int)cb->ep - (int)CHESS_EN_PASSANT_BASE;
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
  for (int offset = -1; offset <= 1; offset += 2) {
    const int file = to_file + offset;
    if (!on_board(rank, file) || piece_at(cb, rank, file) != pawn)
      continue;
    struct chess_move candidate = destination(rank, file, CHESS_EMPTY);
    do {
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
                               candidate.promotion);
      if (candidate.rank == to_rank && candidate.file == to_file &&
          chessboard_try_generated_move(cb, rank, file, candidate, NULL))
        return chessboard_hash(cb);
    } while (candidate.rank >= 0);
  }

  struct chessboard canonical = *cb;
  canonical.ep = 0;
  return chessboard_hash(&canonical);
}

uint64_t chessboard_hash(const struct chessboard *cb) {
  const uint64_t prime = UINT64_C(0x100000001b3);
  uint64_t key = UINT64_C(0xcbf29ce484222325);

  /* FNV-1a over the 32 packed piece bytes and two position-state bytes. */
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    key = (key ^ cb->squares[i]) * prime;

  const unsigned position_flags =
      CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
      CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE |
      CHESS_BLACK_TO_MOVE;
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
  key = (key ^ (cb->flags & position_flags)) * prime;
  key = (key ^ ep) * prime;

  /* MurmurHash3's finalizer mixes bits before power-of-two table indexing. */
  key ^= key >> 33;
  key *= UINT64_C(0xff51afd7ed558ccd);
  key ^= key >> 33;
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
  return key ^ (key >> 33);
}
