"""Stream Hugging Face chess rows into the existing FP32 evaluator.

Keep chess_fp32_model.py beside this file. Install dependencies:
    python -m pip install datasets torch numpy python-chess
Run:
    python train_chess_hf.py --positions-per-epoch 1000000 --epochs 20
    python train_chess_hf.py --model cnn-max --device cuda --epochs 20

Model choices: mlp, mlp-bigger (384 -> 72 -> 32 -> 16 -> 1), cnn, cnn-max.
CNN checkpoints use separate default names and must start with fresh weights.
--init-from can fine-tune a checkpoint of the SAME model type; it is not exact
optimizer/stream resumption.

Rows must contain fen and cp (centipawns); depth and mate are optional.
Default example dataset: mateuszgrzyb/lichess-stockfish-normalized.
Default cp labels favor White; use --score-pov stm for side-to-move labels.

Only a shuffle buffer, Parquet reader buffers, batches and a bounded validation
set are held in memory. There is no dataset-wide list or unbounded dedup set.
One epoch is --positions-per-epoch usable training rows, not the whole Hub split.
The fixed validation set is selected from an input-hash partition; all rows in
that partition are excluded from training, including duplicate encoded inputs.

Streaming shuffle is approximate. Prefer datasets with one reliable score per
position: this loader does not aggregate raw MultiPV rows into a best-move score.
The example dataset describes its deduplication in its dataset card:
https://huggingface.co/datasets/mateuszgrzyb/lichess-stockfish-normalized
API documentation: https://huggingface.co/docs/datasets/stream
"""

import argparse
import hashlib
import json
import math
import random
from pathlib import Path

import chess
import numpy as np
import torch
from torch.utils.data import DataLoader, IterableDataset, TensorDataset

from chess_fp32_model import (
    MODEL_NAMES, SCORE_LIMIT, WEIGHT_RAM_BYTES, build_model, checkpoint_metadata, default_output,
    encode_board, load_initial_weights, make_target, validate_init_from,
    weight_storage,
)


def encode_record(row, args, *, include_reference=False):
    """Return (INT8 input, normalized target, stable digest), or skip a bad row."""
    if row.get("cp") is None or row.get("mate") is not None:
        return None
    try:
        depth = row.get("depth")
        if depth not in (None, "") and int(depth) < args.min_depth:
            return None
        fen = row["fen"]
        if not isinstance(fen, str) or not fen.strip():
            return None
        board = chess.Board(fen)
        if not board.is_valid():
            return None
        target, _ = make_target(row["cp"], board.turn, args.score_pov, args.cp_per_unit)
        x = encode_board(board)
    except (KeyError, ValueError, TypeError, OverflowError):
        return None
    digest = hashlib.blake2b(
        x.tobytes(), digest_size=16,
        key=args.seed.to_bytes(8, "little", signed=False),
    ).digest()
    result = (x, np.float32(target), digest)
    if include_reference:
        reference = float(row["cp"])
        if args.score_pov == "white" and board.turn == chess.BLACK:
            reference = -reference
        return (*result, reference)
    return result


def is_validation(digest, fraction):
    return int.from_bytes(digest[:8], "little") / 2**64 < fraction


class ChessStream(IterableDataset):
    def __init__(self, source, args):
        super().__init__()
        self.source, self.args = source, args

    def __iter__(self):
        # The supplied loader uses one worker, so this iterator has one owner.
        for row in self.source:
            result = encode_record(row, self.args)
            if result is None:
                continue
            x, target, digest = result
            if is_validation(digest, self.args.val_fraction):
                continue
            yield torch.from_numpy(x), torch.tensor(target, dtype=torch.float32)


def collect_validation(source, args):
    """Cache a small, fixed validation sample, never the entire remote dataset."""
    source.set_epoch(0)
    inputs, labels, references, fens, seen = [], [], [], [], set()
    for scanned, row in enumerate(source, 1):
        result = encode_record(row, args, include_reference=True)
        if result is not None:
            x, target, digest, reference = result
            if is_validation(digest, args.val_fraction) and digest not in seen:
                seen.add(digest)
                inputs.append(x)
                labels.append(target)
                references.append(reference)
                fens.append(row["fen"])
                if len(inputs) >= args.validation_size:
                    break
        if scanned >= args.validation_scan_limit:
            break
    if not inputs:
        raise ValueError("No validation rows found; check the dataset schema/filters or raise --validation-scan-limit")
    print(f"Cached {len(inputs):,} fixed validation positions", flush=True)
    boards = torch.from_numpy(np.stack(inputs))
    # Plane order is king, queen, rook, bishop, knight, pawn.
    material = boards.sum(dim=(1, 2)) @ torch.tensor([0, 900, 500, 330, 320, 100])
    return TensorDataset(boards, torch.tensor(labels, dtype=torch.float32),
                         torch.tensor(references, dtype=torch.float64), material), fens


@torch.no_grad()
def evaluate_validation(model, loader, device, cp_per_unit):
    model.eval()
    squared_error, code_error = 0.0, 0.0
    predictions = []
    raw_predictions = []
    for boards, targets, _, _ in loader:
        prediction = model(boards.to(device, non_blocking=True))
        targets = targets.to(device, non_blocking=True)
        squared_error += (prediction - targets).square().sum().item()
        codes = (prediction * SCORE_LIMIT).round().clamp(-SCORE_LIMIT, SCORE_LIMIT)
        code_error += (codes - (targets * SCORE_LIMIT).round()).abs().sum().item()
        predictions.append(codes.cpu().double() * cp_per_unit)
        raw_predictions.append(prediction.cpu().double() * (SCORE_LIMIT * cp_per_unit))
    predictions = torch.cat(predictions)
    _, _, references, material = loader.dataset.tensors
    eligible = references.abs() <= SCORE_LIMIT * cp_per_unit
    count = len(references)
    in_range = eligible.sum().item()
    model_errors = (predictions - references).abs()
    fp32_errors = (torch.cat(raw_predictions) - references).abs()
    material_errors = (material - references).abs()
    stats = {
        "count_in_range": in_range,
        "count_excluded": count - in_range,
        "model_mae_cp": model_errors[eligible].mean().item() if in_range else None,
        "fp32_mae_cp": fp32_errors[eligible].mean().item() if in_range else None,
        "material_mae_cp": material_errors[eligible].mean().item() if in_range else None,
    }
    return squared_error / count, code_error * cp_per_unit / count, predictions, stats


def print_validation_sample(dataset, fens, predictions, indices):
    if not indices:
        return
    _, _, references, material = dataset.tensors
    print("Fixed in-range sample (cp, side to move)")
    print(" Reference      Model   Material  Model |err|  Material |err|  FEN")
    for i in indices:
        ref, pred, base = references[i].item(), predictions[i].item(), material[i].item()
        print(f"{ref:+10.1f} {pred:+10.1f} {base:+10.1f} "
              f"{abs(pred - ref):12.1f} {abs(base - ref):15.1f}  {fens[i]}", flush=True)


def train(source, args):
    """Train from a re-iterable HF stream; also usable with a local test stream."""
    torch.manual_seed(args.seed)
    device_name = ("cuda" if torch.cuda.is_available() else "cpu") if args.device == "auto" else args.device
    if device_name == "cuda" and not torch.cuda.is_available():
        raise RuntimeError("CUDA requested but unavailable")
    device = torch.device(device_name)
    model = build_model(getattr(args, "model", "mlp")).to(device)
    load_initial_weights(model, getattr(args, "init_from", None), device, args.cp_per_unit)
    storage = weight_storage(model)
    print(f"Model {model.model_name}: {storage['int8_weights_8x8_tiled_bytes']:,} / "
          f"{WEIGHT_RAM_BYTES:,} padded INT8 weight bytes", flush=True)
    val_ds, val_fens = collect_validation(source, args)
    eligible = (val_ds.tensors[2].abs() <= SCORE_LIMIT * args.cp_per_unit).nonzero().flatten().tolist()
    sample_count = min(getattr(args, "validation_examples", 5), len(eligible))
    sample_indices = random.Random(args.seed).sample(eligible, sample_count)
    # Buffer shuffling belongs to HF. DataLoader(shuffle=True) cannot shuffle an iterable.
    loader_options = dict(batch_size=args.batch_size, num_workers=0,
                          pin_memory=device.type == "cuda")
    train_loader = DataLoader(ChessStream(source, args), **loader_options)
    val_loader = DataLoader(val_ds, **loader_options)
    optimizer = torch.optim.AdamW(model.parameters(), lr=args.lr, weight_decay=1e-4)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    best_loss, stale_epochs = math.inf, 0

    for epoch in range(args.epochs):
        # HF adds epoch to the shuffle seed, changing shard order and buffer order.
        source.set_epoch(epoch)
        model.train()
        count, total_loss = 0, 0.0
        for boards, targets in train_loader:
            remaining = args.positions_per_epoch - count
            boards = boards[:remaining].to(device, non_blocking=True)
            targets = targets[:remaining].to(device, non_blocking=True)
            optimizer.zero_grad(set_to_none=True)
            loss = (model(boards) - targets).square().mean()
            if not torch.isfinite(loss):
                raise RuntimeError("Non-finite training loss")
            loss.backward()
            optimizer.step()
            previous = count
            count += targets.numel()
            total_loss += loss.item() * targets.numel()
            if count // 50_000 > previous // 50_000:
                print(f"Epoch {epoch+1}: trained {count:,} positions", flush=True)
            if count >= args.positions_per_epoch:
                break
        if not count:
            raise ValueError("No training rows; check cp/fen fields, filters and split settings")
        val_loss, val_mae_cp, predictions, stats = evaluate_validation(
            model, val_loader, device, args.cp_per_unit)
        if not math.isfinite(val_loss):
            raise RuntimeError("Non-finite validation loss")
        print(f"Epoch {epoch+1}/{args.epochs} | Rows {count:,} | "
              f"Train MSE {total_loss/count:.6f} | Val MSE {val_loss:.6f} | "
              f"INT8 MAE {val_mae_cp:.1f} cp", flush=True)
        in_range = stats["count_in_range"]
        if in_range:
            print(f"In-range MAE vs raw cp ({in_range:,}/{len(val_ds):,} positions) | "
                  f"FP32 {stats['fp32_mae_cp']:.1f} cp | "
                  f"INT8 {stats['model_mae_cp']:.1f} cp | "
                  f"Material {stats['material_mae_cp']:.1f} cp", flush=True)
        else:
            print("In-range MAE unavailable: all reference scores exceed the output range", flush=True)
        print_validation_sample(val_ds, val_fens, predictions, sample_indices)
        if val_loss < best_loss:
            best_loss, stale_epochs = val_loss, 0
            torch.save({name: value.detach().cpu() for name, value in model.state_dict().items()}, args.output)
            args.data = "hf://datasets/" + args.dataset
            metadata = checkpoint_metadata(args, epoch + 1, val_loss, val_mae_cp,
                                           {"train": count, "validation": len(val_ds)}, model=model)
            metadata["training"]["validation_in_range"] = stats
            metadata["training"]["huggingface"] = {
                "dataset": args.dataset, "config": args.config, "split": args.split,
                "revision": args.revision, "streaming": True,
                "positions_per_epoch": args.positions_per_epoch,
                "shuffle_buffer": args.shuffle_buffer,
                "validation_fraction": args.val_fraction,
                "validation_size_actual": len(val_ds),
                "split_rule": "hash actual encoded input; exclude entire validation partition from training",
            }
            args.output.with_suffix(".json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
            print("Saved best FP32 checkpoint", flush=True)
        else:
            stale_epochs += 1
            if args.patience and stale_epochs >= args.patience:
                print("Stopped after validation stopped improving", flush=True)
                break
    print(f"Saved weights: {args.output}")
    print(f"Saved metadata: {args.output.with_suffix('.json')}")


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--model", choices=MODEL_NAMES, default="mlp")
    parser.add_argument("--init-from", type=Path, default=None,
                        help="Load matching weights; optimizer, epoch and stream counters restart")
    parser.add_argument("--dataset", default="mateuszgrzyb/lichess-stockfish-normalized")
    parser.add_argument("--config", default=None)
    parser.add_argument("--split", default="train")
    parser.add_argument("--revision", default="main", help="Use a Hub commit hash to pin the source version")
    parser.add_argument("--positions-per-epoch", type=int, default=1_000_000)
    parser.add_argument("--validation-examples", type=int, default=5,
                        help="Fixed in-range validation positions to print each epoch; 0 disables")
    parser.add_argument("--validation-size", type=int, default=5000)
    parser.add_argument("--validation-scan-limit", type=int, default=1_000_000)
    parser.add_argument("--shuffle-buffer", type=int, default=10_000)
    parser.add_argument("--min-depth", type=int, default=12)
    parser.add_argument("--score-pov", choices=("white", "stm"), default="white")
    parser.add_argument("--cp-per-unit", type=float, default=10.0)
    parser.add_argument("--val-fraction", type=float, default=0.1)
    parser.add_argument("--epochs", type=int, default=20)
    parser.add_argument("--batch-size", type=int, default=1024)
    parser.add_argument("--lr", type=float, default=1e-3)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--patience", type=int, default=5)
    parser.add_argument("--device", choices=("auto", "cpu", "cuda"), default="auto")
    parser.add_argument("--output", type=Path, default=None,
                        help="Checkpoint path; default is distinct for each model")
    args = parser.parse_args()
    if args.output is None:
        args.output = default_output(args.model, streaming=True)
    validate_init_from(args, parser)
    for name in ("positions_per_epoch", "validation_size", "validation_scan_limit",
                 "shuffle_buffer", "epochs", "batch_size"):
        if getattr(args, name) < 1:
            parser.error(f"--{name.replace('_', '-')} must be positive")
    if not 0 < args.val_fraction < 1 or not 0 <= args.seed < 2**32:
        parser.error("val-fraction must be between 0 and 1; seed must fit uint32")
    if not math.isfinite(args.cp_per_unit) or args.cp_per_unit <= 0:
        parser.error("cp-per-unit must be finite and positive")
    if not math.isfinite(args.lr) or args.lr <= 0 or args.patience < 0 or args.min_depth < 0:
        parser.error("lr must be finite and positive; patience and min-depth must be nonnegative")
    if args.validation_examples < 0:
        parser.error("validation-examples must be nonnegative")
    if args.output.suffix.lower() != ".pt":
        parser.error("--output must end in .pt")
    return args


def main():
    args = parse_args()
    from datasets import load_dataset
    # No split='train[:N]' or list(source): the source remains a lazy iterable.
    source = load_dataset(args.dataset, name=args.config, split=args.split,
                          revision=args.revision, streaming=True)
    if source.column_names is not None and not {"fen", "cp"}.issubset(source.column_names):
        raise ValueError(f"Dataset needs fen and cp columns; found {source.column_names}")
    source = source.shuffle(seed=args.seed, buffer_size=args.shuffle_buffer)
    train(source, args)


if __name__ == "__main__":
    main()
