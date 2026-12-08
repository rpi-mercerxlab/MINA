#ifndef ALPHA_BETA_H
#define ALPHA_BETA_H

#include <stdbool.h>

#include "chess_board.h"

typedef struct {
  int from_rank;
  int from_file;
  struct chess_move to;
} alpha_beta_move;

typedef struct {
  alpha_beta_move move;
  int score; /* From the root side's perspective. */
  int depth; /* Completed depth in plies. */
  bool has_move;
} alpha_beta_result;

typedef enum {
  ALPHA_BETA_IDLE,
  ALPHA_BETA_RUNNING,
  ALPHA_BETA_DONE,
  ALPHA_BETA_ERROR
} alpha_beta_status;

typedef struct move_node {
  struct chessboard cb;
  struct chess_move cm; /* Last pseudo-legal destination at source_square. */
  unsigned source_square;
  int depth; /* Remaining plies. */
  int alpha;
  int beta;
  int best_score;
  alpha_beta_move best_move;
  bool has_move;
} move_node;

typedef struct move_node_stack_wrapper {
  move_node *mn;
  struct move_node_stack_wrapper *next;
} move_node_stack_wrapper;

typedef struct move_stack {
  int stack_size;
  move_node_stack_wrapper *top;
} move_stack;

extern move_stack movestack;

/* The search owns movestack while it is running.
 * For standalone stack use, callers keep new_move alive until it is popped.
 * Returns false for a null node or an allocation failure. */
bool push_move(move_node *new_move);

/* Returns the top node, or NULL if the stack is empty. */
move_node *pop_move(void);

bool stack_empty(void);

/* Start a new search on a copy of cb, replacing any active search.
 * Searches depths 1 through max_depth, or just evaluates at depth zero. */
bool start_alpha_beta(struct chessboard cb, int max_depth);

/* Consider at most one pseudo-legal move or finish one frame. */
alpha_beta_status run_next_step(void);

/* Discard the active iteration and keep the last completed result. */
void cancel_alpha_beta(void);

/* Copy the last completed iteration. Returns false before one finishes. */
bool get_alpha_beta_result(alpha_beta_result *result);

#endif
