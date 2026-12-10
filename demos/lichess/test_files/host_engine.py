"""Build and call the chess firmware's game controller on the host."""

import ctypes as ct
from dataclasses import dataclass
from enum import IntEnum
import os
from pathlib import Path
import shlex
import subprocess
import sys

import chess

from simulate_chess_npu import (
    Int8Evaluator,
    PackedBoard,
    ScoreCallback,
    SearchResult,
    encode_packed_board,
    load_model_definition,
    pack_board,
)


class Activity(IntEnum):
    IDLE = 0
    SEARCHING = 1
    PREDICTING = 2
    PONDERING = 3
    PONDER_READY = 4


@dataclass(frozen=True)
class BotMove:
    move: chess.Move
    depth: int
    score: int
    think_ms: int


def build_engine(directory):
    script_dir = Path(__file__).resolve().parent
    sources = ("host_chess.c", "alpha_beta.c", "chess_board.c")
    required_files = (
        *sources, "game_control.c", "game_control.h", "alpha_beta.h",
        "chess_board.h", "drivers.h",
    )
    for engine in (script_dir / "engine", script_dir.parent):
        if all((engine / name).is_file() for name in required_files):
            break
    else:
        raise FileNotFoundError(
            f"Expected the C engine files together in {script_dir / 'engine'} "
            f"or {script_dir.parent}."
        )

    mac = sys.platform == "darwin"
    library = Path(directory) / ("chess_host.dylib" if mac else "chess_host.so")
    command = [
        *shlex.split(os.environ.get("CC", "cc")),
        "-std=c11",
        "-O2",
        "-fPIC",
        "-dynamiclib" if mac else "-shared",
        "-DCHESS_HOST_EVAL",
        *(str(engine / source) for source in sources),
        "-o",
        str(library),
    ]
    subprocess.run(command, check=True, capture_output=True, text=True)
    return library


def load_int8_evaluator(checkpoint):
    if not checkpoint.is_file():
        raise FileNotFoundError(f"Checkpoint file does not exist: {checkpoint}")

    import torch

    definition = load_model_definition(checkpoint)
    model = definition.ChessSplitMLP()
    model.load_state_dict(
        torch.load(checkpoint, map_location="cpu", weights_only=True)
    )
    weights = [
        layer.weight.detach().numpy()
        for layer in model.layers
        if isinstance(layer, torch.nn.Linear)
    ]
    return Int8Evaluator(weights, definition.SCORE_LIMIT, definition.CP_PER_UNIT)


class HostEngine:
    def __init__(self, library, evaluate=None):
        self.lib = ct.CDLL(str(library))
        signatures = (
            ("start_game", [ct.c_bool, ct.c_int], None),
            ("host_stop", [], None),
            ("host_use_material_evaluator", [], None),
            ("set_host_evaluator", [ScoreCallback], None),
            ("host_play_opponent", [ct.c_int] * 4 + [ct.c_uint8, ct.c_int], ct.c_int),
            ("host_pump", [ct.c_uint32, ct.POINTER(SearchResult)], ct.c_bool),
            ("host_activity", [], ct.c_int),
            ("host_completed_depth", [], ct.c_int),
            ("estimate_max_think_time", [], ct.c_uint32),
        )
        for name, arguments, result in signatures:
            function = getattr(self.lib, name)
            function.argtypes, function.restype = arguments, result

        self._board = PackedBoard.in_dll(self.lib, "current_board")
        self._started = ct.c_bool.in_dll(self.lib, "game_started")
        self._think_ms = ct.c_uint32.in_dll(self.lib, "time_moving")
        self._error = None
        self._callback = None
        if evaluate is None:
            self.lib.host_use_material_evaluator()
        else:
            @ScoreCallback
            def score(position):
                if self._error is not None:
                    return 0
                try:
                    return evaluate(encode_packed_board(position.contents))
                except Exception as exc:
                    self._error = exc
                    return 0

            self._callback = score  # Keep the C callback alive for the game.
            self.lib.set_host_evaluator(score)

    def start(self, white, seconds):
        self._error = None
        self.lib.start_game(white, seconds)

    def stop(self):
        self.lib.host_stop()

    @property
    def active(self):
        return self._started.value

    @property
    def activity(self):
        return Activity(self.lib.host_activity())

    @property
    def depth(self):
        return self.lib.host_completed_depth()

    @property
    def budget_ms(self):
        return self.lib.estimate_max_think_time()

    def matches(self, board):
        return bytes(self._board) == bytes(pack_board(board))

    def play_opponent(self, move, clock_seconds):
        accepted = self.lib.host_play_opponent(
            chess.square_rank(move.from_square),
            chess.square_file(move.from_square),
            chess.square_rank(move.to_square),
            chess.square_file(move.to_square),
            move.promotion or 0,
            clock_seconds,
        )
        if not accepted:
            raise RuntimeError(f"The C controller rejected {move.uci()}.")
        return accepted == 2

    def pump(self, slice_ms):
        result = SearchResult()
        ready = self.lib.host_pump(slice_ms, ct.byref(result))
        if self._error is not None:
            error, self._error = self._error, None
            raise RuntimeError(f"Model evaluation failed: {error}") from error
        if not ready:
            return None

        move = result.move
        square_coordinates = (move.from_file, move.from_rank, move.to.file, move.to.rank)
        if not result.has_move or any(not 0 <= coord < 8 for coord in square_coordinates):
            raise RuntimeError("The C controller returned an invalid move.")
        return BotMove(
            chess.Move(
                chess.square(move.from_file, move.from_rank),
                chess.square(move.to.file, move.to.rank),
                promotion=move.to.promotion or None,
            ),
            result.depth,
            result.score,
            self._think_ms.value,
        )
