#include "alpha_beta.h"

#include <stdio.h>
#include <stdlib.h>

static void check(bool condition, const char *message) {
  if (!condition) {
    fprintf(stderr, "FAIL %s\n", message);
    exit(EXIT_FAILURE);
  }
}

static struct chessboard starting_position(void) {
  static const uint8_t back_rank[] = {
      CHESS_ROOK, CHESS_KNIGHT, CHESS_BISHOP, CHESS_QUEEN,
      CHESS_KING, CHESS_BISHOP, CHESS_KNIGHT, CHESS_ROOK,
  };
  struct chessboard board = {
      .flags = CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
               CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE,
  };
  for (unsigned file = 0; file < 8; ++file) {
    chessboard_set_piece(&board, 0, file, back_rank[file]);
    chessboard_set_piece(&board, 1, file, CHESS_PAWN);
    chessboard_set_piece(&board, 6, file, CHESS_PAWN | CHESS_BLACK);
    chessboard_set_piece(&board, 7, file, back_rank[file] | CHESS_BLACK);
  }
  return board;
}

/* Count legal move sequences independently of search and scoring. */
static unsigned perft(const struct chessboard *board, unsigned depth) {
  if (depth == 0)
    return 1;

  unsigned count = 0;
  for (int rank = 0; rank < 8; ++rank) {
    for (int file = 0; file < 8; ++file) {
      struct chess_move move = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
      for (;;) {
        move = get_new_move(board, rank, file, move.rank, move.file,
                            move.promotion);
        if (move.rank < 0)
          break;

        struct chessboard child;
        if (chessboard_try_generated_move(board, rank, file, move, &child))
          count += perft(&child, depth - 1);
      }
    }
  }
  return count;
}

static void check_move_counts(const struct chessboard *board) {
  static const unsigned expected[] = {20, 400, 8902};
  for (unsigned depth = 1; depth <= 3; ++depth) {
    const unsigned count = perft(board, depth);
    printf("perft(%u) = %u (expected %u)\n", depth, count, expected[depth - 1]);
    check(count == expected[depth - 1], "starting position move count");
  }
}

static struct chess_move find_generated_move(const struct chessboard *board,
                                             alpha_beta_move requested) {
  struct chess_move move = {(int8_t)requested.from_rank,
                            (int8_t)requested.from_file, CHESS_EMPTY};
  do {
    move = get_new_move(board, requested.from_rank, requested.from_file,
                        move.rank, move.file, move.promotion);
    check(move.rank >= 0,
          "requested move appears in the pseudo-legal generator");
  } while (move.rank != requested.to.rank || move.file != requested.to.file ||
           move.promotion != requested.to.promotion);
  return move;
}

static void check_pseudo_legal_only(const struct chessboard *board, int rank,
                                    int file, int to_rank, int to_file) {
  const alpha_beta_move requested = {
      rank, file, {(int8_t)to_rank, (int8_t)to_file, CHESS_EMPTY}};
  const struct chess_move move = find_generated_move(board, requested);
  check(!chessboard_try_generated_move(board, rank, file, move, NULL),
        "king safety filters the pseudo-legal move");
}

static void play_move(struct chessboard *board, alpha_beta_move requested) {
  const struct chess_move move = find_generated_move(board, requested);
  check(chessboard_try_generated_move(board, requested.from_rank,
                                      requested.from_file, move, board),
        "move is legal in the current position");
}

static void check_king_safety(void) {
  /* White e1/h1 castle crosses f1, which Black's f8 rook attacks. */
  struct chessboard castle = {.flags = CHESS_CASTLE_WHITE_KINGSIDE};
  chessboard_set_piece(&castle, 0, 4, CHESS_KING);
  chessboard_set_piece(&castle, 0, 7, CHESS_ROOK);
  chessboard_set_piece(&castle, 7, 0, CHESS_KING | CHESS_BLACK);
  chessboard_set_piece(&castle, 7, 5, CHESS_ROOK | CHESS_BLACK);
  check_pseudo_legal_only(&castle, 0, 4, 0, 6);

  /* After g5xf6 en passant, Black's a5 rook would attack White's h5 king. */
  struct chessboard ep = {.ep = CHESS_EN_PASSANT_BASE + 5u};
  chessboard_set_piece(&ep, 4, 0, CHESS_ROOK | CHESS_BLACK);
  chessboard_set_piece(&ep, 4, 5, CHESS_PAWN | CHESS_BLACK);
  chessboard_set_piece(&ep, 4, 6, CHESS_PAWN);
  chessboard_set_piece(&ep, 4, 7, CHESS_KING);
  chessboard_set_piece(&ep, 7, 7, CHESS_KING | CHESS_BLACK);
  check_pseudo_legal_only(&ep, 4, 6, 5, 5);
  puts("King safety passed (castling and en passant)");
}

static alpha_beta_result first_completed_depth(void) {
  alpha_beta_result result;
  for (unsigned step = 0; step < 10000; ++step) {
    check(run_next_step() == ALPHA_BETA_RUNNING,
          "search reaches deeper depths");
    if (get_alpha_beta_result(&result))
      return result;
  }
  check(false, "first iteration completes within 10000 steps");
  return (alpha_beta_result){0};
}

static alpha_beta_result finish_search(void) {
  alpha_beta_status status = ALPHA_BETA_RUNNING;
  for (unsigned step = 0; step < 100000 && status == ALPHA_BETA_RUNNING; ++step)
    status = run_next_step();
  check(status == ALPHA_BETA_DONE, "search completes within 100000 steps");
  check(stack_empty(), "completed search releases its stack");
  alpha_beta_result result;
  check(get_alpha_beta_result(&result), "completed search publishes a result");
  return result;
}

static void check_opening_self_play(struct chessboard board) {
  puts("Engine self-play from the starting position");
  for (unsigned ply = 0; ply < 8; ++ply) {
    const bool black_to_move = (board.flags & CHESS_BLACK_TO_MOVE) != 0;
    check(start_alpha_beta(board, 3), "start search for the current position");
    const alpha_beta_result result = finish_search();
    check(result.has_move && result.depth == 3,
          "search returns a move at the requested depth");

    const alpha_beta_move move = result.move;
    play_move(&board, move);
    printf("%u%s %c%d%c%d (depth %d, score %d)\n", ply / 2 + 1,
           black_to_move ? "..." : ".", 'a' + move.from_file,
           move.from_rank + 1, 'a' + move.to.file, move.to.rank + 1,
           result.depth, result.score);
  }
}

static void check_scholars_mate(struct chessboard board) {
  static const alpha_beta_move opening[] = {
      {1, 4, {3, 4, CHESS_EMPTY}}, /* e2e4 */
      {6, 4, {4, 4, CHESS_EMPTY}}, /* e7e5 */
      {0, 5, {3, 2, CHESS_EMPTY}}, /* f1c4 */
      {7, 1, {5, 2, CHESS_EMPTY}}, /* b8c6 */
      {0, 3, {4, 7, CHESS_EMPTY}}, /* d1h5 */
      {7, 6, {5, 5, CHESS_EMPTY}}, /* g8f6 */
  };
  for (size_t ply = 0; ply < sizeof opening / sizeof opening[0]; ++ply)
    play_move(&board, opening[ply]);

  check(start_alpha_beta(board, 1), "start search after the opening replay");
  const alpha_beta_result result = finish_search();
  const alpha_beta_move move = result.move;
  check(result.has_move && move.from_rank == 4 && move.from_file == 7 &&
            move.to.rank == 6 && move.to.file == 5 && result.score == 29999,
        "search chooses Qxf7 with mate-in-one scoring");
  play_move(&board, move);
  check(chessboard_in_check(&board, CHESS_BLACK) && perft(&board, 1) == 0,
        "Qxf7 checkmates Black");
  puts("Scholar's Mate from the starting position");
  puts("1. e4 e5 2. Bc4 Nc6 3. Qh5 Nf6 4. Qxf7#");
}

static void check_mate_in_two(void) {
  /* Kf6 and Qa1 versus Kh8. One line is Qa7, Kg8, Qg7#. */
  struct chessboard board = {0};
  chessboard_set_piece(&board, 5, 5, CHESS_KING);
  chessboard_set_piece(&board, 0, 0, CHESS_QUEEN);
  chessboard_set_piece(&board, 7, 7, CHESS_KING | CHESS_BLACK);
  check(start_alpha_beta(board, 3), "start the mate-in-two search");

  const alpha_beta_result first = first_completed_depth();
  check(first.depth == 1 && first.score == 0 && first.has_move,
        "depth one publishes the neutral evaluation");
  check(run_next_step() == ALPHA_BETA_RUNNING,
        "search advances past depth one");
  alpha_beta_result paused;
  check(get_alpha_beta_result(&paused) && paused.depth == 1,
        "unfinished work leaves the completed result available");

  const alpha_beta_result result = finish_search();
  check(result.depth == 3 && result.score == 29997 && result.has_move,
        "depth three finds mate in two");
  const alpha_beta_move move = result.move;
  printf("Mate in two found at depth %d (%c%d%c%d, score %d)\n", result.depth,
         'a' + move.from_file, move.from_rank + 1, 'a' + move.to.file,
         move.to.rank + 1, result.score);
}

static void check_cancel_and_restart(struct chessboard start) {
  check(start_alpha_beta(start, 8), "start the pondering search");
  const alpha_beta_result first = first_completed_depth();
  check(first.depth == 1 && first.has_move, "pondering publishes depth one");
  check(run_next_step() == ALPHA_BETA_RUNNING, "advance the pondering search");
  cancel_alpha_beta();

  alpha_beta_result result;
  check(stack_empty() && run_next_step() == ALPHA_BETA_IDLE,
        "cancel releases pending search frames");
  check(get_alpha_beta_result(&result) && result.depth == first.depth,
        "cancel retains the last completed depth");

  /* Black is checkmated with Kh8 against Kf6 and Qg7. */
  struct chessboard mate = {.flags = CHESS_BLACK_TO_MOVE};
  chessboard_set_piece(&mate, 7, 7, CHESS_KING | CHESS_BLACK);
  chessboard_set_piece(&mate, 5, 5, CHESS_KING);
  chessboard_set_piece(&mate, 6, 6, CHESS_QUEEN);
  check(start_alpha_beta(mate, 3), "start on the replacement board");
  check(!get_alpha_beta_result(&result), "new root clears the old result");
  result = finish_search();
  check(result.score == -30000 && !result.has_move,
        "replacement board reports checkmate");
  puts("Cancel and restart passed");
}

int main(void) {
  const struct chessboard start = starting_position();
  check_opening_self_play(start);
  check_scholars_mate(start);
  check_move_counts(&start);
  check_king_safety();
  check_mate_in_two();
  check_cancel_and_restart(start);
  return EXIT_SUCCESS;
}
