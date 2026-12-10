#ifndef GAME_CONTROL_H
#define GAME_CONTROL_H

#include <stdbool.h>
#include <stdint.h>

#include "alpha_beta.h"
#include "drivers.h"

#define MAX_THINK_TIME 25000u  // 25 seconds
#define SUBMISSION_MARGIN 250u // Time left for submitting the move.
#define RESERVE_TIME 2000u     // Preserve the last two seconds on the clock.

#ifndef GAME_MAX_SEARCH_DEPTH
#define GAME_MAX_SEARCH_DEPTH 32
#endif

/* Depth in plies for predicting the opponent's move. Zero disables pondering.
 */
#ifndef GAME_PONDER_PREDICTION_DEPTH
#define GAME_PONDER_PREDICTION_DEPTH 2
#endif

typedef struct {
  int piece_rank_from;
  int piece_file_from;
  int piece_rank_to;
  int piece_file_to;
} opponent_move;

extern struct chessboard current_board;
extern opponent_move last_move; // Last accepted opponent move.

extern bool my_move;
extern int gametime;                  // Our clock in ms at the last update.
extern uint32_t last_update_gametime; // Local timer in ms at that update.
extern bool game_started;
extern int num_moves;        // Accepted opponent moves.
extern uint32_t time_moving; // Elapsed ms on our current or last turn.
extern bool move_ready;

/* Read move_to_play.move when move_ready is set. The move has already been
 * applied to current_board. Depth zero means a legal fallback with no score.
 * The caller may clear move_ready after consuming the move. */
extern alpha_beta_result move_to_play;

/* time/time_seconds are our remaining clock in seconds.
 * Coordinates are zero-based. Use CHESS_EMPTY for no promotion. */
void update_game_state(opponent_move om, int time, uint8_t promotion);
void start_game(bool white, int time_seconds);

void control_loop(void);
void act_on_my_time(void);
/* Advance the speculative search by at most one step on the opponent's turn. */
void ponder(void);

/* Total allowance measured from the start of our turn, in milliseconds. */
uint32_t estimate_max_think_time(void);

#endif
