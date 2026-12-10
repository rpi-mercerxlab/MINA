#include "game_control.h"

#include <limits.h>
#include <string.h>

enum { STABLE_DEPTHS = 5 };

struct chessboard current_board;
opponent_move last_move;
bool my_move;
int gametime;
uint32_t last_update_gametime;
bool game_started;
int num_moves;
uint32_t time_moving;
bool move_ready;
alpha_beta_result move_to_play;

typedef struct {
  alpha_beta_result best;
  alpha_beta_status status;
  uint32_t iteration_started_ms;
  uint32_t iteration_ms[3]; // Newest first.
  unsigned stable_depths;
  bool iteration_pending;
} turn_search;

typedef enum {
  PONDER_IDLE,
  PONDER_PREDICTING,
  PONDER_REPLY,
  PONDER_STOPPED
} ponder_phase;

static turn_search turn;
static uint32_t turn_budget_ms;
static ponder_phase pondering;
static struct chessboard ponder_board;
static chess_history played_positions;

static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }

static void reset_search(void) {
  cancel_alpha_beta();
  turn = (turn_search){0};
}

static void start_turn_clock(int time_seconds, uint32_t now_ms) {
  if (time_seconds <= 0)
    gametime = 0;
  else
    gametime = time_seconds > INT_MAX / 1000 ? INT_MAX : time_seconds * 1000;

  last_update_gametime = now_ms;
  time_moving = 0;
  move_ready = false;
  move_to_play = (alpha_beta_result){0};
  turn_budget_ms = estimate_max_think_time();
}

static bool same_destination(struct chess_move a, struct chess_move b) {
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
}

static bool same_move(alpha_beta_move a, alpha_beta_move b) {
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
         same_destination(a.to, b.to);
}

static bool ponder_hit(void) {
  return pondering == PONDER_REPLY &&
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
         current_board.flags == ponder_board.flags &&
         current_board.ep == ponder_board.ep &&
         memcmp(current_board.squares, ponder_board.squares,
                sizeof current_board.squares) == 0;
}

void update_game_state(opponent_move om, int time, uint8_t promotion) {
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
      (unsigned)om.piece_file_from >= 8u)
    return;

  const uint32_t received_ms = clock_ms();
  const int rank = om.piece_rank_from;
  const int file = om.piece_file_from;
  const struct chess_move wanted = {
      .rank = (int8_t)om.piece_rank_to,
      .file = (int8_t)om.piece_file_to,
      .promotion = promotion & CHESS_TYPE_MASK,
  };
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
  do {
    struct chessboard next;
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
                             candidate.file, candidate.promotion);
    if (same_destination(candidate, wanted) &&
        chessboard_try_generated_move(&current_board, rank, file, candidate,
                                      &next)) {
      const alpha_beta_move accepted = {
          .from_rank = rank,
          .from_file = file,
          .to = candidate,
      };
      chess_history_record(&played_positions, &current_board, accepted, &next);
      current_board = next;
      last_move = om;
      ++num_moves;
      if (!ponder_hit())
        reset_search();
      pondering = PONDER_IDLE;
      start_turn_clock(time, received_ms);
      my_move = true;
      return;
    }
  } while (candidate.rank >= 0);
}

void start_game(bool white, int time_seconds) {
  static const uint8_t back_rank[8] = {
      CHESS_ROOK, CHESS_KNIGHT, CHESS_BISHOP, CHESS_QUEEN,
      CHESS_KING, CHESS_BISHOP, CHESS_KNIGHT, CHESS_ROOK,
  };
  const uint32_t started_ms = clock_ms();
  struct chessboard board = {
      .flags = CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
               CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE,
  };

  for (unsigned file = 0; file < 8; ++file) {
    chessboard_set_piece(&board, 0, file, back_rank[file] | CHESS_WHITE);
    chessboard_set_piece(&board, 1, file, CHESS_PAWN | CHESS_WHITE);
    chessboard_set_piece(&board, 6, file, CHESS_PAWN | CHESS_BLACK);
    chessboard_set_piece(&board, 7, file, back_rank[file] | CHESS_BLACK);
  }

  current_board = board;
  last_move = (opponent_move){0};
  num_moves = 0;
  played_positions.count = 0;
  played_positions.next = 0;
  reset_search();
  pondering = PONDER_IDLE;
  start_turn_clock(time_seconds, started_ms);
  my_move = white;
  game_started = true;
}

void control_loop(void) {
  if (!game_started)
    return;

  if (my_move)
    act_on_my_time();
  else
    ponder();
}

static bool find_fallback_move(alpha_beta_move *move) {
  bool has_fallback = false;
  for (int square = 0; square < 64; ++square) {
    const int rank = square / 8;
    const int file = square % 8;
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    do {
      struct chessboard next;
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
                               candidate.file, candidate.promotion);
      if (candidate.rank < 0)
        break;
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
                                        &next)) {
        const alpha_beta_move legal = {
            .from_rank = rank,
            .from_file = file,
            .to = candidate,
        };
        if (!has_fallback) {
          *move = legal;
          has_fallback = true;
        }
        if (chessboard_move_is_irreversible(&current_board, rank, file,
                                            candidate, &next) ||
            chess_history_occurrences(&played_positions,
                                      chessboard_repetition_key(&next)) < 2) {
          *move = legal;
          return true;
        }
      }
    } while (true);
  }
  return has_fallback;
}

static void finish_turn(void) {
  alpha_beta_result result = turn.best;
  reset_search();
  if (result.depth == 0)
    result.has_move = find_fallback_move(&result.move);

  const alpha_beta_move move = result.move;
  struct chessboard next;
  my_move = false;
  if (result.has_move &&
      chessboard_try_generated_move(&current_board, move.from_rank,
                                    move.from_file, move.to, &next)) {
    chess_history_record(&played_positions, &current_board, move, &next);
    current_board = next;
    move_to_play = result;
    move_ready = true;
  } else {
    game_started = false;
  }
}

static void record_iteration(alpha_beta_result result, uint32_t now_ms) {
  const bool stable = turn.best.has_move && result.has_move &&
                      same_move(turn.best.move, result.move);
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
  turn.best = result;
  turn.iteration_ms[2] = turn.iteration_ms[1];
  turn.iteration_ms[1] = turn.iteration_ms[0];
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
  turn.iteration_pending = true;
}

static bool next_iteration_fits(uint32_t remaining_ms) {
  const uint32_t recent = turn.iteration_ms[0];
  const uint32_t previous = turn.iteration_ms[1];
  const uint32_t older = turn.iteration_ms[2];
  if (older == 0 || previous == 0 || recent == 0)
    return true;

  /* Predict depth d+1 from the last depth of the same parity (d-1),
   * using the growth from d-2 to d and allowing 25% extra time. */
  const uint32_t growth = recent > older ? recent : older;
  return (uint64_t)previous * growth <=
         (uint64_t)remaining_ms * older * 4u / 5u;
}

static bool should_stop(void) {
  if (time_moving >= turn_budget_ms)
    return true;
  if (turn.stable_depths >= STABLE_DEPTHS &&
      time_moving >= turn_budget_ms * 4u / 5u)
    return true;
  return turn.iteration_pending &&
         !next_iteration_fits(turn_budget_ms - time_moving);
}

static void start_reply_search(struct chessboard board,
                               const chess_history *history) {
  const bool started =
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
  turn.iteration_pending = started;
}

static uint32_t advance_reply_search(uint32_t now_ms) {
  if (turn.iteration_pending) {
    turn.iteration_started_ms = now_ms;
    turn.iteration_pending = false;
  }

  turn.status = run_next_step();
  now_ms = clock_ms();

  alpha_beta_result result;
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
      get_alpha_beta_result(&result) && result.depth > turn.best.depth)
    record_iteration(result, now_ms);

  return now_ms;
}

void act_on_my_time(void) {
  if (!game_started || !my_move)
    return;

  const uint32_t now_ms = clock_ms();
  time_moving = now_ms - last_update_gametime;
  if (should_stop()) {
    finish_turn();
    return;
  }

  if (turn.status == ALPHA_BETA_IDLE)
    start_reply_search(current_board, &played_positions);
  if (turn.status == ALPHA_BETA_RUNNING)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
  if (turn.status != ALPHA_BETA_RUNNING || should_stop())
    finish_turn();
}

void ponder(void) {
  if (!game_started || my_move || GAME_PONDER_PREDICTION_DEPTH == 0)
    return;

  switch (pondering) {
  case PONDER_IDLE:
    pondering = start_alpha_beta_with_history(current_board,
                                              GAME_PONDER_PREDICTION_DEPTH,
                                              &played_positions)
                    ? PONDER_PREDICTING
                    : PONDER_STOPPED;
    return;

  case PONDER_PREDICTING: {
    if (run_next_step() == ALPHA_BETA_RUNNING)
      return;

    pondering = PONDER_STOPPED;
    alpha_beta_result prediction;
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
        chessboard_try_generated_move(&current_board, prediction.move.from_rank,
                                      prediction.move.from_file,
                                      prediction.move.to, &ponder_board)) {
      chess_history predicted_positions = played_positions;
      chess_history_record(&predicted_positions, &current_board,
                           prediction.move, &ponder_board);
      start_reply_search(ponder_board, &predicted_positions);
      if (turn.status == ALPHA_BETA_RUNNING)
        pondering = PONDER_REPLY;
    }
    return;
  }

  case PONDER_REPLY:
    if (turn.status == ALPHA_BETA_RUNNING)
      advance_reply_search(clock_ms());
    return;

  case PONDER_STOPPED:
    return;
  }
}

uint32_t estimate_max_think_time(void) {
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
  const uint32_t reserved = RESERVE_TIME + SUBMISSION_MARGIN;
  if (clock_remaining <= reserved)
    return 0;

  const uint32_t usable_time = clock_remaining - reserved;
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
}
