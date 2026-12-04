"""Stream Hugging Face chess rows into the existing FP32 evaluator.

Keep chess_fp32_model.py beside this file. Install dependencies:
    python -m pip install datasets torch numpy python-chess
Run:
    python train_chess_hf.py --positions-per-epoch 1000000 --epochs 20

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
from pathlib import Path

import chess
import numpy as np
import torch
from torch.utils.data import DataLoader, IterableDataset, TensorDataset

from chess_fp32_model import (
    ChessMLP,
    checkpoint_metadata,
    encode_board,
    evaluate,
    make_target,
)


def encode_record(row, args):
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
        x.tobytes(),
        digest_size=16,
        key=args.seed.to_bytes(8, "little", signed=False),
    ).digest()
    return x, np.float32(target), digest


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
    inputs, labels, seen = [], [], set()
    for scanned, row in enumerate(source, 1):
        result = encode_record(row, args)
        if result is not None:
            x, target, digest = result
            if is_validation(digest, args.val_fraction) and digest not in seen:
                seen.add(digest)
                inputs.append(x)
                labels.append(target)
                if len(inputs) >= args.validation_size:
                    break
        if scanned >= args.validation_scan_limit:
            break
    if not inputs:
        raise ValueError(
            "No validation rows found; check the dataset schema/filters or raise --validation-scan-limit"
        )
    print(f"Cached {len(inputs):,} fixed validation positions", flush=True)
    return TensorDataset(
        torch.from_numpy(np.stack(inputs)),
        torch.from_numpy(np.asarray(labels, dtype=np.float32)),
    )


def train(source, args):
    """Train from a re-iterable HF stream; also usable with a local test stream."""
    torch.manual_seed(args.seed)
    device_name = (
        ("cuda" if torch.cuda.is_available() else "cpu")
        if args.device == "auto"
        else args.device
    )
    if device_name == "cuda" and not torch.cuda.is_available():
        raise RuntimeError("CUDA requested but unavailable")
    device = torch.device(device_name)
    val_ds = collect_validation(source, args)
    # Buffer shuffling belongs to HF. DataLoader(shuffle=True) cannot shuffle an iterable.
    loader_options = dict(
        batch_size=args.batch_size, num_workers=0, pin_memory=device.type == "cuda"
    )
    train_loader = DataLoader(ChessStream(source, args), **loader_options)
    val_loader = DataLoader(val_ds, **loader_options)
    model = ChessMLP().to(device)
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
                print(f"Epoch {epoch + 1}: trained {count:,} positions", flush=True)
            if count >= args.positions_per_epoch:
                break
        if not count:
            raise ValueError(
                "No training rows; check cp/fen fields, filters and split settings"
            )
        val_loss, val_mae_cp = evaluate(model, val_loader, device, args.cp_per_unit)
        if not math.isfinite(val_loss):
            raise RuntimeError("Non-finite validation loss")
        print(
            f"Epoch {epoch + 1}/{args.epochs} | Rows {count:,} | "
            f"Train MSE {total_loss / count:.6f} | Val MSE {val_loss:.6f} | "
            f"INT8 MAE {val_mae_cp:.1f} cp",
            flush=True,
        )
        if val_loss < best_loss:
            best_loss, stale_epochs = val_loss, 0
            torch.save(
                {
                    name: value.detach().cpu()
                    for name, value in model.state_dict().items()
                },
                args.output,
            )
            args.data = "hf://datasets/" + args.dataset
            metadata = checkpoint_metadata(
                args,
                epoch + 1,
                val_loss,
                val_mae_cp,
                {"train": count, "validation": len(val_ds)},
            )
            metadata["training"]["huggingface"] = {
                "dataset": args.dataset,
                "config": args.config,
                "split": args.split,
                "revision": args.revision,
                "streaming": True,
                "positions_per_epoch": args.positions_per_epoch,
                "shuffle_buffer": args.shuffle_buffer,
                "validation_fraction": args.val_fraction,
                "validation_size_actual": len(val_ds),
                "split_rule": "hash actual encoded input; exclude entire validation partition from training",
            }
            args.output.with_suffix(".json").write_text(
                json.dumps(metadata, indent=2) + "\n", encoding="utf-8"
            )
            print("Saved best FP32 checkpoint", flush=True)
        else:
            stale_epochs += 1
            if args.patience and stale_epochs >= args.patience:
                print("Stopped after validation stopped improving", flush=True)
                break
    print(f"Saved weights: {args.output}")
    print(f"Saved metadata: {args.output.with_suffix('.json')}")


def parse_args():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument(
        "--dataset", default="mateuszgrzyb/lichess-stockfish-normalized"
    )
    parser.add_argument("--config", default=None)
    parser.add_argument("--split", default="train")
    parser.add_argument(
        "--revision",
        default="main",
        help="Use a Hub commit hash to pin the source version",
    )
    parser.add_argument("--positions-per-epoch", type=int, default=1_000_000)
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
    parser.add_argument("--output", type=Path, default=Path("chess_hf_fp32.pt"))
    args = parser.parse_args()
    for name in (
        "positions_per_epoch",
        "validation_size",
        "validation_scan_limit",
        "shuffle_buffer",
        "epochs",
        "batch_size",
    ):
        if getattr(args, name) < 1:
            parser.error(f"--{name.replace('_', '-')} must be positive")
    if not 0 < args.val_fraction < 1 or not 0 <= args.seed < 2**32:
        parser.error("val-fraction must be between 0 and 1; seed must fit uint32")
    if not math.isfinite(args.cp_per_unit) or args.cp_per_unit <= 0:
        parser.error("cp-per-unit must be finite and positive")
    if (
        not math.isfinite(args.lr)
        or args.lr <= 0
        or args.patience < 0
        or args.min_depth < 0
    ):
        parser.error(
            "lr must be finite and positive; patience and min-depth must be nonnegative"
        )
    if args.output.suffix.lower() != ".pt":
        parser.error("--output must end in .pt")
    return args


def main():
    from datasets import load_dataset

    args = parse_args()
    # No split='train[:N]' or list(source): the source remains a lazy iterable.
    source = load_dataset(
        args.dataset,
        name=args.config,
        split=args.split,
        revision=args.revision,
        streaming=True,
    )
    if source.column_names is not None and not {"fen", "cp"}.issubset(
        source.column_names
    ):
        raise ValueError(
            f"Dataset needs fen and cp columns; found {source.column_names}"
        )
    source = source.shuffle(seed=args.seed, buffer_size=args.shuffle_buffer)
    train(source, args)


if __name__ == "__main__":
    main()
