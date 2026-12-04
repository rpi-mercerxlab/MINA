"""Train a bias-free 384 -> 72 -> 32 -> 1 FP32 chess evaluator.

Install: python -m pip install torch numpy python-chess
Run: python chess_fp32_model.py positions.csv --score-pov white

CSV columns: fen,cp (optional: depth). cp is in centipawns, NOT pawns.
Also reads Lichess evaluation .jsonl / .jsonl.zst files.
Inputs: [8,8,6], planes K,Q,R,B,N,P, moving side positive.
FP32 predictions are normalized scores. predict_int8() returns the signed
8-bit score: cp ~= score_int8 * cp_per_unit (default 10 centipawns/count).
This stage saves FP32 weights; it does not export quantized NPU weights.
"""

import argparse
import csv
import gzip
import hashlib
import io
import json
import math
import random
from contextlib import contextmanager
from pathlib import Path

import chess
import numpy as np
import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import DataLoader, Subset, TensorDataset

PLANE_NAMES = ("king", "queen", "rook", "bishop", "knight", "pawn")
PIECE_TO_PLANE = {
    chess.KING: 0,
    chess.QUEEN: 1,
    chess.ROOK: 2,
    chess.BISHOP: 3,
    chess.KNIGHT: 4,
    chess.PAWN: 5,
}
SCORE_LIMIT = 127  # Symmetric range keeps score negation representable.
ARCHITECTURE = (384, 72, 32, 1)


def encode_board(board):
    """Exact INT8 engine input, channels LAST: x[row, file, plane].

    Row zero is rank 1 for White to move, rank 8 for Black to move.
    Files are always a..h. A positive pawn always advances toward higher rows.
    +/-2 means the king retains at least ONE castling right, even if castling
    is currently blocked or the king is in check. All other pieces use +/-1.
    This deliberately does not distinguish the two castling sides or en passant.
    """
    x = np.zeros((8, 8, 6), dtype=np.int8)
    for square, piece in board.piece_map().items():
        row = chess.square_rank(square)
        if board.turn == chess.BLACK:
            row = 7 - row
        col = chess.square_file(square)
        sign = 1 if piece.color == board.turn else -1
        magnitude = 1
        if piece.piece_type == chess.KING and board.has_castling_rights(piece.color):
            magnitude = 2
        x[row, col, PIECE_TO_PLANE[piece.piece_type]] = sign * magnitude
    return x


def make_target(cp, white_to_move, score_pov, cp_per_unit):
    """Return normalized FP32 label and whether the teacher score saturated."""
    cp = float(cp)
    if not math.isfinite(cp):
        raise ValueError("Non-finite centipawn score")
    if score_pov == "white" and not white_to_move:
        cp = -cp
    code = cp / cp_per_unit
    saturated = abs(code) > SCORE_LIMIT
    # Labels sit on exactly the output grid; round uses ties-to-even, as torch.round does.
    code = max(-SCORE_LIMIT, min(SCORE_LIMIT, round(code)))
    return code / SCORE_LIMIT, saturated


class ChessMLP(nn.Module):
    def __init__(self):
        super().__init__()
        # Preserve bias=False from the supplied MNIST/NPU training script.
        self.fc1 = nn.Linear(384, 72, bias=False)
        self.fc2 = nn.Linear(72, 32, bias=False)
        self.fc3 = nn.Linear(32, 1, bias=False)
        self.activation = nn.Hardtanh(min_val=0.0, max_val=1.0)

    def forward(self, x):
        # Input codes stay -2,-1,0,1,2; do not apply MNIST pixel normalization.
        x = x.flatten(start_dim=1).to(dtype=self.fc1.weight.dtype)
        x = self.activation(self.fc1(x))
        x = self.activation(self.fc2(x))
        # Keep training differentiable: no rounding, integer cast or output ReLU here.
        return self.fc3(x).squeeze(-1)

    @torch.no_grad()
    def predict_int8(self, x):
        return torch.round(self(x) * SCORE_LIMIT).clamp(-127, 127).to(torch.int8)


@contextmanager
def open_text(path):
    path = Path(path)
    if path.suffix == ".zst":
        try:
            import zstandard
        except ImportError as exc:
            raise RuntimeError(
                "Install zstandard to read .zst: pip install zstandard"
            ) from exc
        with path.open("rb") as raw:
            with zstandard.ZstdDecompressor().stream_reader(raw) as stream:
                with io.TextIOWrapper(stream, encoding="utf-8") as text:
                    yield text
    elif path.suffix == ".gz":
        with gzip.open(path, "rt", encoding="utf-8", newline="") as text:
            yield text
    else:
        with path.open("r", encoding="utf-8-sig", newline="") as text:
            yield text


def iter_records(path, file_format):
    """Stream normalized (fen, cp, optional depth) records; skip mate labels."""
    if file_format == "auto":
        suffixes = "".join(Path(path).suffixes).lower()
        file_format = "lichess-jsonl" if ".jsonl" in suffixes else "csv"
    with open_text(path) as source:
        if file_format == "csv":
            reader = csv.DictReader(source)
            if not {"fen", "cp"}.issubset(reader.fieldnames or []):
                raise ValueError("CSV must have a header containing fen,cp")
            for row in reader:
                yield row.get("fen"), row.get("cp"), row.get("depth")
        else:
            for line_number, line in enumerate(source, 1):
                if not line.strip():
                    continue
                try:
                    item = json.loads(line)
                    evaluations = [e for e in item.get("evals", []) if e.get("pvs")]
                    if not evaluations:
                        continue
                    best = max(
                        evaluations,
                        key=lambda e: (e.get("depth", 0), e.get("knodes", 0)),
                    )
                    pv = best["pvs"][0]
                    if "cp" not in pv or "mate" in pv:
                        continue
                    yield item["fen"], pv["cp"], best.get("depth")
                except (ValueError, KeyError, TypeError) as exc:
                    raise ValueError(
                        f"Malformed Lichess record on line {line_number}"
                    ) from exc


def load_positions(args):
    inputs, labels, validation = [], [], []
    seen = set()
    stats = {"read": 0, "invalid": 0, "shallow": 0, "duplicate": 0, "saturated": 0}
    split_salt = args.seed.to_bytes(8, "little", signed=False)
    for fen, cp, depth in iter_records(args.data, args.format):
        stats["read"] += 1
        try:
            if depth not in (None, "") and int(depth) < args.min_depth:
                stats["shallow"] += 1
                continue
            board = chess.Board(fen)
            if not board.is_valid():
                raise ValueError("Invalid board")
            label, saturated = make_target(
                cp, board.turn, args.score_pov, args.cp_per_unit
            )
            encoded = encode_board(board)
        except (ValueError, TypeError, OverflowError):
            stats["invalid"] += 1
            continue

        # Hash the actual input, so even positions differing only in omitted state
        # cannot appear as identical tensors in both training and validation.
        digest = hashlib.blake2b(
            encoded.tobytes(), digest_size=16, key=split_salt
        ).digest()
        if digest in seen:
            stats["duplicate"] += 1
            continue
        seen.add(digest)
        inputs.append(encoded)
        labels.append(label)
        validation.append(
            int.from_bytes(digest[:8], "little") / 2**64 < args.val_fraction
        )
        stats["saturated"] += int(saturated)
        if len(inputs) % 100_000 == 0:
            print(f"Loaded {len(inputs):,} unique positions", flush=True)
        if args.max_positions and len(inputs) >= args.max_positions:
            break

    if len(inputs) < 2:
        raise ValueError(
            "Need at least two distinct valid positions; check data format and score POV"
        )
    validation = np.asarray(validation, dtype=bool)
    train_indices = np.flatnonzero(~validation).tolist()
    val_indices = np.flatnonzero(validation).tolist()
    if not train_indices or not val_indices:
        raise ValueError(
            "Empty train/validation split; provide more positions or change --seed"
        )
    dataset = TensorDataset(
        torch.from_numpy(np.stack(inputs)),
        torch.from_numpy(np.asarray(labels, dtype=np.float32)),
    )
    stats.update(train=len(train_indices), validation=len(val_indices))
    return Subset(dataset, train_indices), Subset(dataset, val_indices), stats


@torch.no_grad()
def evaluate(model, loader, device, cp_per_unit):
    model.eval()
    squared_error, absolute_code_error, count = 0.0, 0.0, 0
    for boards, targets in loader:
        boards = boards.to(device, non_blocking=True)
        targets = targets.to(device, non_blocking=True)
        prediction = model(boards)
        squared_error += (prediction - targets).square().sum().item()
        # Use wide types for subtraction: INT8 arithmetic could wrap here.
        pred_codes = (prediction * SCORE_LIMIT).round().clamp(-127, 127)
        target_codes = (targets * SCORE_LIMIT).round()
        absolute_code_error += (pred_codes - target_codes).abs().sum().item()
        count += targets.numel()
    return squared_error / count, absolute_code_error * cp_per_unit / count


def checkpoint_metadata(args, epoch, val_loss, val_mae_cp, stats):
    return {
        "format_version": 1,
        "architecture": list(ARCHITECTURE),
        "bias": False,
        "hidden_activation": {"name": "clipped_relu", "min": 0.0, "max": 1.0},
        "input": {
            "shape": [8, 8, 6],
            "layout": "channels_last; flat=(row*8+file)*6+plane",
            "plane_order": list(PLANE_NAMES),
            "moving_side_sign": 1,
            "ordinary_piece_magnitude": 1,
            "king_with_any_castling_right_magnitude": 2,
            "row_zero": "moving_side_back_rank",
            "file_order": "a,b,c,d,e,f,g,h",
            "black_to_move_transform": "flip ranks, preserve files",
            "integer_codes": [-2, -1, 0, 1, 2],
            "desired_quantized_input_scale": 1.0,
            "desired_quantized_input_zero_point": 0,
        },
        "output": {
            "perspective": "side_to_move",
            "positive_means": "advantage for side to move",
            "dtype": "int8",
            "minimum": -127,
            "maximum": 127,
            "cp_per_unit": args.cp_per_unit,
            "normalized_float_scale_cp": SCORE_LIMIT * args.cp_per_unit,
            "encoding": "clip(round(float_prediction * 127), -127, 127)",
            "decoding": "centipawns = signed_int8_score * cp_per_unit",
            "desired_quantized_output_scale": 1.0 / SCORE_LIMIT,
            "desired_quantized_output_zero_point": 0,
            "rounding": "nearest, ties to even",
        },
        "storage": {
            "int8_weights_unpadded_bytes": 29984,
            "int8_weights_8x8_tiled_bytes": 30208,
        },
        "checkpoint_weights": "FP32 state_dict; INT8 weight quantization is a subsequent step",
        "training": {
            "best_epoch": epoch,
            "validation_mse": val_loss,
            "validation_int8_mae_cp": val_mae_cp,
            "score_pov_in_source": args.score_pov,
            "seed": args.seed,
            "source_file": str(args.data),
            "counts": stats,
        },
    }


def parse_args():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("data", type=Path)
    parser.add_argument(
        "--format", choices=("auto", "csv", "lichess-jsonl"), default="auto"
    )
    parser.add_argument(
        "--score-pov",
        choices=("white", "stm"),
        default="white",
        help="Meaning of cp in the source file; stm means side to move",
    )
    parser.add_argument("--cp-per-unit", type=float, default=10.0)
    parser.add_argument("--epochs", type=int, default=20)
    parser.add_argument("--batch-size", type=int, default=1024)
    parser.add_argument("--lr", type=float, default=1e-3)
    parser.add_argument("--weight-decay", type=float, default=1e-4)
    parser.add_argument(
        "--max-positions",
        type=int,
        default=1_000_000,
        help="Unique positions to load; 0 means all",
    )
    parser.add_argument(
        "--min-depth",
        type=int,
        default=12,
        help="Applied only to records that include depth",
    )
    parser.add_argument("--val-fraction", type=float, default=0.1)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--workers", type=int, default=0)
    parser.add_argument(
        "--patience",
        type=int,
        default=5,
        help="Stop after this many epochs without validation improvement; 0 disables",
    )
    parser.add_argument("--device", choices=("auto", "cpu", "cuda"), default="auto")
    parser.add_argument(
        "--output", type=Path, default=Path("chess_384_72_32_1_fp32.pt")
    )
    args = parser.parse_args()
    if not args.data.is_file():
        parser.error(f"Input file not found: {args.data}")
    if not math.isfinite(args.cp_per_unit) or args.cp_per_unit <= 0:
        parser.error("--cp-per-unit must be finite and positive")
    if not 0 < args.val_fraction < 1:
        parser.error("--val-fraction must be between 0 and 1")
    if args.epochs < 1 or args.batch_size < 1 or args.max_positions < 0:
        parser.error(
            "epochs/batch size must be positive; max positions must be nonnegative"
        )
    if not 0 <= args.seed < 2**32 or args.workers < 0 or args.patience < 0:
        parser.error("seed must fit uint32; workers and patience must be nonnegative")
    if args.output.suffix.lower() != ".pt":
        parser.error(
            "--output must end in .pt (a companion .json is saved alongside it)"
        )
    if (
        args.output.resolve() == args.data.resolve()
        or args.output.with_suffix(".json").resolve() == args.data.resolve()
    ):
        parser.error("Output paths must differ from the source dataset")
    return args


def main():
    args = parse_args()
    random.seed(args.seed)
    np.random.seed(args.seed)
    torch.manual_seed(args.seed)
    device_name = (
        ("cuda" if torch.cuda.is_available() else "cpu")
        if args.device == "auto"
        else args.device
    )
    if device_name == "cuda" and not torch.cuda.is_available():
        raise RuntimeError("CUDA requested but unavailable")
    device = torch.device(device_name)

    train_ds, val_ds, stats = load_positions(args)
    print(f"Data: {json.dumps(stats, sort_keys=True)}", flush=True)
    print(
        f"Device: {device}; score range +/-{SCORE_LIMIT * args.cp_per_unit:g} cp; "
        f"{args.cp_per_unit:g} cp/count",
        flush=True,
    )
    loader_options = dict(
        batch_size=args.batch_size,
        num_workers=args.workers,
        pin_memory=device.type == "cuda",
    )
    train_loader = DataLoader(
        train_ds,
        shuffle=True,
        generator=torch.Generator().manual_seed(args.seed),
        **loader_options,
    )
    val_loader = DataLoader(val_ds, shuffle=False, **loader_options)
    model = ChessMLP().to(device)
    criterion = nn.MSELoss()
    optimizer = optim.AdamW(
        model.parameters(), lr=args.lr, weight_decay=args.weight_decay
    )
    args.output.parent.mkdir(parents=True, exist_ok=True)
    best_loss, stale_epochs = math.inf, 0

    for epoch in range(1, args.epochs + 1):
        model.train()
        total_loss, count = 0.0, 0
        for boards, targets in train_loader:
            boards = boards.to(device, non_blocking=True)
            targets = targets.to(device, non_blocking=True)
            optimizer.zero_grad(set_to_none=True)
            loss = criterion(model(boards), targets)
            if not torch.isfinite(loss):
                raise RuntimeError("Non-finite training loss")
            loss.backward()
            optimizer.step()
            total_loss += loss.item() * targets.numel()
            count += targets.numel()
        val_loss, val_mae_cp = evaluate(model, val_loader, device, args.cp_per_unit)
        if not math.isfinite(val_loss):
            raise RuntimeError("Non-finite validation loss")
        improved = val_loss < best_loss
        print(
            f"Epoch {epoch:2d}/{args.epochs} | Train MSE {total_loss / count:.6f} | "
            f"Val MSE {val_loss:.6f} | INT8 MAE {val_mae_cp:.1f} cp"
            + (" | saved best" if improved else ""),
            flush=True,
        )
        if improved:
            best_loss, stale_epochs = val_loss, 0
            # Plain state_dict matches the original script's save format.
            torch.save(
                {
                    name: value.detach().cpu()
                    for name, value in model.state_dict().items()
                },
                args.output,
            )
            metadata = checkpoint_metadata(args, epoch, val_loss, val_mae_cp, stats)
            args.output.with_suffix(".json").write_text(
                json.dumps(metadata, indent=2) + "\n", encoding="utf-8"
            )
        else:
            stale_epochs += 1
            if args.patience and stale_epochs >= args.patience:
                print("Stopped after validation stopped improving", flush=True)
                break
    print(f"Saved best FP32 weights: {args.output}")
    print(f"Saved encoding/scale metadata: {args.output.with_suffix('.json')}")


if __name__ == "__main__":
    main()
