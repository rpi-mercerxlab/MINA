#include "alpha_beta.h"
#include "chess_board.h"

#include <stdlib.h>
#include <string.h>

#define MINA_SCORE

hash_map hm = {0};

static size_t hash_map_bucket(uint64_t hash) {
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
}

void hash_map_clear(hash_map *map) {
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
  map->next_slot = 0u;
  map->full = false;
}

static hash_map_slot hash_map_find(const hash_map *map, uint64_t hash) {
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
       slot != 0u; slot = map->next[slot - 1u]) {
    if (map->entries[slot - 1u].hash == hash)
      return slot;
  }
  return 0u;
}

bool hash_map_get(const hash_map *map, uint64_t hash, uint32_t *score) {
  const hash_map_slot slot = hash_map_find(map, hash);
  if (slot == 0u)
    return false;

  if (score != NULL)
    *score = map->entries[slot - 1u].score;
  return true;
}

void hash_map_put(hash_map *map, uint64_t hash, uint32_t score) {
  const hash_map_slot existing = hash_map_find(map, hash);
  if (existing != 0u) {
    map->entries[existing - 1u].score = score;
    return;
  }

  const size_t index = map->next_slot;
  const hash_map_slot slot = (hash_map_slot)(index + 1u);
  if (map->full) {
    /* After the ring fills, the slot being reused holds the oldest entry. */
    const size_t old_bucket = hash_map_bucket(map->entries[index].hash);
    hash_map_slot *link = &map->bucket_heads[old_bucket];
    while (*link != slot)
      link = &map->next[*link - 1u];
    *link = map->next[index];
  }

  hash_map_slot *head = &map->bucket_heads[hash_map_bucket(hash)];
  map->entries[index] = (hash_map_entry){.hash = hash, .score = score};
  map->next[index] = *head;
  *head = slot;
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
  map->full = map->full || map->next_slot == 0u;
}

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

enum {
  SEARCH_INFINITY = 32767,
  MATE_SCORE = 30000,
  MAX_MATE_PLY = 1000,
  REPETITION_SCORE = -1
};

static struct {
  alpha_beta_status status;
  int max_depth;
  int iteration_depth;
  alpha_beta_result result;
  bool has_result;
  chess_history history;
} search;

void chess_history_record(chess_history *history,
                          const struct chessboard *before, alpha_beta_move move,
                          const struct chessboard *after) {
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
                                      move.to, after)) {
    history->count = 0;
    history->next = 0;
    return;
  }
  history->keys[history->next] = chessboard_repetition_key(before);
  if (++history->next == CHESS_HISTORY_CAPACITY)
    history->next = 0;
  if (history->count < CHESS_HISTORY_CAPACITY)
    ++history->count;
}

unsigned chess_history_occurrences(const chess_history *history, uint64_t key) {
  unsigned matches = 0;
  for (unsigned i = 0; i < history->count; ++i)
    if (history->keys[i] == key)
      ++matches;
  return matches;
}

static bool is_threefold(uint64_t key) {
  unsigned matches = 0;
  for (move_node_stack_wrapper *frame = movestack.top; frame;
       frame = frame->next) {
    const move_node *node = frame->mn;
    if (node->repetition_key == key && ++matches == 2)
      return true;
    if (node->irreversible)
      return false;
  }

  return matches + chess_history_occurrences(&search.history, key) >= 2;
}

static move_node initial_node(struct chessboard cb, int depth, int alpha,
                              int beta, uint64_t key) {
  return (move_node){
      .cb = cb,
      .depth = depth,
      .alpha = alpha,
      .beta = beta,
      .best_score = -SEARCH_INFINITY,
      .repetition_key = key,
  };
}

static bool push_frame(struct chessboard cb, int depth, int alpha, int beta,
                       bool irreversible) {
  move_node *node = malloc(sizeof *node);
  if (node == NULL)
    return false;

  const uint64_t key = chessboard_repetition_key(&cb);
  *node = initial_node(cb, depth, alpha, beta, key);
  node->irreversible = irreversible;
  node->repeated_threefold =
      !irreversible && !stack_empty() && is_threefold(key);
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
  return start_alpha_beta_with_history(cb, max_depth, NULL);
}

bool start_alpha_beta_with_history(struct chessboard cb, int max_depth,
                                   const chess_history *history) {
  if (max_depth < 0)
    return false;

  cancel_alpha_beta();
  if (!stack_empty())
    return false;

  search.has_result = false;
  if (history)
    search.history = *history;
  else
    search.history.count = 0;
  search.max_depth = max_depth;
  search.iteration_depth = max_depth == 0 ? 0 : 1;
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
                  false)) {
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
static int (*host_position_score)(const struct chessboard *);

void set_host_evaluator(int (*evaluate)(const struct chessboard *)) {
  host_position_score = evaluate;
  hash_map_clear(&hm);
}
#endif

static int get_score(const move_node *node) {
  const struct chessboard *cb = &node->cb;
  const uint64_t hash =
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
  uint32_t cached_score;
  if (hash_map_get(&hm, hash, &cached_score)) {
    int32_t score;
    /* Preserve signed score bits through the map's uint32_t interface. */
    memcpy(&score, &cached_score, sizeof score);
    return score;
  }

#ifdef CHESS_HOST_EVAL
  if (host_position_score != NULL) {
    const int32_t score = host_position_score(cb);
    memcpy(&cached_score, &score, sizeof cached_score);
    hash_map_put(&hm, hash, cached_score);
    return score;
  }
#endif

#ifdef MINA_SCORE

  int32_t score = MINA_get_score(cb);
  memcpy(&cached_score, &score, sizeof cached_score);
  hash_map_put(&hm, hash, cached_score);
  return score;

#endif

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
                           SEARCH_INFINITY, node->repetition_key);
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
  if (node->repeated_threefold) {
    /* Score the draw one centipawn below equality from the root side's view. */
    const int ply = search.iteration_depth - node->depth;
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
  }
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
    return finish_frame(get_score(node));

  const bool irreversible = chessboard_move_is_irreversible(
      &node->cb, from_rank, from_file, node->cm, &child);
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
                  irreversible)) {
    cancel_alpha_beta();
    search.status = ALPHA_BETA_ERROR;
  }
  return search.status;
}
