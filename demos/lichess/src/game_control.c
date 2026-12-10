#include "game_control.h"

#include <limits.h>
#include <string.h>

#ifdef MINA_CHESS_LOGS
#include "uart.h"
#endif

enum { STABLE_DEPTHS = 4 };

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

typedef enum {
  SEARCH_CONTINUE,
  STOP_DEADLINE,
  STOP_STABLE_MOVE,
  STOP_DEPTH_FORECAST,
  STOP_SEARCH_DONE,
  STOP_SEARCH_ERROR,
} search_stop_reason;

static turn_search turn;
static uint32_t turn_budget_ms;
static ponder_phase pondering;
static struct chessboard ponder_board;
static chess_history played_positions;

static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }

#ifdef MINA_CHESS_LOGS
static int prediction_logged_depth;
static uint32_t prediction_started_ms;

/* Use this from the main loop. Each command/payload pair shares the buffered
 * UART stream with any future protocol messages. */
static void log_byte(char byte) {
  uart_putc((char)0xAAu);
  uart_putc(byte);
}

static void log_text(const char *text) {
  while (*text)
    log_byte(*text++);
}

static void log_uint(uint32_t value) {
  char digits[10];
  unsigned count = 0;
  do {
    digits[count++] = (char)('0' + value % 10u);
    value /= 10u;
  } while (value != 0);
  while (count != 0)
    log_byte(digits[--count]);
}

static void log_move(alpha_beta_move move) {
  static const char promotions[] = "  nbrq";
  log_byte((char)('a' + move.from_file));
  log_byte((char)('1' + move.from_rank));
  log_byte((char)('a' + move.to.file));
  log_byte((char)('1' + move.to.rank));
  if (move.to.promotion >= CHESS_KNIGHT && move.to.promotion <= CHESS_QUEEN)
    log_byte(promotions[move.to.promotion]);
}

static void log_result(alpha_beta_result result) {
  log_text(" depth=");
  log_uint((uint32_t)result.depth);
  log_text(" best=");
  if (result.has_move)
    log_move(result.move);
  else
    log_text("none");
  log_text(" score_cp=");
  if (result.depth == 0) {
    log_text("n/a");
  } else if (result.score < 0) {
    log_byte('-');
    log_uint(0u - (uint32_t)result.score);
  } else {
    log_uint((uint32_t)result.score);
  }
}

static void log_iteration(const char *stage, uint32_t elapsed_ms,
                          alpha_beta_result result) {
  log_text(stage);
  log_text(" iteration_ms=");
  log_uint(elapsed_ms);
  log_result(result);
  log_byte('\n');
}

/* Match the controller's 25% margin. Saturate huge estimates for display. */
static uint32_t log_next_depth_ms(void) {
  const uint32_t older = turn.iteration_ms[2];
  const uint32_t recent = turn.iteration_ms[0];
  const uint32_t growth = recent > older ? recent : older;
  const uint64_t cost = (uint64_t)turn.iteration_ms[1] * growth;
  const uint64_t divisor = (uint64_t)older * 4u;
  if (divisor == 0)
    return 0;
  const uint64_t whole = cost / divisor;
  if (whole >= UINT32_MAX / 5u)
    return UINT32_MAX;
  return (uint32_t)(whole * 5u +
                    ((cost % divisor) * 5u + divisor - 1u) / divisor);
}

static void log_turn_finished(search_stop_reason reason,
                              alpha_beta_result result,
                              uint3 *UART_TX_FIFO = (uint8_t)c;
                              2_t forecast_ms) {
  static const char *const reasons[] = {
      [STOP_DEADLINE] = "out_of_time",
      [STOP_STABLE_MOVE] = "stable_move",
      [STOP_DEPTH_FORECAST] = "next_depth_forecast",
      [STOP_SEARCH_DONE] = "search_complete",
      [STOP_SEARCH_ERROR] = "search_error",
  };
  log_text(result.has_move ? "play reason=" : "stop reason=");
  log_text(reasons[reason]);
  log_text(" elapsed_ms=");
  log_uint(time_moving);
  log_text(" budget_ms=");
  log_uint(turn_budget_ms);
  if (reason == STOP_DEPTH_FORECAST) {
    log_text(" predicted_next_ms=");
    log_uint(forecast_ms);
  }
  log_result(result);
  log_byte('\n');
}
#endif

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
      const bool hit = ponder_hit();
      if (!hit)
        reset_search();
      pondering = PONDER_IDLE;
      start_turn_clock(time, received_ms);
      my_move = true;
#ifdef MINA_CHESS_LOGS
      log_text(hit ? "ponder hit actual=" : "ponder miss actual=");
      log_move(accepted);
      log_text(" reused_depth=");
      log_uint((uint32_t)turn.best.depth);
      log_byte('\n');
#endif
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

static void finish_turn(search_stop_reason reason) {
#ifdef MINA_CHESS_LOGS
  const uint32_t forecast_ms =
      reason == STOP_DEPTH_FORECAST ? log_next_depth_ms() : 0u;
#else
  (void)reason;
#endif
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
    result.has_move = false;
    game_started = false;
  }
#ifdef MINA_CHESS_LOGS
  log_turn_finished(reason, result, forecast_ms);
#endif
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
#ifdef MINA_CHESS_LOGS
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
#endif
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

static search_stop_reason turn_stop_reason(void) {
  if (time_moving >= turn_budget_ms)
    return STOP_DEADLINE;
  if (turn.stable_depths >= STABLE_DEPTHS &&
      time_moving >= turn_budget_ms * 4u / 5u)
    return STOP_STABLE_MOVE;
  if (turn.iteration_pending &&
      !next_iteration_fits(turn_budget_ms - time_moving))
    return STOP_DEPTH_FORECAST;
  return SEARCH_CONTINUE;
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
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    record_iteration(result, now_ms);
#ifdef MINA_CHESS_LOGS
    now_ms = clock_ms();
#endif
  }

  return now_ms;
}

void act_on_my_time(void) {
  if (!game_started || !my_move)
    return;

  const uint32_t now_ms = clock_ms();
  time_moving = now_ms - last_update_gametime;
  search_stop_reason reason = turn_stop_reason();
  if (reason != SEARCH_CONTINUE) {
    finish_turn(reason);
    return;
  }

  if (turn.status == ALPHA_BETA_IDLE)
    start_reply_search(current_board, &played_positions);
  if (turn.status == ALPHA_BETA_RUNNING)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
  if (turn.status == ALPHA_BETA_DONE)
    reason = STOP_SEARCH_DONE;
  else if (turn.status != ALPHA_BETA_RUNNING)
    reason = STOP_SEARCH_ERROR;
  else
    reason = turn_stop_reason();
  if (reason != SEARCH_CONTINUE)
    finish_turn(reason);
}

void ponder(void) {
  if (!game_started || my_move || GAME_PONDER_PREDICTION_DEPTH == 0)
    return;

  switch (pondering) {
  case PONDER_IDLE:
#ifdef MINA_CHESS_LOGS
    prediction_logged_depth = 0;
    prediction_started_ms = clock_ms();
#endif
    pondering = start_alpha_beta_with_history(current_board,
                                              GAME_PONDER_PREDICTION_DEPTH,
                                              &played_positions)
                    ? PONDER_PREDICTING
                    : PONDER_STOPPED;
    return;

  case PONDER_PREDICTING: {
    const alpha_beta_status status = run_next_step();
    alpha_beta_result prediction;
#ifdef MINA_CHESS_LOGS
    if (get_alpha_beta_result(&prediction) &&
        prediction.depth > prediction_logged_depth) {
      prediction_logged_depth = prediction.depth;
      log_iteration("predict", clock_ms() - prediction_started_ms, prediction);
      prediction_started_ms = clock_ms();
    }
#endif
    if (status == ALPHA_BETA_RUNNING)
      return;

    pondering = PONDER_STOPPED;
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
        chessboard_try_generated_move(&current_board, prediction.move.from_rank,
                                      prediction.move.from_file,
                                      prediction.move.to, &ponder_board)) {
#ifdef MINA_CHESS_LOGS
      log_text("ponder assumed=");
      log_move(prediction.move);
      log_byte('\n');
#endif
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
