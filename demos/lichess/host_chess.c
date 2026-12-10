/* Build the real controller here so the host can read its search status. */
#define _POSIX_C_SOURCE 200809L

#include <time.h>

#include "game_control.c"

uint64_t read_time(void) {
  struct timespec now;
  clock_gettime(CLOCK_MONOTONIC, &now);
  return (uint64_t)now.tv_sec * 1000u + (uint64_t)now.tv_nsec / 1000000u;
}

static int material_score(const struct chessboard *board) {
  static const int value[7] = {0, 100, 320, 330, 500, 900, 0};
  int white_score = 0;
  for (unsigned byte = 0; byte < sizeof board->squares; ++byte) {
    const uint8_t packed = board->squares[byte];
    const uint8_t first = packed & CHESS_PIECE_MASK;
    const uint8_t second = packed >> 4;
    const int first_value = value[first & CHESS_TYPE_MASK];
    const int second_value = value[second & CHESS_TYPE_MASK];
    white_score += (first & CHESS_BLACK) ? -first_value : first_value;
    white_score += (second & CHESS_BLACK) ? -second_value : second_value;
  }
  return (board->flags & CHESS_BLACK_TO_MOVE) ? -white_score : white_score;
}

void host_use_material_evaluator(void) { set_host_evaluator(material_score); }

int host_play_opponent(int from_rank, int from_file, int to_rank, int to_file,
                       uint8_t promotion, int clock_seconds) {
  const int previous_moves = num_moves;
  const opponent_move move = {from_rank, from_file, to_rank, to_file};
  update_game_state(move, clock_seconds, promotion);
  if (num_moves == previous_moves)
    return 0;
  return turn.status == ALPHA_BETA_IDLE ? 1 : 2;
}

void host_stop(void) {
  cancel_alpha_beta();
  game_started = false;
  move_ready = false;
}

enum host_activity {
  HOST_IDLE,
  HOST_SEARCHING,
  HOST_PREDICTING,
  HOST_PONDERING,
  HOST_PONDER_READY
};

int host_activity(void) {
  if (!game_started)
    return HOST_IDLE;
  if (my_move)
    return HOST_SEARCHING;
  if (GAME_PONDER_PREDICTION_DEPTH == 0)
    return HOST_IDLE;
  if (pondering == PONDER_IDLE || pondering == PONDER_PREDICTING)
    return HOST_PREDICTING;
  if (pondering == PONDER_REPLY) {
    if (turn.status == ALPHA_BETA_RUNNING)
      return HOST_PONDERING;
    if (turn.best.has_move)
      return HOST_PONDER_READY;
  }
  return HOST_IDLE;
}

int host_completed_depth(void) { return turn.best.depth; }

bool host_pump(uint32_t slice_ms, alpha_beta_result *result) {
  const uint64_t started = read_time();
  do {
    control_loop();
    if (move_ready) {
      *result = move_to_play;
      move_ready = false;
      return true;
    }
    const int activity = host_activity();
    if (activity == HOST_IDLE || activity == HOST_PONDER_READY)
      return false;
  } while (read_time() - started < slice_ms);
  return false;
}
