"""Run a 10+0 game against the C controller using the host's monotonic clock."""

from time import monotonic_ns

import chess


NANOSECONDS = 1_000_000_000
START_SECONDS = 600


def side_name(color):
    return "White" if color == chess.WHITE else "Black"


class HostGame:
    def __init__(self, engine, now=monotonic_ns):
        self.engine = engine
        self.now = now

    def start(self, human_color):
        self.human_color = human_color
        self.bot_color = not human_color
        self.board = chess.Board()
        self.history = []
        self.remaining = {side: START_SECONDS * NANOSECONDS for side in chess.COLORS}
        self.last_bot_move = None
        self.last_bot_ponder_hit = False
        self.ponder_hit = None
        self.result = None
        self.engine.start(self.bot_color, START_SECONDS)
        self._verify_board()
        self.turn_started = self.now()

    def time_left(self, color, now):
        remaining = self.remaining[color]
        if self.result is None and self.board.turn == color:
            remaining -= now - self.turn_started
        return max(0, remaining)

    @property
    def human_turn(self):
        return self.result is None and self.board.turn == self.human_color

    def stop(self, result, now):
        if self.result is None:
            active = self.board.turn
            self.remaining[active] = self.time_left(active, now)
            self.result = result
        self.engine.stop()

    def _flag_fell(self, now):
        active = self.board.turn
        if self.time_left(active, now):
            return False
        opponent = not active
        result = f"{side_name(opponent)} wins on time"
        if self.board.has_insufficient_material(opponent):
            result = "Draw on time · insufficient mating material"
        self.stop(result, now)
        return True

    def _commit(self, move, now):
        active = self.board.turn
        self.remaining[active] = self.time_left(active, now)
        self.history.append(self.board.san(move))
        self.board.push(move)
        self.turn_started = now
        self._verify_board()
        outcome = self.board.outcome()
        if outcome is not None:
            reason = outcome.termination.name.replace("_", " ").lower()
            winner = outcome.winner
            result = "Draw" if winner is None else f"{side_name(winner)} wins"
            self.stop(f"{result} · {reason}", now)
        elif self.board.is_repetition(3):
            self.stop("Draw · threefold repetition", now)

    def _verify_board(self):
        if not self.engine.matches(self.board):
            raise RuntimeError("The C controller's board differs from the GUI position.")

    def play_human(self, move):
        if not self.human_turn or move not in self.board.legal_moves:
            return False
        now = self.now()
        if self._flag_fell(now):
            return False
        seconds = self.remaining[self.bot_color] // NANOSECONDS
        self.ponder_hit = self.engine.play_opponent(move, seconds)
        self._commit(move, now)
        return True

    def poll(self, slice_ms):
        if self.result is not None or self._flag_fell(self.now()):
            return
        decision = self.engine.pump(slice_ms)
        now = self.now()
        if self._flag_fell(now):
            return
        if decision is not None:
            if self.human_turn or decision.move not in self.board.legal_moves:
                raise RuntimeError(f"The C bot returned an unexpected move: {decision.move.uci()}.")
            self.last_bot_move = decision
            self.last_bot_ponder_hit = self.ponder_hit
            self._commit(decision.move, now)
        elif not self.engine.active:
            raise RuntimeError("The C controller stopped while the game was still active.")
