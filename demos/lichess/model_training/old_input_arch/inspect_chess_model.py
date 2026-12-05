"""Inspect a chess checkpoint on ten random, evaluated positions.

Install: python -m pip install torch numpy python-chess
Run: python inspect_chess_model.py chess_hf_cnn_max_fp32.pt
Original clipped-ReLU model: add --activation clipped-relu
Save/reuse examples: add --output-csv examples.csv, then --positions examples.csv

This is standalone: it does not import or modify the training scripts. Supported
architectures are the supplied bias-free MLP, MLP-bigger, CNN, and CNN-max. The default hidden
activation is ReLU, matching the latest experiment. Weights do not identify their
activation; choose the same activation used during training.

References come from the public Hugging Face Dataset Viewer, using random row
windows across the split rather than repeatedly reading its beginning. Only one
position is chosen per window. This is a small inspection sample, not a benchmark
or an exact uniform sample of all eligible positions. The viewer serves the current
dataset version. Export CSV to freeze the examples for comparisons/offline reuse.

By default, examples are restricted to the trainer's held-out input-hash partition.
The split seed/fraction are read from checkpoint metadata when available, otherwise
42/0.1. Use --partition all for an arbitrary local CSV or a different training split.

Scores and errors favor the SIDE TO MOVE. The reference is a stored engine label,
not a fresh engine search. FP32 weights are used, with only the output rounded and
clipped to INT8; this does not simulate INT8 weights or NPU arithmetic.
"""

import argparse
import csv
import hashlib
import json
import math
from pathlib import Path
import random
import sys
import time
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

import chess
import numpy as np
import torch
from torch import nn


DEFAULT_DATASET = "mateuszgrzyb/lichess-stockfish-normalized"
SCORE_LIMIT = 127
PIECE_TYPES = (chess.KING, chess.QUEEN, chess.ROOK,
               chess.BISHOP, chess.KNIGHT, chess.PAWN)
ACTIVATIONS = ("relu", "clipped-relu", "sigmoid", "bipolar-sigmoid", "tanh")


class BipolarSigmoid(nn.Module):
    def forward(self, x):
        return 2 * torch.sigmoid(x) - 1


def make_activation(name):
    return {"relu": nn.ReLU, "clipped-relu": lambda: nn.Hardtanh(0.0, 1.0),
            "sigmoid": nn.Sigmoid, "bipolar-sigmoid": BipolarSigmoid,
            "tanh": nn.Tanh}[name]()


class ChessMLP(nn.Module):
    def __init__(self, activation, bigger=False):
        super().__init__()
        self.fc1 = nn.Linear(384, 72, bias=False)
        self.fc2 = nn.Linear(72, 32, bias=False)
        self.fc3 = nn.Linear(32, 16 if bigger else 1, bias=False)
        self.fc4 = nn.Linear(16, 1, bias=False) if bigger else None
        self.activation = make_activation(activation)

    def forward(self, x):
        x = x.flatten(1).to(dtype=self.fc1.weight.dtype)
        x = self.activation(self.fc1(x))
        x = self.activation(self.fc2(x))
        x = self.fc3(x)
        if self.fc4 is not None:
            x = self.fc4(self.activation(x))
        return x.squeeze(-1)


class ChessCNN(nn.Module):
    def __init__(self, depth, activation):
        super().__init__()
        self.convs = nn.ModuleList([
            nn.Conv2d(6 if i == 0 else 16, 16, 3, padding=1, bias=False)
            for i in range(depth)
        ])
        self.fc1 = nn.Linear(1024, 24, bias=False)
        self.fc2 = nn.Linear(24, 1, bias=False)
        self.activation = make_activation(activation)

    def forward(self, x):
        x = x.permute(0, 3, 1, 2).contiguous().to(dtype=self.fc1.weight.dtype)
        for conv in self.convs:
            x = self.activation(conv(x))
        x = x.permute(0, 2, 3, 1).contiguous().flatten(1)
        return self.fc2(self.activation(self.fc1(x))).squeeze(-1)


def load_checkpoint(path, activation, requested_model="auto"):
    metadata_path = path.with_suffix(".json")
    metadata = json.loads(metadata_path.read_text()) if metadata_path.is_file() else {}
    if not isinstance(metadata, dict):
        raise ValueError("Checkpoint metadata must be a JSON object")
    state = torch.load(path, map_location="cpu", weights_only=True)
    if isinstance(state, dict):
        for key in ("model_state_dict", "state_dict"):
            if key in state and isinstance(state[key], dict):
                state = state[key]
                break
    if not isinstance(state, dict) or not state or not all(
            isinstance(k, str) and isinstance(v, torch.Tensor) for k, v in state.items()):
        raise ValueError("Expected an FP32 state_dict checkpoint from the training script")
    for prefix in ("module.", "_orig_mod."):
        if all(k.startswith(prefix) for k in state):
            state = {k[len(prefix):]: v for k, v in state.items()}
    if not all(v.is_floating_point() for v in state.values()):
        raise ValueError("This inspector needs floating-point weights; INT8 NPU exports need their quantization scales")
    conv_keys = [k for k in state if k.startswith("convs.") and k.endswith(".weight")]
    inferred = ("cnn" if len(conv_keys) == 3 else "cnn-max" if len(conv_keys) == 4
                else "mlp-bigger" if "fc4.weight" in state and not conv_keys
                else "mlp" if "fc3.weight" in state and not conv_keys else None)
    if inferred is None:
        raise ValueError("Unknown architecture; supported checkpoints are MLP, MLP-bigger, CNN, and CNN-max")
    if requested_model != "auto" and requested_model != inferred:
        raise ValueError(f"Checkpoint is {inferred}; --model requests {requested_model}")
    if inferred in ("mlp", "mlp-bigger"):
        model = ChessMLP(activation, bigger=inferred == "mlp-bigger")
    else:
        model = ChessCNN(len(conv_keys), activation)
    try:
        model.load_state_dict(state, strict=True)
    except RuntimeError as exc:
        raise ValueError("Checkpoint dimensions differ from the supplied model presets") from exc
    return model.eval(), metadata, inferred


def encode_board(board):
    x = np.zeros((8, 8, 6), dtype=np.int8)
    for square, piece in board.piece_map().items():
        row = chess.square_rank(square)
        if board.turn == chess.BLACK:
            row = 7 - row
        sign = 1 if piece.color == board.turn else -1
        magnitude = 2 if piece.piece_type == chess.KING and board.has_castling_rights(piece.color) else 1
        x[row, chess.square_file(square), PIECE_TYPES.index(piece.piece_type)] = sign * magnitude
    return x


def parse_position(row, args):
    if row.get("cp") in (None, "") or row.get("mate") not in (None, "", "null", "None"):
        return None
    try:
        depth = row.get("depth")
        if depth not in (None, "") and int(depth) < args.min_depth:
            return None
        board = chess.Board(row["fen"])
        if not board.is_valid():
            return None
        cp = float(row["cp"])
        if not math.isfinite(cp):
            return None
        pov = row.get("score_pov") or args.score_pov
        if pov not in ("white", "stm"):
            raise ValueError("score_pov must be white or stm")
        reference_cp = -cp if pov == "white" and board.turn == chess.BLACK else cp
        encoded = encode_board(board)
        digest = hashlib.blake2b(encoded.tobytes(), digest_size=16,
                                 key=args.split_seed.to_bytes(8, "little")).digest()
        if args.partition == "validation" and int.from_bytes(digest[:8], "little") / 2**64 >= args.val_fraction:
            return None
        target_code = max(-127, min(127, round(reference_cp / args.cp_per_unit)))
        return {"fen": board.fen(), "board": board, "encoded": encoded,
                "digest": digest, "depth": depth, "reference_cp": reference_cp,
                "target_cp": target_code * args.cp_per_unit,
                "reference_clipped": abs(reference_cp) > 127 * args.cp_per_unit,
                "source_row": row.get("source_row", "")}
    except (ValueError, TypeError, KeyError, OverflowError):
        return None


def request_rows(args, offset, length):
    url = "https://datasets-server.huggingface.co/rows?" + urlencode({
        "dataset": args.dataset, "config": args.config, "split": args.split,
        "offset": offset, "length": length,
    })
    for attempt in range(3):
        try:
            with urlopen(Request(url, headers={"User-Agent": "chess-model-inspector/1.0"}),
                         timeout=args.timeout) as response:
                payload = json.load(response)
            if not isinstance(payload, dict) or not isinstance(payload.get("rows"), list):
                raise ValueError("Unexpected Dataset Viewer response")
            return payload
        except HTTPError as exc:
            if exc.code not in (429, 500, 502, 503, 504) or attempt == 2:
                raise RuntimeError(f"Dataset Viewer HTTP {exc.code}; check dataset/config/split or use --positions CSV") from exc
        except (URLError, TimeoutError, OSError) as exc:
            if attempt == 2:
                raise RuntimeError(f"Dataset request failed: {exc}. You can use --positions CSV offline") from exc
        print(f"Dataset read retry {attempt + 1}/2...", file=sys.stderr, flush=True)
        time.sleep(2**attempt)


def sample_hf(args, rng):
    info = request_rows(args, 0, 1)
    total = int(info.get("num_rows_total", 0))
    if not total or info.get("partial"):
        raise ValueError("The viewer does not report complete row coverage; use a local --positions CSV")
    print(f"Sampling across {total:,} rows in {args.dataset} ({args.config}/{args.split}).", flush=True)
    chosen, seen = [], set()
    for _ in range(args.max_requests):
        offset = rng.randrange(total)
        payload = request_rows(args, offset, min(100, total - offset))
        rows = list(payload["rows"])
        rng.shuffle(rows)
        for item in rows:
            if item.get("truncated_cells"):
                continue
            row = dict(item["row"])
            row["source_row"] = item.get("row_idx", "")
            position = parse_position(row, args)
            if position is None or position["digest"] in seen:
                continue
            seen.add(position["digest"])
            chosen.append(position)
            print(f"Selected {len(chosen)}/{args.count}: row {position['source_row']:,}", flush=True)
            break  # One example per random window, rather than ten neighboring rows.
        if len(chosen) == args.count:
            return chosen
    raise ValueError(f"Found only {len(chosen)} eligible positions; increase --max-requests or use --partition all")


def sample_csv(args, rng):
    # Bottom-k deterministic random priorities sample unique inputs with O(count)
    # memory, even when the CSV is large or contains duplicates. Print selected
    # rows in file order so a ten-position export replays in exactly that order.
    selected = {}
    sample_key = rng.getrandbits(128).to_bytes(16, "little")
    with args.positions.open(newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle)
        if not {"fen", "cp"}.issubset(reader.fieldnames or []):
            raise ValueError("Positions CSV needs fen,cp columns; optional depth,score_pov,mate")
        for order, row in enumerate(reader):
            position = parse_position(row, args)
            if position is None or position["digest"] in selected:
                continue
            priority = int.from_bytes(hashlib.blake2b(position["encoded"].tobytes(),
                                                      key=sample_key, digest_size=16).digest(), "little")
            entry = (priority, order, position)
            if len(selected) < args.count:
                selected[position["digest"]] = entry
            else:
                worst = max(selected, key=lambda digest: selected[digest][0])
                if priority < selected[worst][0]:
                    del selected[worst]
                    selected[position["digest"]] = entry
    if len(selected) < args.count:
        raise ValueError(f"CSV has only {len(selected)} eligible unique positions; reduce --count or use --partition all")
    return [entry[2] for entry in sorted(selected.values(), key=lambda entry: entry[1])]


@torch.inference_mode()
def evaluate_positions(model, positions, args):
    x = torch.from_numpy(np.stack([p["encoded"] for p in positions])).to(args.device)
    native_prediction = model(x).cpu()
    predictions = native_prediction.to(torch.float64)
    if not torch.isfinite(predictions).all():
        raise ValueError("Checkpoint produced non-finite predictions")
    # Match evaluate() in the trainer: round at the model output's native dtype.
    codes = (native_prediction * 127).round().clamp(-127, 127).to(torch.int16)
    for position, normalized, code in zip(positions, predictions.tolist(), codes.tolist()):
        predicted_cp = code * args.cp_per_unit
        position.update(predicted_cp=predicted_cp, prediction_fp32_cp=normalized * 127 * args.cp_per_unit,
                        output_code=code, error_cp=predicted_cp - position["reference_cp"],
                        target_error_cp=predicted_cp - position["target_cp"])
    return positions


def print_results(positions, args):
    print("\nAll scores favor the SIDE TO MOVE; positive error means the model is too optimistic.")
    print(f"Output scale: {args.cp_per_unit:g} cp/count; range +/-{127 * args.cp_per_unit:g} cp.")
    print("FP32 weights; only the final output is rounded/clipped to INT8.\n")
    print(f"{'#':>3} {'Turn':>5} {'Depth':>5} {'Reference':>11} {'Target':>10} {'Model':>10} {'Error':>10} {'Abs error':>10}")
    for i, p in enumerate(positions, 1):
        side = "White" if p["board"].turn else "Black"
        print(f"{i:3} {side:>5} {str(p['depth'] or '-'):>5} {p['reference_cp']:+11.1f} "
              f"{p['target_cp']:+10.1f} {p['predicted_cp']:+10.1f} {p['error_cp']:+10.1f} {abs(p['error_cp']):10.1f}")
    print("Reference = original dataset cp; Target = the rounded/clipped label used in training.")
    for i, p in enumerate(positions, 1):
        print(f"\nPosition {i}/{len(positions)} | {'White' if p['board'].turn else 'Black'} to move")
        print(f"FEN: {p['fen']}")
        if args.boards:
            # Standard board orientation, White at the bottom; unrelated to input rank flipping.
            for rank in range(7, -1, -1):
                print(f"{rank + 1} " + " ".join(p['board'].piece_at(chess.square(file, rank)).symbol()
                      if p['board'].piece_at(chess.square(file, rank)) else "." for file in range(8)))
            print("  a b c d e f g h")
        print(f"Reference {p['reference_cp']:+.1f} cp | Model {p['predicted_cp']:+.1f} cp | "
              f"Absolute error {abs(p['error_cp']):.1f} cp")
        print(f"FP32 prediction {p['prediction_fp32_cp']:+.1f} cp | INT8 code {p['output_code']:+d} | "
              f"Error against training target {p['target_error_cp']:+.1f} cp")
        if p["reference_clipped"]:
            print(f"Reference exceeds the output range; training target was clipped to {p['target_cp']:+.1f} cp.")
    raw = [abs(p["error_cp"]) for p in positions]
    target = [abs(p["target_error_cp"]) for p in positions]
    n = len(positions)
    print(f"\nSummary of {n} inspected positions (not a full validation benchmark):")
    print(f"  MAE vs original reference: {sum(raw) / n:.1f} cp; worst: {max(raw):.1f} cp")
    print(f"  MAE vs training target:    {sum(target) / n:.1f} cp; worst: {max(target):.1f} cp")
    print(f"  INT8 RMSE vs target:       {math.sqrt(sum(e * e for e in target) / n):.1f} cp")
    mse = sum(((p["prediction_fp32_cp"] - p["target_cp"]) / (127 * args.cp_per_unit))**2 for p in positions) / n
    print(f"  Normalized FP32 MSE:       {mse:.6f} (same definition as trainer Val MSE)")


def save_csv(path, positions):
    fields = ("fen", "cp", "score_pov", "depth", "source_row", "reference_stm_cp",
              "training_target_cp", "prediction_fp32_cp", "prediction_int8_cp",
              "output_code", "error_cp", "abs_error_cp", "target_error_cp", "reference_clipped")
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields)
        writer.writeheader()
        for p in positions:
            writer.writerow(dict(fen=p["fen"], cp=p["reference_cp"] * (1 if p["board"].turn else -1),
                                 score_pov="white", depth=p["depth"], source_row=p["source_row"],
                                 reference_stm_cp=p["reference_cp"], training_target_cp=p["target_cp"],
                                 prediction_fp32_cp=p["prediction_fp32_cp"], prediction_int8_cp=p["predicted_cp"],
                                 output_code=p["output_code"], error_cp=p["error_cp"],
                                 abs_error_cp=abs(p["error_cp"]), target_error_cp=p["target_error_cp"],
                                 reference_clipped=p["reference_clipped"]))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("checkpoint", type=Path)
    parser.add_argument("--count", type=int, default=10)
    parser.add_argument("--activation", choices=ACTIVATIONS, default="relu")
    parser.add_argument("--model", choices=("auto", "mlp", "mlp-bigger", "cnn", "cnn-max"), default="auto")
    parser.add_argument("--positions", type=Path, help="Use labeled CSV instead of Hugging Face")
    parser.add_argument("--output-csv", type=Path, help="Save scores AND replayable reference positions")
    parser.add_argument("--seed", type=int, help="Reproduce sampling; otherwise use a new random seed")
    parser.add_argument("--partition", choices=("validation", "all"), default="validation")
    parser.add_argument("--split-seed", type=int, default=None)
    parser.add_argument("--val-fraction", type=float, default=None)
    parser.add_argument("--cp-per-unit", type=float, default=None)
    parser.add_argument("--score-pov", choices=("white", "stm"), default=None)
    parser.add_argument("--min-depth", type=int, default=12)
    parser.add_argument("--dataset", default=None)
    parser.add_argument("--config", default=None)
    parser.add_argument("--split", default=None)
    parser.add_argument("--max-requests", type=int, default=None)
    parser.add_argument("--timeout", type=float, default=30)
    parser.add_argument("--device", choices=("cpu", "cuda"), default="cpu")
    parser.add_argument("--no-boards", action="store_false", dest="boards")
    args = parser.parse_args(argv)
    if not args.checkpoint.is_file():
        parser.error(f"Checkpoint not found: {args.checkpoint}")
    if args.count < 1 or args.min_depth < 0 or not math.isfinite(args.timeout) or args.timeout <= 0:
        parser.error("count/timeout must be positive and min-depth must be nonnegative")
    if args.positions is not None and not args.positions.is_file():
        parser.error(f"Positions CSV not found: {args.positions}")
    if args.output_csv is not None and args.output_csv.resolve() in {
            args.checkpoint.resolve(), args.checkpoint.with_suffix('.json').resolve(),
            *([args.positions.resolve()] if args.positions is not None else [])}:
        parser.error("output-csv must differ from the checkpoint, its metadata, and the input CSV")
    try:
        torch.set_num_threads(min(4, torch.get_num_threads()))
        model, metadata, name = load_checkpoint(args.checkpoint, args.activation, args.model)
        training, output = metadata.get("training", {}), metadata.get("output", {})
        hf = training.get("huggingface", {})
        args.cp_per_unit = args.cp_per_unit if args.cp_per_unit is not None else float(output.get("cp_per_unit", 10))
        if not math.isfinite(args.cp_per_unit) or args.cp_per_unit <= 0:
            raise ValueError("cp-per-unit must be positive and finite")
        if output.get("cp_per_unit") is not None and not math.isclose(args.cp_per_unit, float(output["cp_per_unit"])):
            raise ValueError("--cp-per-unit differs from the checkpoint metadata")
        args.split_seed = args.split_seed if args.split_seed is not None else int(training.get("seed", 42))
        args.val_fraction = args.val_fraction if args.val_fraction is not None else float(hf.get("validation_fraction", 0.1))
        if not 0 <= args.split_seed < 2**32 or not 0 < args.val_fraction < 1:
            raise ValueError("split-seed must fit uint32; val-fraction must lie between 0 and 1")
        args.score_pov = args.score_pov or training.get("score_pov_in_source", "white")
        args.dataset = args.dataset or hf.get("dataset", DEFAULT_DATASET)
        args.config = args.config or hf.get("config") or "default"
        args.split = args.split or hf.get("split", "train")
        args.max_requests = args.max_requests if args.max_requests is not None else max(100, args.count * 10)
        if args.max_requests < 1:
            raise ValueError("max-requests must be positive")
        if args.device == "cuda" and not torch.cuda.is_available():
            raise ValueError("CUDA is unavailable; omit --device cuda to inspect on CPU")
        model = model.to(args.device)
        seed = args.seed if args.seed is not None else random.SystemRandom().randrange(2**32)
        rng = random.Random(seed)
        print(f"Checkpoint: {args.checkpoint}\nArchitecture: {name}; hidden activation: {args.activation}; device: {args.device}")
        print("Activation is selected by --activation; checkpoint weights do not encode it.")
        if args.partition == "validation":
            print(f"Using validation hash partition: split seed {args.split_seed}, fraction {args.val_fraction:g}.")
            if not metadata:
                print(f"No sidecar metadata: using the selected split settings and {args.cp_per_unit:g} cp/count.")
        print(f"Sampling seed: {seed}", flush=True)
        positions = sample_csv(args, rng) if args.positions else sample_hf(args, rng)
        evaluate_positions(model, positions, args)
        print_results(positions, args)
        if args.output_csv:
            save_csv(args.output_csv, positions)
            print(f"\nSaved replayable positions and scores: {args.output_csv}")
    except (ValueError, RuntimeError, OSError, json.JSONDecodeError) as exc:
        parser.exit(1, f"Error: {exc}\n")


if __name__ == "__main__":
    main()
