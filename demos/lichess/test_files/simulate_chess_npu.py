"""Compare model inference with an INT8 reference and drive the C search."""

import argparse
import ctypes as ct
from importlib import util
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys
from tempfile import TemporaryDirectory

import numpy as np


INPUT_SIZE = 784
PLANES = 12
PLANE_BY_PIECE = np.array([-1, 5, 4, 3, 2, 1, 0])
PIECE_MASK = 0x07
BLACK_PIECE = 0x08
BLACK_TO_MOVE = 0x10
WHITE_KINGSIDE, WHITE_QUEENSIDE = 0x01, 0x02
BLACK_KINGSIDE, BLACK_QUEENSIDE = 0x04, 0x08
EN_PASSANT_BASE = 248
RUNNING, DONE = 1, 2
REQUANT_SHIFT = 24
REQUANT_DIVISOR = 1 << REQUANT_SHIFT
SEARCH_SOURCES = ("alpha_beta.c", "chess_board.c")
SEARCH_HEADERS = ("alpha_beta.h", "chess_board.h")
SCORE_DEFINITION = re.compile(
    r"(?m)^[ \t]*(?:static\s+)?int\s+get_score\s*\("
    r"\s*const\s+struct\s+chessboard\s*\*\s*(?P<board>[a-zA-Z_]\w*)\s*\)\s*\{"
)
HOST_CALLBACK = """static int (*host_position_score)(const struct chessboard *);

void set_host_evaluator(int (*evaluate)(const struct chessboard *)) {
  host_position_score = evaluate;
}

"""


class PackedBoard(ct.Structure):
    _fields_ = [("squares", ct.c_uint8 * 32), ("flags", ct.c_uint8), ("ep", ct.c_uint8)]


class Destination(ct.Structure):
    _fields_ = [("rank", ct.c_int8), ("file", ct.c_int8), ("promotion", ct.c_uint8)]


class SearchMove(ct.Structure):
    _fields_ = [("from_rank", ct.c_int), ("from_file", ct.c_int), ("to", Destination)]


class SearchResult(ct.Structure):
    _fields_ = [
        ("move", SearchMove),
        ("score", ct.c_int),
        ("depth", ct.c_int),
        ("has_move", ct.c_bool),
    ]


ScoreCallback = ct.CFUNCTYPE(ct.c_int, ct.POINTER(PackedBoard))


def pack_board(board):
    """Convert a standard python-chess position to the C board representation."""
    packed = PackedBoard()
    for square, piece in board.piece_map().items():
        value = piece.piece_type | (0 if piece.color else BLACK_PIECE)
        packed.squares[square // 2] |= value << (4 * (square % 2))
    packed.flags = (
        (0 if board.turn else BLACK_TO_MOVE)
        | (WHITE_KINGSIDE if board.has_kingside_castling_rights(True) else 0)
        | (WHITE_QUEENSIDE if board.has_queenside_castling_rights(True) else 0)
        | (BLACK_KINGSIDE if board.has_kingside_castling_rights(False) else 0)
        | (BLACK_QUEENSIDE if board.has_queenside_castling_rights(False) else 0)
    )
    if board.ep_square is not None:
        packed.ep = EN_PASSANT_BASE + board.ep_square % 8
    return packed


def encode_packed_board(board):
    """Encode a C search leaf using the trainer's 784-byte input layout."""
    packed = np.asarray(board.squares)
    pieces = np.empty(64, dtype=np.uint8)
    pieces[0::2] = packed & 0x0F
    pieces[1::2] = packed >> 4

    squares = np.flatnonzero(pieces & PIECE_MASK)
    types = pieces[squares] & PIECE_MASK
    is_black = (pieces[squares] & BLACK_PIECE) != 0
    black_to_move = bool(board.flags & BLACK_TO_MOVE)
    rank, file = np.divmod(squares, 8)
    if black_to_move:
        rank = 7 - rank

    plane = PLANE_BY_PIECE[types] + 6 * (is_black != black_to_move)
    white_castles = bool(board.flags & (WHITE_KINGSIDE | WHITE_QUEENSIDE))
    black_castles = bool(board.flags & (BLACK_KINGSIDE | BLACK_QUEENSIDE))
    can_castle = np.where(is_black, black_castles, white_castles)
    encoded = np.zeros(INPUT_SIZE, dtype=np.int8)
    encoded[(rank * 8 + file) * PLANES + plane] = 1 + ((types == 6) & can_castle)
    return encoded


class Int8Evaluator:
    """Symmetric per-layer weights and fixed-point scaling for software tests."""

    def __init__(self, weights, score_limit, cp_per_unit, tensor_device=None):
        self.score_limit = score_limit
        self.cp_per_unit = cp_per_unit
        self.tensor_device = tensor_device
        if tensor_device is not None:
            import torch

            self.torch = torch

        self.layers = []
        input_scale = 1.0  # The trainer uses the input bytes directly.
        output_scale = 1.0 / score_limit
        for index, weight in enumerate(weights):
            weight = np.asarray(weight, dtype=np.float64)
            largest = float(np.abs(weight).max())
            if not np.isfinite(largest):
                raise ValueError("The checkpoint contains non-finite weights.")
            weight_scale = largest / score_limit if largest else 1.0
            quantized = np.clip(
                np.rint(weight / weight_scale), -score_limit, score_limit
            )
            # Store INT8-range values in INT32 so matrix multiplication widens.
            matrix = quantized.astype(np.int32)
            multiplier = round(
                input_scale * weight_scale / output_scale * REQUANT_DIVISOR
            )
            max_accumulator = weight.shape[1] * score_limit**2
            if max_accumulator * multiplier > np.iinfo(np.int64).max:
                raise ValueError(
                    "Weights are too large for the simulation's fixed-point scaling."
                )
            lower = -score_limit if index == len(weights) - 1 else 0
            if tensor_device is not None:
                matrix = self.torch.from_numpy(matrix).to(tensor_device)
            self.layers.append((matrix, multiplier, lower))
            input_scale = output_scale

    def requantize(self, scaled, lower):
        quotient = scaled >> REQUANT_SHIFT
        remainder = scaled & (REQUANT_DIVISOR - 1)
        midpoint = REQUANT_DIVISOR // 2
        # Round ties to even, including for negative output scores.
        round_up = (remainder > midpoint) | (
            (remainder == midpoint) & ((quotient & 1) != 0)
        )
        return (quotient + round_up).clip(lower, self.score_limit)

    def __call__(self, encoded):
        if self.tensor_device is not None:
            return self.score_tensor(encoded)

        activations = encoded.astype(np.int32)
        for matrix, multiplier, lower in self.layers:
            accumulator = matrix @ activations
            scaled = accumulator.astype(np.int64) * multiplier
            activations = self.requantize(scaled, lower).astype(np.int32)
        return int(activations.item()) * self.cp_per_unit

    def score_tensor(self, encoded):
        torch = self.torch
        activations = torch.as_tensor(
            encoded, dtype=torch.int32, device=self.tensor_device
        )
        for matrix, multiplier, lower in self.layers:
            # A multiply and row reduction keep accumulation in INT32 on CUDA.
            accumulator = (matrix * activations).sum(dim=1, dtype=torch.int32)
            scaled = accumulator.to(torch.int64) * multiplier
            activations = self.requantize(scaled, lower).to(torch.int32)
        return int(activations.item()) * self.cp_per_unit


def select_device(torch, requested):
    if requested == "cpu":
        return torch.device("cpu")
    if torch.cuda.is_available():
        return torch.device("cuda")
    if requested == "cuda":
        raise ValueError("CUDA is unavailable to this PyTorch installation.")
    return torch.device("cpu")


def load_model_definition(checkpoint):
    script_dir = Path(__file__).resolve().parent
    locations = (
        checkpoint.parent.resolve(),
        script_dir.parent / "model_training",
        script_dir,
    )
    for location in locations:
        path = location / "chess_split_mlp.py"
        if path.is_file():
            spec = util.spec_from_file_location("chess_split_mlp", path)
            if spec is None or spec.loader is None:
                raise ImportError(f"Could not import {path}")
            model_definition = util.module_from_spec(spec)
            spec.loader.exec_module(model_definition)
            return model_definition

    searched = ", ".join(str(location) for location in dict.fromkeys(locations))
    raise FileNotFoundError(f"Could not find chess_split_mlp.py in {searched}")


def engine_paths(*, controller=False):
    script_dir = Path(__file__).resolve().parent
    project = script_dir.parent
    roots = (
        (project, project / "src", project / "include"),
        (script_dir / "engine", script_dir / "engine", script_dir / "engine"),
        (project, project, project),
        (script_dir, script_dir, script_dir),
        (Path.cwd(), Path.cwd(), Path.cwd()),
    )
    required_sources = (
        (*SEARCH_SOURCES, "game_control.c") if controller else SEARCH_SOURCES
    )
    required_headers = (
        (*SEARCH_HEADERS, "game_control.h") if controller else SEARCH_HEADERS
    )
    for root, source, headers in roots:
        if not all((source / name).is_file() for name in required_sources):
            continue
        if not all((headers / name).is_file() for name in required_headers):
            continue
        # Keep the millisecond timer shim in test_files for split builds.
        if controller and (
            not (root / "host_chess.c").is_file()
            or not (
                (script_dir / "drivers.h").is_file()
                or (headers / "drivers.h").is_file()
            )
        ):
            continue
        return root, source, headers
    raise FileNotFoundError(
        f"Expected engine sources in {project / 'src'} and headers in "
        f"{project / 'include'}, or a bundled engine directory. "
        "The controller also requires host_chess.c and the host drivers.h."
        if controller
        else f"Expected alpha_beta.c and chess_board.c in {project / 'src'} "
        f"with their headers in {project / 'include'}, or a flat engine directory."
    )


def host_search_source(source, directory):
    """Install the evaluator in a temporary translation unit when needed."""
    text = source.read_text()
    if re.search(r"\bvoid\s+set_host_evaluator\s*\(", text):
        return source

    definition = SCORE_DEFINITION.search(text)
    if definition is None:
        raise ValueError(
            f"{source} needs get_score(const struct chessboard *) "
            "or the set_host_evaluator callback."
        )

    start, end = definition.span()
    board = definition.group("board")
    hook = f"\n  if (host_position_score)\n    return host_position_score({board});"
    host_copy = Path(directory) / source.name
    host_copy.write_text(
        text[:start] + "\n" + HOST_CALLBACK + text[start:end] + hook + text[end:]
    )
    return host_copy


def build_engine(directory):
    _, source, headers = engine_paths()
    search_source = host_search_source(source / "alpha_beta.c", directory)
    suffix = ".dylib" if sys.platform == "darwin" else ".so"
    library = Path(directory) / ("chess_host" + suffix)
    flags = "-dynamiclib" if sys.platform == "darwin" else "-shared"
    compiler = shlex.split(os.environ.get("CC", "cc"))
    subprocess.run(
        [
            *compiler,
            "-std=c99",
            "-O2",
            "-fPIC",
            flags,
            "-DCHESS_HOST_EVAL",
            "-I",
            str(Path(__file__).resolve().parent),
            "-I",
            str(headers),
            "-I",
            str(source),
            str(search_source),
            str(source / "chess_board.c"),
            "-o",
            str(library),
        ],
        check=True,
    )
    return library


class HostSearch:
    def __init__(self, path):
        self.engine = ct.CDLL(str(path))
        self.engine.set_host_evaluator.argtypes = [ScoreCallback]
        self.engine.set_host_evaluator.restype = None
        self.engine.start_alpha_beta.argtypes = [PackedBoard, ct.c_int]
        self.engine.start_alpha_beta.restype = ct.c_bool
        self.engine.run_next_step.argtypes = []
        self.engine.run_next_step.restype = ct.c_int
        self.engine.get_alpha_beta_result.argtypes = [ct.POINTER(SearchResult)]
        self.engine.get_alpha_beta_result.restype = ct.c_bool
        self.engine.cancel_alpha_beta.argtypes = []
        self.engine.cancel_alpha_beta.restype = None

    def search(self, board, depth, evaluate):
        count = 0
        error = None

        @ScoreCallback
        def score(position):
            nonlocal count, error
            try:
                count += 1
                return evaluate(encode_packed_board(position.contents))
            except BaseException as exc:
                error = exc
                return 0  # Return to Python before propagating a callback error.

        self.engine.set_host_evaluator(score)
        try:
            if not self.engine.start_alpha_beta(board, depth):
                raise RuntimeError("The C search could not start.")
            while True:
                status = self.engine.run_next_step()
                if error is not None:
                    raise error
                if status != RUNNING:
                    break
            result = SearchResult()
            if status != DONE or not self.engine.get_alpha_beta_result(
                ct.byref(result)
            ):
                raise RuntimeError("The C search did not finish successfully.")
            return result, count
        finally:
            self.engine.cancel_alpha_beta()
            self.engine.set_host_evaluator(ScoreCallback())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "checkpoint", type=Path, help="FP32 .pt state dict from training"
    )
    parser.add_argument(
        "--depth", type=int, default=3, help="search plies, or 0 for scores only"
    )
    parser.add_argument(
        "--plies", type=int, default=1, help="number of half-moves to play"
    )
    parser.add_argument(
        "--fen", help="position to search, defaults to the starting position"
    )
    parser.add_argument(
        "--fp32", action="store_true", help="use FP32 layers during search"
    )
    parser.add_argument(
        "--device",
        choices=("auto", "cpu", "cuda"),
        default="auto",
        help="device for both evaluators (default: CUDA when available, otherwise CPU)",
    )
    args = parser.parse_args()
    if not 0 <= args.depth <= 2**31 - 1 or args.plies < 1:
        parser.error(
            "--depth must fit a nonnegative C int, and --plies must be positive"
        )
    if not args.checkpoint.is_file():
        parser.error(f"checkpoint file not found: {args.checkpoint}")

    import chess
    import torch

    try:
        device = select_device(torch, args.device)
        model_definition = load_model_definition(args.checkpoint)
    except (FileNotFoundError, ImportError, ValueError) as exc:
        parser.error(str(exc))

    try:
        board = chess.Board(args.fen) if args.fen else chess.Board()
    except ValueError as exc:
        parser.error(str(exc))
    if not board.is_valid():
        parser.error("the FEN must describe a valid standard chess position")

    torch.set_num_threads(1)
    model = model_definition.ChessSplitMLP()
    model.load_state_dict(
        torch.load(args.checkpoint, map_location="cpu", weights_only=True)
    )
    weights = [
        layer.weight.detach().numpy()
        for layer in model.layers
        if isinstance(layer, torch.nn.Linear)
    ]
    int8_score = Int8Evaluator(
        weights,
        model_definition.SCORE_LIMIT,
        model_definition.CP_PER_UNIT,
        tensor_device=device if device.type == "cuda" else None,
    )
    model.to(device).eval()
    print(f"Evaluator device: {device}")

    def fp32_score(encoded):
        output = model.predict_int8(torch.from_numpy(encoded).to(device))
        return int(output.item()) * model_definition.CP_PER_UNIT

    def report_scores(packed):
        encoded = model_definition.encode_board(board)
        if not np.array_equal(encode_packed_board(packed), encoded):
            raise RuntimeError(
                "Packed board encoding disagrees with the training encoder."
            )
        print(
            f"{board.fen()}  FP32 {fp32_score(encoded):+d} cp  "
            f"INT8 {int8_score(encoded):+d} cp"
        )

    if args.depth == 0:
        report_scores(pack_board(board))
        return

    mode = "FP32" if args.fp32 else "INT8"
    evaluate = fp32_score if args.fp32 else int8_score
    with TemporaryDirectory(prefix="chess-npu-") as directory:
        search = HostSearch(build_engine(directory))
        for _ in range(args.plies):
            packed = pack_board(board)
            report_scores(packed)
            result, count = search.search(packed, args.depth, evaluate)
            if not result.has_move:
                terminal = "Checkmate" if board.is_check() else "Stalemate"
                print(f"  {terminal}, search score {result.score:+d}")
                break
            move = result.move
            played = chess.Move(
                chess.square(move.from_file, move.from_rank),
                chess.square(move.to.file, move.to.rank),
                promotion=move.to.promotion or None,
            )
            if played not in board.legal_moves:
                raise RuntimeError(
                    f"The C search returned illegal move {played.uci()}."
                )
            print(
                f"  {board.san(played)} ({played.uci()})  {mode} depth {result.depth}  "
                f"search score {result.score:+d}  {count} leaf evaluations"
            )
            board.push(played)


if __name__ == "__main__":
    main()
