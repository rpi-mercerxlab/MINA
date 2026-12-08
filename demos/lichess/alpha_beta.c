#include "alpha_beta.h"

#include <stdlib.h>

move_stack movestack = {0};

bool push_move(move_node *new_move) {
  if (new_move == NULL) {
    return false;
  }

  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
  if (wrapper == NULL) {
    return false;
  }

  wrapper->mn = new_move;
  wrapper->next = movestack.top;
  movestack.top = wrapper;
  ++movestack.stack_size;
  return true;
}

move_node *pop_move(void) {
  move_node_stack_wrapper *wrapper = movestack.top;
  if (wrapper == NULL) {
    return NULL;
  }

  move_node *node = wrapper->mn;
  movestack.top = wrapper->next;
  --movestack.stack_size;
  free(wrapper);
  return node;
}

bool stack_empty(void) { return movestack.top == NULL; }

enum { SEARCH_INFINITY = 32767, MATE_SCORE = 30000, MAX_MATE_PLY = 1000 };

static struct {
  alpha_beta_status status;
  int max_depth;
  int iteration_depth;
  alpha_beta_result result;
  bool has_result;
} search;

static move_node initial_node(struct chessboard cb, int depth, int alpha,
                              int beta) {
  return (move_node){
      .cb = cb,
      .depth = depth,
      .alpha = alpha,
      .beta = beta,
      .best_score = -SEARCH_INFINITY,
  };
}

static bool push_frame(struct chessboard cb, int depth, int alpha, int beta) {
  move_node *node = malloc(sizeof *node);
  if (node == NULL)
    return false;

  *node = initial_node(cb, depth, alpha, beta);
  if (push_move(node))
    return true;

  free(node);
  return false;
}

void cancel_alpha_beta(void) {
  if (search.status == ALPHA_BETA_RUNNING) {
    while (!stack_empty())
      free(pop_move());
  }
  search.status = ALPHA_BETA_IDLE;
}

bool start_alpha_beta(struct chessboard cb, int max_depth) {
  if (max_depth < 0)
    return false;

  cancel_alpha_beta();
  if (!stack_empty())
    return false;

  search.has_result = false;
  search.max_depth = max_depth;
  search.iteration_depth = max_depth == 0 ? 0 : 1;
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY,
                  SEARCH_INFINITY)) {
    search.status = ALPHA_BETA_ERROR;
    return false;
  }
  search.status = ALPHA_BETA_RUNNING;
  return true;
}

bool get_alpha_beta_result(alpha_beta_result *result) {
  if (!search.has_result || result == NULL)
    return false;
  *result = search.result;
  return true;
}

static bool next_candidate(move_node *node) {
  while (node->source_square < 64) {
    const int rank = (int)(node->source_square / 8);
    const int file = (int)(node->source_square % 8);
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
                            node->cm.promotion);
    if (node->cm.rank >= 0)
      return true;

    ++node->source_square;
    node->cm =
        (struct chess_move){(int8_t)(node->source_square / 8),
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
  }
  return false;
}

#ifdef CHESS_HOST_EVAL
typedef int (*host_evaluator)(const struct chessboard *cb);
static host_evaluator evaluate_on_host;

void set_host_evaluator(host_evaluator evaluator) {
  evaluate_on_host = evaluator;
}
#endif

static int get_score(const struct chessboard *cb) {
#ifdef CHESS_HOST_EVAL
  if (evaluate_on_host != NULL)
    return evaluate_on_host(cb);
#endif
  /* TODO: Get the score from the NPU, relative to the side to move. */
  (void)cb;
  return 0;
}

static alpha_beta_status finish_frame(int score) {
  move_node *node = movestack.top->mn;
  if (movestack.top->next == NULL) {
    search.result = (alpha_beta_result){
        .move = node->best_move,
        .score = score,
        .depth = search.iteration_depth,
        .has_move = node->has_move,
    };
    search.has_result = true;

    if (search.iteration_depth == search.max_depth || !node->has_move) {
      free(pop_move());
      search.status = ALPHA_BETA_DONE;
    } else {
      ++search.iteration_depth;
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
                           SEARCH_INFINITY);
    }
    return search.status;
  }

  free(pop_move());
  move_node *parent = movestack.top->mn;
  const int parent_score = -score;
  /* The parent's cursor still identifies the move that led to this child. */
  if (!parent->has_move || parent_score > parent->best_score) {
    parent->has_move = true;
    parent->best_score = parent_score;
    parent->best_move = (alpha_beta_move){
        .from_rank = (int)(parent->source_square / 8),
        .from_file = (int)(parent->source_square % 8),
        .to = parent->cm,
    };
  }
  if (parent_score > parent->alpha)
    parent->alpha = parent_score;
  return search.status;
}

alpha_beta_status run_next_step(void) {
  if (search.status != ALPHA_BETA_RUNNING)
    return search.status;

  move_node *node = movestack.top->mn;
  if (node->alpha >= node->beta)
    return finish_frame(node->best_score);

  if (!next_candidate(node)) {
    if (node->has_move)
      return finish_frame(node->best_score);

    const unsigned color =
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
    if (!chessboard_in_check(&node->cb, color))
      return finish_frame(0); /* Stalemate. */

    const int ply = search.iteration_depth - node->depth;
    return finish_frame(-MATE_SCORE +
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
  }

  const int from_rank = (int)(node->source_square / 8);
  const int from_file = (int)(node->source_square % 8);
  struct chessboard child;
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
                                     &child))
    return search.status;

  if (node->depth == 0)
    return finish_frame(get_score(&node->cb));

  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha)) {
    cancel_alpha_beta();
    search.status = ALPHA_BETA_ERROR;
  }
  return search.status;
}
