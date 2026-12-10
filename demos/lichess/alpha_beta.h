#ifndef ALPHA_BETA_H
#define ALPHA_BETA_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "MINA_score.h"
#include "chess_board.h"

#ifndef ALPHA_BETA_HASH_MAP_CAPACITY
#define ALPHA_BETA_HASH_MAP_CAPACITY 1024u
#endif

#if ALPHA_BETA_HASH_MAP_CAPACITY == 0u ||                                      \
    (ALPHA_BETA_HASH_MAP_CAPACITY & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u)) != 0u
#error "ALPHA_BETA_HASH_MAP_CAPACITY must be a positive power of two"
#endif

typedef struct {
  uint64_t hash;
  uint32_t score;
} hash_map_entry;

#if ALPHA_BETA_HASH_MAP_CAPACITY <= UINT16_MAX
typedef uint16_t hash_map_slot;
#else
typedef size_t hash_map_slot;
#endif

typedef struct {
  hash_map_entry entries[ALPHA_BETA_HASH_MAP_CAPACITY];
  /* Bucket heads and links hold one-based entry slots, with zero as the end. */
  hash_map_slot bucket_heads[ALPHA_BETA_HASH_MAP_CAPACITY];
  hash_map_slot next[ALPHA_BETA_HASH_MAP_CAPACITY];
  hash_map_slot next_slot; /* Zero-based index of the next insertion. */
  bool full;
} hash_map;

/* Zero-initialize the map or clear it before first use. */
void hash_map_clear(hash_map *map);

/* Returns true on a hit. Pass NULL for score to check membership. */
bool hash_map_get(const hash_map *map, uint64_t hash, uint32_t *score);

/* Update a score in place, or evict the oldest entry if inserting when full. */
void hash_map_put(hash_map *map, uint64_t hash, uint32_t score);

extern hash_map hm;

typedef struct {
  int from_rank;
  int from_file;
  struct chess_move to;
} alpha_beta_move;

/* A standard game can go at most 150 plies between pawn moves or captures
 * before the automatic 75-move draw. These are positions before the root. */
#define CHESS_HISTORY_CAPACITY 150u
typedef struct {
  uint64_t keys[CHESS_HISTORY_CAPACITY];
  unsigned count;
  unsigned next;
} chess_history;

/* Zero-initialize at game start. Record each legal move once. */
void chess_history_record(chess_history *history,
                          const struct chessboard *before, alpha_beta_move move,
                          const struct chessboard *after);
unsigned chess_history_occurrences(const chess_history *history, uint64_t key);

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
  uint64_t repetition_key;
  bool irreversible;
  bool repeated_threefold;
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

#ifdef CHESS_HOST_EVAL
/* Set the side-to-move evaluator and clear its cached scores. */
void set_host_evaluator(int (*evaluate)(const struct chessboard *));
#endif

/* Start a new search on a copy of cb, replacing any active search.
 * Searches depths 1 through max_depth, or just evaluates at depth zero. */
bool start_alpha_beta(struct chessboard cb, int max_depth);

/* Like start_alpha_beta, with a snapshot of positions before cb. */
bool start_alpha_beta_with_history(struct chessboard cb, int max_depth,
                                   const chess_history *history);

/* Consider at most one pseudo-legal move or finish one frame. */
alpha_beta_status run_next_step(void);

/* Discard the active iteration and keep the last completed result. */
void cancel_alpha_beta(void);

/* Copy the last completed iteration. Returns false before one finishes. */
bool get_alpha_beta_result(alpha_beta_result *result);

#endif
