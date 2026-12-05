"""Train a bias-free FP32 chess evaluator: MLP, CNN, or near-budget CNN.

Install: python -m pip install torch numpy python-chess
Run: python chess_fp32_model.py positions.csv --score-pov white
CNN: python chess_fp32_model.py positions.csv --model cnn-max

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
    chess.KING: 0, chess.QUEEN: 1, chess.ROOK: 2,
    chess.BISHOP: 3, chess.KNIGHT: 4, chess.PAWN: 5,
}
SCORE_LIMIT = 127  # Symmetric range keeps score negation representable.
ARCHITECTURE = (384, 72, 32, 1)
BIGGER_ARCHITECTURE = (384, 72, 32, 16, 1)
MODEL_NAMES = ("mlp", "mlp-bigger", "cnn", "cnn-max")
WEIGHT_RAM_BYTES = 32768
TILE_SIZE = 8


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


class ChessValueNetwork(nn.Module):
    @torch.no_grad()
    def predict_int8(self, x):
        return torch.round(self(x) * SCORE_LIMIT).clamp(-127, 127).to(torch.int8)


class ChessMLP(ChessValueNetwork):
    model_name = "mlp"

    def __init__(self, bigger=False):
        super().__init__()
        self.model_name = "mlp-bigger" if bigger else "mlp"
        # Preserve bias=False from the supplied MNIST/NPU training script.
        self.fc1 = nn.Linear(384, 72, bias=False)
        self.fc2 = nn.Linear(72, 32, bias=False)
        self.fc3 = nn.Linear(32, 16 if bigger else 1, bias=False)
        self.fc4 = nn.Linear(16, 1, bias=False) if bigger else None
        self.activation = nn.ReLU()

    def forward(self, x):
        # Input codes stay -2,-1,0,1,2; do not apply MNIST pixel normalization.
        x = x.flatten(start_dim=1).to(dtype=self.fc1.weight.dtype)
        x = self.activation(self.fc1(x))
        x = self.activation(self.fc2(x))
        # Keep training differentiable: no rounding, integer cast or output ReLU here.
        x = self.fc3(x)
        if self.fc4 is not None:
            x = self.fc4(self.activation(x))
        return x.squeeze(-1)

class ChessCNN(ChessValueNetwork):
    """3 or 4 bias-free 3x3 convolutions, then a 1024 -> 24 -> 1 head.

    External input is still NHWC [B,8,8,6]. PyTorch convolutions use NCHW;
    features are converted BACK to NHWC before flattening for the dense head.
    That flatten order matches position-major matrix output on the NPU.
    """
    def __init__(self, conv_layers=3):
        super().__init__()
        if conv_layers not in (3, 4):
            raise ValueError("Supported CNN depths are 3 and 4")
        self.model_name = "cnn" if conv_layers == 3 else "cnn-max"
        self.convs = nn.ModuleList([
            nn.Conv2d(6 if i == 0 else 16, 16, kernel_size=3,
                      stride=1, padding=1, bias=False)
            for i in range(conv_layers)
        ])
        self.fc1 = nn.Linear(8 * 8 * 16, 24, bias=False)
        self.fc2 = nn.Linear(24, 1, bias=False)
        self.activation = nn.Hardtanh(min_val=0.0, max_val=1.0)
        for layer in [*self.convs, self.fc1]:
            nn.init.kaiming_uniform_(layer.weight, nonlinearity="relu")

    def forward(self, x):
        if x.ndim == 2 and x.shape[1] == 384:
            x = x.reshape(-1, 8, 8, 6)
        if x.ndim != 4 or tuple(x.shape[1:]) != (8, 8, 6):
            raise ValueError("ChessCNN expects [B,8,8,6] channels-last input, or [B,384]")
        x = x.permute(0, 3, 1, 2).contiguous().to(dtype=self.fc1.weight.dtype)
        for conv in self.convs:
            x = self.activation(conv(x))
        # Do not flatten NCHW: the dense weights are trained for pixel-major NHWC.
        x = x.permute(0, 2, 3, 1).contiguous().flatten(start_dim=1)
        x = self.activation(self.fc1(x))
        return self.fc2(x).squeeze(-1)


def weight_storage(model):
    """INT8 matrix weight bytes with independent K/N padding to 8.

    Convolution becomes [positions,K] @ [K,out_channels], where K=Cin*kh*kw.
    Counts ordinary zero-padded matrices, not loader-specific skew storage.
    """
    def padded(n):
        return ((n + TILE_SIZE - 1) // TILE_SIZE) * TILE_SIZE

    layers = []
    for name, layer in model.named_modules():
        if isinstance(layer, nn.Conv2d):
            if layer.groups != 1:
                raise ValueError("Storage accounting currently supports ordinary convolutions only")
            k = layer.in_channels * layer.kernel_size[0] * layer.kernel_size[1]
            n = layer.out_channels
            kind = "conv2d"
        elif isinstance(layer, nn.Linear):
            k, n, kind = layer.in_features, layer.out_features, "linear"
        else:
            continue
        layers.append({"name": name, "type": kind, "input_width_K": k,
                       "output_width_N": n, "int8_weight_bytes": layer.weight.numel(),
                       "padded_matrix_shape_K_N": [padded(k), padded(n)],
                       "int8_weight_bytes_8x8_tiled": padded(k) * padded(n),
                       "int32_bias_bytes": 0 if layer.bias is None else layer.bias.numel() * 4})
    logical = sum(layer["int8_weight_bytes"] for layer in layers)
    tiled = sum(layer["int8_weight_bytes_8x8_tiled"] for layer in layers)
    biases = sum(layer["int32_bias_bytes"] for layer in layers)
    return {"int8_weights_unpadded_bytes": logical,
            "int8_weights_8x8_tiled_bytes": tiled, "int32_bias_bytes": biases,
            "weight_ram_bytes": WEIGHT_RAM_BYTES,
            "spare_bytes_after_weights_and_biases": WEIGHT_RAM_BYTES - tiled - biases,
            "packing_assumption": "K and N padded to 8; no extra skew padding",
            "layers": layers}


def build_model(name="mlp"):
    if name in ("mlp", "mlp-bigger"):
        model = ChessMLP(bigger=name == "mlp-bigger")
    elif name in ("cnn", "cnn-max"):
        model = ChessCNN(conv_layers=3 if name == "cnn" else 4)
    else:
        raise ValueError(f"Unknown model {name!r}; choose one of {MODEL_NAMES}")
    if weight_storage(model)["spare_bytes_after_weights_and_biases"] < 0:
        raise ValueError(f"Model {name!r} exceeds the weight RAM budget")
    return model


def model_architecture(model):
    if isinstance(model, ChessMLP):
        return list(BIGGER_ARCHITECTURE if model.fc4 is not None else ARCHITECTURE)
    return {"type": "cnn", "input_channels": 6,
            "convolution_channels": [conv.out_channels for conv in model.convs],
            "kernel_size": [3, 3], "stride": [1, 1], "padding": [1, 1],
            "feature_map_shape_H_W_C": [8, 8, 16],
            "dense_flatten_layout": "NHWC: index=(row*8+file)*16+channel",
            "dense_head": [1024, 24, 1], "bias": False}


def default_output(model_name, streaming=False):
    if model_name == "mlp":
        return Path("chess_hf_fp32.pt" if streaming else "chess_384_72_32_1_fp32.pt")
    prefix = "chess_hf_" if streaming else "chess_"
    return Path(prefix + model_name.replace("-", "_") + "_fp32.pt")


def validate_init_from(args, parser):
    if args.init_from is not None:
        if not args.init_from.is_file():
            parser.error(f"Initial checkpoint not found: {args.init_from}")
        if args.init_from.resolve() == args.output.resolve():
            parser.error("Use a different --output to preserve the initial checkpoint")


def load_initial_weights(model, checkpoint, device, cp_per_unit):
    """Optional weight warm-start; optimizer, stream and epoch counters restart."""
    if checkpoint is None:
        return
    checkpoint = Path(checkpoint)
    sidecar = checkpoint.with_suffix(".json")
    if sidecar.is_file():
        metadata = json.loads(sidecar.read_text(encoding="utf-8"))
        saved_name = metadata.get("model_name", "mlp")
        if saved_name != model.model_name:
            raise ValueError(f"Checkpoint is {saved_name!r}, selected model is {model.model_name!r}; "
                             "train a new architecture without --init-from")
        saved_scale = metadata.get("output", {}).get("cp_per_unit")
        if saved_scale is not None and not math.isclose(float(saved_scale), cp_per_unit):
            raise ValueError("Checkpoint cp_per_unit differs from --cp-per-unit")
    state = torch.load(checkpoint, map_location=device, weights_only=True)
    try:
        model.load_state_dict(state, strict=True)
    except RuntimeError as exc:
        raise ValueError("Checkpoint layers do not match --model; use matching weights or train fresh") from exc
    print(f"Loaded initial weights: {checkpoint} (optimizer/counters restart)", flush=True)


@contextmanager
def open_text(path):
    path = Path(path)
    if path.suffix == ".zst":
        try:
            import zstandard
        except ImportError as exc:
            raise RuntimeError("Install zstandard to read .zst: pip install zstandard") from exc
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
                    best = max(evaluations, key=lambda e: (e.get("depth", 0), e.get("knodes", 0)))
                    pv = best["pvs"][0]
                    if "cp" not in pv or "mate" in pv:
                        continue
                    yield item["fen"], pv["cp"], best.get("depth")
                except (ValueError, KeyError, TypeError) as exc:
                    raise ValueError(f"Malformed Lichess record on line {line_number}") from exc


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
            label, saturated = make_target(cp, board.turn, args.score_pov, args.cp_per_unit)
            encoded = encode_board(board)
        except (ValueError, TypeError, OverflowError):
            stats["invalid"] += 1
            continue

        # Hash the actual input, so even positions differing only in omitted state
        # cannot appear as identical tensors in both training and validation.
        digest = hashlib.blake2b(encoded.tobytes(), digest_size=16, key=split_salt).digest()
        if digest in seen:
            stats["duplicate"] += 1
            continue
        seen.add(digest)
        inputs.append(encoded)
        labels.append(label)
        validation.append(int.from_bytes(digest[:8], "little") / 2**64 < args.val_fraction)
        stats["saturated"] += int(saturated)
        if len(inputs) % 100_000 == 0:
            print(f"Loaded {len(inputs):,} unique positions", flush=True)
        if args.max_positions and len(inputs) >= args.max_positions:
            break

    if len(inputs) < 2:
        raise ValueError("Need at least two distinct valid positions; check data format and score POV")
    validation = np.asarray(validation, dtype=bool)
    train_indices = np.flatnonzero(~validation).tolist()
    val_indices = np.flatnonzero(validation).tolist()
    if not train_indices or not val_indices:
        raise ValueError("Empty train/validation split; provide more positions or change --seed")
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


def checkpoint_metadata(args, epoch, val_loss, val_mae_cp, stats, model=None):
    if model is None:
        model = build_model(getattr(args, "model", "mlp"))
    return {
        "format_version": 2,
        "model_name": model.model_name,
        "architecture": model_architecture(model),
        "bias": False,
        "hidden_activation": {"name": "clipped_relu", "min": 0.0, "max": 1.0},
        "input": {
            "shape": [8, 8, 6], "layout": "channels_last; flat=(row*8+file)*6+plane",
            "plane_order": list(PLANE_NAMES), "moving_side_sign": 1,
            "ordinary_piece_magnitude": 1, "king_with_any_castling_right_magnitude": 2,
            "row_zero": "moving_side_back_rank", "file_order": "a,b,c,d,e,f,g,h",
            "black_to_move_transform": "flip ranks, preserve files",
            "integer_codes": [-2, -1, 0, 1, 2], "desired_quantized_input_scale": 1.0,
            "desired_quantized_input_zero_point": 0,
        },
        "output": {
            "perspective": "side_to_move", "positive_means": "advantage for side to move",
            "dtype": "int8", "minimum": -127, "maximum": 127,
            "cp_per_unit": args.cp_per_unit,
            "normalized_float_scale_cp": SCORE_LIMIT * args.cp_per_unit,
            "encoding": "clip(round(float_prediction * 127), -127, 127)",
            "decoding": "centipawns = signed_int8_score * cp_per_unit",
            "desired_quantized_output_scale": 1.0 / SCORE_LIMIT,
            "desired_quantized_output_zero_point": 0,
            "rounding": "nearest, ties to even",
        },
        "storage": weight_storage(model),
        "checkpoint_weights": "FP32 state_dict; INT8 weight quantization is a subsequent step",
        "training": {"best_epoch": epoch, "validation_mse": val_loss,
                     "validation_int8_mae_cp": val_mae_cp,
                     "score_pov_in_source": args.score_pov, "seed": args.seed,
                     "source_file": str(args.data), "counts": stats,
                     "initial_weights": (str(args.init_from)
                                         if getattr(args, "init_from", None) is not None else None)},
    }


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("data", type=Path)
    parser.add_argument("--model", choices=MODEL_NAMES, default="mlp")
    parser.add_argument("--init-from", type=Path, default=None,
                        help="Load matching model weights; optimizer and counters restart")
    parser.add_argument("--format", choices=("auto", "csv", "lichess-jsonl"), default="auto")
    parser.add_argument("--score-pov", choices=("white", "stm"), default="white",
                        help="Meaning of cp in the source file; stm means side to move")
    parser.add_argument("--cp-per-unit", type=float, default=10.0)
    parser.add_argument("--epochs", type=int, default=20)
    parser.add_argument("--batch-size", type=int, default=1024)
    parser.add_argument("--lr", type=float, default=1e-3)
    parser.add_argument("--weight-decay", type=float, default=1e-4)
    parser.add_argument("--max-positions", type=int, default=1_000_000, help="Unique positions to load; 0 means all")
    parser.add_argument("--min-depth", type=int, default=12, help="Applied only to records that include depth")
    parser.add_argument("--val-fraction", type=float, default=0.1)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--workers", type=int, default=0)
    parser.add_argument("--patience", type=int, default=5, help="Stop after this many epochs without validation improvement; 0 disables")
    parser.add_argument("--device", choices=("auto", "cpu", "cuda"), default="auto")
    parser.add_argument("--output", type=Path, default=None,
                        help="Checkpoint path; default is distinct for each model")
    args = parser.parse_args()
    if args.output is None:
        args.output = default_output(args.model)
    validate_init_from(args, parser)
    if not args.data.is_file():
        parser.error(f"Input file not found: {args.data}")
    if not math.isfinite(args.cp_per_unit) or args.cp_per_unit <= 0:
        parser.error("--cp-per-unit must be finite and positive")
    if not 0 < args.val_fraction < 1:
        parser.error("--val-fraction must be between 0 and 1")
    if args.epochs < 1 or args.batch_size < 1 or args.max_positions < 0:
        parser.error("epochs/batch size must be positive; max positions must be nonnegative")
    if not 0 <= args.seed < 2**32 or args.workers < 0 or args.patience < 0:
        parser.error("seed must fit uint32; workers and patience must be nonnegative")
    if args.output.suffix.lower() != ".pt":
        parser.error("--output must end in .pt (a companion .json is saved alongside it)")
    if args.output.resolve() == args.data.resolve() or args.output.with_suffix(".json").resolve() == args.data.resolve():
        parser.error("Output paths must differ from the source dataset")
    return args


def main():
    args = parse_args()
    random.seed(args.seed)
    np.random.seed(args.seed)
    torch.manual_seed(args.seed)
    device_name = ("cuda" if torch.cuda.is_available() else "cpu") if args.device == "auto" else args.device
    if device_name == "cuda" and not torch.cuda.is_available():
        raise RuntimeError("CUDA requested but unavailable")
    device = torch.device(device_name)
    model = build_model(args.model).to(device)
    load_initial_weights(model, args.init_from, device, args.cp_per_unit)
    storage = weight_storage(model)
    print(f"Model {model.model_name}: {storage['int8_weights_8x8_tiled_bytes']:,} / "
          f"{WEIGHT_RAM_BYTES:,} padded INT8 weight bytes", flush=True)

    train_ds, val_ds, stats = load_positions(args)
    print(f"Data: {json.dumps(stats, sort_keys=True)}", flush=True)
    print(f"Device: {device}; score range +/-{SCORE_LIMIT * args.cp_per_unit:g} cp; "
          f"{args.cp_per_unit:g} cp/count", flush=True)
    loader_options = dict(batch_size=args.batch_size, num_workers=args.workers,
                          pin_memory=device.type == "cuda")
    train_loader = DataLoader(train_ds, shuffle=True,
                              generator=torch.Generator().manual_seed(args.seed), **loader_options)
    val_loader = DataLoader(val_ds, shuffle=False, **loader_options)
    criterion = nn.MSELoss()
    optimizer = optim.AdamW(model.parameters(), lr=args.lr, weight_decay=args.weight_decay)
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
        print(f"Epoch {epoch:2d}/{args.epochs} | Train MSE {total_loss/count:.6f} | "
              f"Val MSE {val_loss:.6f} | INT8 MAE {val_mae_cp:.1f} cp"
              + (" | saved best" if improved else ""), flush=True)
        if improved:
            best_loss, stale_epochs = val_loss, 0
            # Plain state_dict matches the original script's save format.
            torch.save({name: value.detach().cpu() for name, value in model.state_dict().items()}, args.output)
            metadata = checkpoint_metadata(args, epoch, val_loss, val_mae_cp, stats, model=model)
            args.output.with_suffix(".json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
        else:
            stale_epochs += 1
            if args.patience and stale_epochs >= args.patience:
                print("Stopped after validation stopped improving", flush=True)
                break
    print(f"Saved best FP32 weights: {args.output}")
    print(f"Saved encoding/scale metadata: {args.output.with_suffix('.json')}")


if __name__ == "__main__":
    main()
