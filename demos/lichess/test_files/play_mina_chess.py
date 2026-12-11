"""Play your MINA chess firmware over UART in a local 10+0 game."""

import argparse
from dataclasses import dataclass
from time import monotonic_ns
import tkinter as tk

import chess
import serial

from chess_window import Activity, ChessWindow
from host_game import HostGame, NANOSECONDS

UPDATE_BOARD = 0x33
START_GAME = 0x44
GAME_STARTED = 0x45
BOT_MOVE = 0x55
LOG_BYTE = 0xAA
START_TIMEOUT_NS = 5 * NANOSECONDS


@dataclass(frozen=True)
class BotMove:
    move: chess.Move
    depth: int | None
    score: int | None
    think_ms: int
    reason: str = ""


def decode_move(payload):
    from_rank, from_file, to_rank, to_file, promotion = payload
    if max(from_rank, from_file, to_rank, to_file) > 7:
        raise RuntimeError("MINA sent an out-of-range move square.")
    if promotion not in (0, chess.KNIGHT, chess.BISHOP, chess.ROOK, chess.QUEEN):
        raise RuntimeError("MINA sent an invalid promotion code.")
    return chess.Move(
        chess.square(from_file, from_rank),
        chess.square(to_file, to_rank),
        promotion=promotion or None,
    )


class SerialEngine:
    def __init__(self, connection, now=monotonic_ns, write_log=print):
        self.connection = connection
        self.now = now
        self.write_log = write_log
        self.active = self.awaiting_start = self.bot_turn = False
        self.depth = 0
        self.activity = Activity.IDLE
        self.ponder_hit = None
        self.pending_move = None
        self.turn_log = {}
        self._rx_command = 0
        self._move_payload = bytearray()
        self._log_line = bytearray()

    def _send(self, packet):
        try:
            if self.connection.write(packet) != len(packet):
                raise RuntimeError("MINA UART wrote only part of a command.")
        except (OSError, serial.SerialException) as exc:
            raise RuntimeError(f"MINA UART write failed: {exc}") from exc

    def start(self, white, seconds):
        self.awaiting_start = self.active = True
        self.bot_turn = white
        self.pending_move = None
        self.ponder_hit = None
        self.turn_log = {}
        self.depth = 0
        self.activity = Activity.IDLE
        self.requested_at = self.now()
        self._send(bytes([START_GAME]) + seconds.to_bytes(2, "little") + bytes([white]))

    def stop(self):
        self.active = self.awaiting_start = False
        self.pending_move = None
        self.activity = Activity.IDLE

    def play_opponent(self, move, clock_seconds):
        if not self.active or self.awaiting_start or self.bot_turn:
            raise RuntimeError("MINA is not ready to receive a player move.")
        payload = bytes(
            (
                chess.square_rank(move.from_square),
                chess.square_file(move.from_square),
                chess.square_rank(move.to_square),
                chess.square_file(move.to_square),
                move.promotion or 0,
            )
        )
        self._send(
            bytes([UPDATE_BOARD]) + clock_seconds.to_bytes(2, "little") + payload
        )
        self.bot_turn = True
        self.turn_started = self.now()
        self.activity = Activity.SEARCHING
        self.depth = 0
        self.ponder_hit = None
        self.turn_log = {}
        return None

    def receive(self):
        try:
            data = self.connection.read(4096)
        except (OSError, serial.SerialException) as exc:
            raise RuntimeError(f"MINA UART read failed: {exc}") from exc
        for byte in data:
            self._receive_byte(byte)
        if self.awaiting_start and self.now() - self.requested_at >= START_TIMEOUT_NS:
            raise RuntimeError(
                "MINA did not acknowledge the game start. Check the firmware and serial port."
            )

    def pump(self, _slice_ms=None):
        move, self.pending_move = self.pending_move, None
        return move

    def _receive_byte(self, byte):
        if self._rx_command == LOG_BYTE:
            self._rx_command = 0
            if byte == 10:
                line = self._log_line.decode("ascii", errors="replace").rstrip("\r")
                self._log_line.clear()
                self._handle_log(line)
            elif len(self._log_line) < 1024:
                self._log_line.append(byte)
        elif self._rx_command == BOT_MOVE:
            self._move_payload.append(byte)
            if len(self._move_payload) == 5:
                self._rx_command = 0
                self._handle_move()
                self._move_payload.clear()
        elif byte == GAME_STARTED and self.awaiting_start:
            self.awaiting_start = False
            self.turn_started = self.now()
            self.activity = Activity.SEARCHING if self.bot_turn else Activity.PREDICTING
            self._log_line.clear()
        elif byte in (LOG_BYTE, BOT_MOVE):
            self._rx_command = byte

    def _handle_move(self):
        # Discard old game traffic until the ordered start acknowledgment.
        if not self.active or self.awaiting_start:
            return
        if not self.bot_turn or self.pending_move is not None:
            raise RuntimeError("MINA sent a move out of turn.")
        move = decode_move(self._move_payload)
        stats = self.turn_log if self.turn_log.get("best") == move.uci() else {}
        think_ms = self._value(stats, "elapsed_ms")
        if think_ms is None:
            think_ms = (self.now() - self.turn_started) // 1_000_000
        self.pending_move = BotMove(
            move,
            self._value(stats, "depth"),
            self._value(stats, "score_cp"),
            think_ms,
            stats.get("reason", ""),
        )
        self.bot_turn = False
        self.activity = Activity.PREDICTING
        self.depth = 0

    @staticmethod
    def _value(fields, key):
        try:
            return int(fields.get(key, ""))
        except ValueError:
            return None

    def _handle_log(self, line):
        self.write_log(line)
        if not self.active or self.awaiting_start:
            return
        fields = dict(word.split("=", 1) for word in line.split() if "=" in word)
        if line.startswith("play ") and self.bot_turn:
            self.turn_log = fields
        elif line.startswith("own ") and self.bot_turn:
            self.depth = self._value(fields, "depth") or 0
        elif line.startswith("ponder hit ") and self.bot_turn:
            self.ponder_hit = True
            self.depth = self._value(fields, "reused_depth") or 0
        elif line.startswith("ponder miss ") and self.bot_turn:
            self.ponder_hit = False
        elif line.startswith("ponder ") and not self.bot_turn:
            self.activity = Activity.PONDERING
            self.depth = self._value(fields, "depth") or 0


class SerialGame(HostGame):
    def _verify_board(self):
        # The wire protocol sends moves. HostGame validates them locally.
        pass

    def time_left(self, color, now):
        if self.engine.awaiting_start:
            return self.remaining[color]
        return super().time_left(color, now)

    def play_human(self, move):
        if self.engine.awaiting_start:
            return False
        return super().play_human(move)

    def poll(self):
        awaiting = self.engine.awaiting_start
        self.engine.receive()
        if self.engine.awaiting_start:
            return
        if awaiting:
            self.turn_started = self.engine.turn_started
        self.ponder_hit = self.engine.ponder_hit
        super().poll(None)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--port", required=True, help="serial device, e.g. /dev/ttyUSB0"
    )
    parser.add_argument("--baud", type=int, default=115200)
    args = parser.parse_args()
    try:
        with serial.Serial(
            args.port, args.baud, timeout=0, write_timeout=0.25
        ) as connection:
            root = tk.Tk()
            game = SerialGame(SerialEngine(connection))
            ChessWindow(root, game, args.port)
            root.mainloop()
    except (OSError, RuntimeError, ValueError, tk.TclError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
