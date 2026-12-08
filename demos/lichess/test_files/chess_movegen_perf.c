#include "chess_board.h"

#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static struct chessboard starting_position(void) {
  static const uint8_t back_rank[8] = {CHESS_ROOK,   CHESS_KNIGHT, CHESS_BISHOP,
                                       CHESS_QUEEN,  CHESS_KING,   CHESS_BISHOP,
                                       CHESS_KNIGHT, CHESS_ROOK};
  struct chessboard board = {0};

  for (unsigned file = 0; file < 8u; ++file) {
    chessboard_set_piece(&board, 0, file, back_rank[file]);
    chessboard_set_piece(&board, 1, file, CHESS_PAWN);
    chessboard_set_piece(&board, 6, file, CHESS_PAWN | CHESS_BLACK);
    chessboard_set_piece(&board, 7, file, back_rank[file] | CHESS_BLACK);
  }
  board.flags = CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
                CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE;
  return board;
}

static struct chessboard open_slider_position(void) {
  struct chessboard board = {0};

  chessboard_set_piece(&board, 0, 0, CHESS_KING);                 /* a1 */
  chessboard_set_piece(&board, 0, 5, CHESS_QUEEN);                /* f1 */
  chessboard_set_piece(&board, 1, 2, CHESS_BISHOP);               /* c2 */
  chessboard_set_piece(&board, 1, 3, CHESS_PAWN);                 /* d2 */
  chessboard_set_piece(&board, 3, 3, CHESS_ROOK);                 /* d4 */
  chessboard_set_piece(&board, 3, 5, CHESS_PAWN);                 /* f4 */
  chessboard_set_piece(&board, 3, 1, CHESS_PAWN | CHESS_BLACK);   /* b4 */
  chessboard_set_piece(&board, 5, 3, CHESS_KNIGHT | CHESS_BLACK); /* d6 */
  chessboard_set_piece(&board, 7, 7, CHESS_KING | CHESS_BLACK);   /* h8 */
  return board;
}

static unsigned count_candidates(const struct chessboard *board) {
  unsigned count = 0;

  for (int rank = 0; rank < 8; ++rank) {
    for (int file = 0; file < 8; ++file) {
      struct chess_move move =
          get_new_move(board, rank, file, rank, file, CHESS_EMPTY);
      while (move.rank >= 0) {
        ++count;
        move = get_new_move(board, rank, file, move.rank, move.file,
                            move.promotion);
      }
    }
  }
  return count;
}

static int benchmark(const char *name, const struct chessboard *board,
                     unsigned expected, unsigned scans) {
  const unsigned count = count_candidates(board);
  if (count != expected) {
    fprintf(stderr, "%s yielded %u candidates, expected %u.\n", name, count,
            expected);
    return EXIT_FAILURE;
  }

  uint64_t total = 0;
  const clock_t start = clock();
  for (unsigned i = 0; i < scans; ++i)
    total += count_candidates(board);
  const clock_t end = clock();

  if (start == (clock_t)-1 || end == (clock_t)-1 || end <= start) {
    fprintf(stderr, "%s produced no usable CPU time measurement.\n", name);
    return EXIT_FAILURE;
  }

  const double seconds = ((double)end - (double)start) / CLOCKS_PER_SEC;
  printf("%-18s %10u %10u %10.6f %12.0f %14.0f\n", name, count, scans, seconds,
         scans / seconds, (double)total / seconds);
  return EXIT_SUCCESS;
}

static unsigned scan_count(int argc, char *argv[]) {
  if (argc == 1)
    return 100000u;
  if (argc != 2 || argv[1][0] < '0' || argv[1][0] > '9')
    return 0;

  char *end;
  errno = 0;
  const unsigned long scans = strtoul(argv[1], &end, 10);
  if (errno == ERANGE || *end != '\0' || scans == 0 || scans > UINT_MAX)
    return 0;
  return (unsigned)scans;
}

int main(int argc, char *argv[]) {
  const unsigned scans = scan_count(argc, argv);
  if (scans == 0) {
    fprintf(stderr, "Usage %s [positive scan count]\n", argv[0]);
    return EXIT_FAILURE;
  }

  const struct chessboard opening = starting_position();
  const struct chessboard sliders = open_slider_position();
  printf("%-18s %10s %10s %10s %12s %14s\n", "Position", "Moves/scan", "Scans",
         "CPU sec", "Scans/sec", "Moves/sec");
  if (benchmark("Starting position", &opening, 20u, scans) != EXIT_SUCCESS)
    return EXIT_FAILURE;
  return benchmark("Open sliders", &sliders, 35u, scans);
}
