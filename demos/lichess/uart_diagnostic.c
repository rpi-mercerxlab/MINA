#include "MINA_score.h"
#include "drivers.h"
#include "game_control.h"

#include <stdint.h>

enum {
  CMD_UPDATE_BOARD = 0x33,
  CMD_START_GAME = 0x44,
  CMD_GAME_STARTED = 0x45,
  CMD_BOT_MOVE = 0x55,
  START_PAYLOAD_SIZE = 3,
  UPDATE_PAYLOAD_SIZE = 7,
  CHESS_INPUT_VECTOR = 0,
  CHESS_OUTPUT_VECTOR = 904,
};

typedef struct {
  uint8_t command;
  unsigned received;
  uint8_t payload[UPDATE_PAYLOAD_SIZE];
} uart_command;

static bool traced_start;

/* Report startup checkpoints even if the interrupt-driven UART is stuck.
 * These checkpoints run before the controller can queue any UART output. */
static void trace_startup(const char *message) {
  while (*message) {
    uart_polled_putc((char)0xAA);
    uart_polled_putc(*message++);
  }
  uart_polled_putc((char)0xAA);
  uart_polled_putc('\n');
  while (!(*UART_STATUS & STATUS_TX_EMPTY)) {
  }
}

static void receive_command_byte(uart_command *rx, uint8_t byte) {
  if (rx->command == 0) {
    if (byte == CMD_START_GAME || byte == CMD_UPDATE_BOARD) {
      rx->command = byte;
      rx->received = 0;
      if (byte == CMD_START_GAME && !traced_start)
        trace_startup("uart-trace received 44 via UART IRQ");
    }
    return;
  }

  rx->payload[rx->received++] = byte;
  const unsigned payload_size =
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
  if (rx->received < payload_size)
    return;

  /* Both clock fields are unsigned 16-bit little-endian seconds. */
  const uint8_t *payload = rx->payload;
  const int seconds = (int)payload[0] | ((int)payload[1] << 8);
  if (rx->command == CMD_START_GAME) {
    const uint8_t engine_is_white = payload[2];
    if (engine_is_white <= 1u) {
      if (!traced_start)
        trace_startup("uart-trace entering start_game");
      start_game(engine_is_white == 1u, seconds);
      if (!traced_start) {
        trace_startup("uart-trace start_game returned");
        traced_start = true;
      }
      uart_putc((char)CMD_GAME_STARTED);
    }
  } else {
    const opponent_move move = {
        .piece_rank_from = payload[2],
        .piece_file_from = payload[3],
        .piece_rank_to = payload[4],
        .piece_file_to = payload[5],
    };
    update_game_state(move, seconds, payload[6]);
  }
  rx->command = 0;
}

static void send_bot_move(alpha_beta_move move) {
  uart_putc((char)CMD_BOT_MOVE);
  uart_putc((char)move.from_rank);
  uart_putc((char)move.from_file);
  uart_putc((char)move.to.rank);
  uart_putc((char)move.to.file);
  uart_putc((char)move.to.promotion);
}

int main(void) {
  trace_startup("uart-trace main entered");
  init_interrupts();
  trace_startup("uart-trace CPU interrupts initialized");
  uart_init();
  trace_startup("uart-trace entering MINA_score_init");
  MINA_score_init(CHESS_INPUT_VECTOR, CHESS_OUTPUT_VECTOR);

  uart_command rx = {0};
  trace_startup("uart-trace waiting for start packet");
  for (;;) {
    char byte;
    if (uart_try_getc(&byte))
      receive_command_byte(&rx, (uint8_t)byte);
    control_loop();
    if (move_ready) {
      send_bot_move(move_to_play.move);
      move_ready = false;
    }
  }
}
