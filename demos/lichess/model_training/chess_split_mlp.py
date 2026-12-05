"""Keep chess_split_mlp.py beside this file and run python train_chess_split.py.

Requires torch, numpy, python-chess and datasets. Edit the constants below to
change the run length or learning rate. Each epoch reshuffles and reads up to
POSITIONS_PER_EPOCH training positions. The best validation MSE saves FP32 weights.
"""

import hashlib
from itertools import islice
import math
from pathlib import Path
import random

import chess
import numpy as np
import torch

from chess_split_mlp import (
    BOARD_VALUES,
    CP_PER_UNIT,
    MAX_CP,
    SCORE_LIMIT,
    WIDTHS,
    ChessSplitMLP,
    encode_board,
    to_int8,
)

DATASET = "mateuszgrzyb/lichess-stockfish-normalized"
REVISION = "d83b3256d94a086f074a66db52f3a5b5d4c28847"
CHECKPOINT = Path("chess_split_mlp_fp32_further_training.pt")
EPOCHS = 50
LEARNING_RATE = 1e-4
COSINE_DECAY = True  # decay LR to 1% of LEARNING_RATE over the whole run
BATCH_SIZE = 1024
POSITIONS_PER_EPOCH = 1_000_000
VALIDATION_SIZE = 5_000
VALIDATION_SCAN_ROWS = (
    1_000_000  # source rows scanned for validation, then skipped for training
)
SHUFFLE_BUFFER = 100_000  # larger buffer = better local mixing (costs RAM)
SEED = 42
INIT_FROM = Path("chess_split_mlp_fp32.pt")
RESUME_SKIP_ROWS = 0  # extra source rows to skip so a resumed run sees new data

MATERIAL_VALUES = torch.tensor([0, 900, 500, 330, 320, 100])  # K Q R B N P


def positions(rows):
    """Yield an encoded board, raw side-to-move cp, split hash and FEN."""
    key = SEED.to_bytes(8, "little")
    for row in rows:
        if row.get("cp") is None or row.get("mate") is not None:
            continue
        try:
            depth = row.get("depth")
            if depth not in (None, "") and int(depth) < 12:
                continue
            fen = row["fen"]
            if not isinstance(fen, str) or not fen.strip():
                continue
            board = chess.Board(fen)
            cp_white = float(row["cp"])
        except (KeyError, ValueError, TypeError, OverflowError):
            continue
        if not board.is_valid() or not math.isfinite(cp_white):
            continue

        encoded = encode_board(board)
        planes = encoded[:BOARD_VALUES].reshape(8, 8, 12)
        # Reconstruct the earlier six signed planes to preserve the data split.
        signed = planes[..., :6] - planes[..., 6:]
        digest = hashlib.blake2b(signed.tobytes(), digest_size=16, key=key).digest()
        yield encoded, cp_white if board.turn else -cp_white, digest, fen


def is_validation(digest):
    return int.from_bytes(digest[:8], "little") / 2**64 < 0.1


def fixed_validation(source):
    source.set_epoch(0)
    validation, seen = [], set()
    for record in positions(islice(source, VALIDATION_SCAN_ROWS)):
        digest = record[2]
        if is_validation(digest) and digest not in seen:
            seen.add(digest)
            validation.append(record)
            if len(validation) == VALIDATION_SIZE:
                break
    if not validation:
        raise RuntimeError("No eligible validation positions found")
    return validation


def make_batch(records):
    boards, scores, _, _ = zip(*records)
    targets = [
        max(-SCORE_LIMIT, min(SCORE_LIMIT, round(cp / CP_PER_UNIT))) / SCORE_LIMIT
        for cp in scores
    ]
    return torch.from_numpy(np.stack(boards)), torch.tensor(
        targets, dtype=torch.float32
    )


def train(source):
    if CHECKPOINT.exists():
        raise FileExistsError(
            f"{CHECKPOINT} already exists. Set CHECKPOINT to a new filename."
        )
    CHECKPOINT.parent.mkdir(parents=True, exist_ok=True)
    torch.manual_seed(SEED)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = ChessSplitMLP().to(device)
    if INIT_FROM is not None:
        model.load_state_dict(torch.load(INIT_FROM, map_location=device))
        print(f"Loaded weights from {INIT_FROM}", flush=True)
    optimizer = torch.optim.AdamW(
        model.parameters(), lr=LEARNING_RATE, weight_decay=1e-4
    )
    steps_per_epoch = math.ceil(POSITIONS_PER_EPOCH / BATCH_SIZE)
    scheduler = (
        torch.optim.lr_scheduler.CosineAnnealingLR(
            optimizer, T_max=EPOCHS * steps_per_epoch, eta_min=LEARNING_RATE * 0.01
        )
        if COSINE_DECAY
        else None
    )
    print(f"{' -> '.join(map(str, WIDTHS))} on {device}", flush=True)

    validation = fixed_validation(source)
    val_boards, val_targets = make_batch(validation)
    planes = val_boards[:, :BOARD_VALUES].reshape(-1, 8, 8, 12)
    material = (planes[..., :6] - planes[..., 6:]).sum(dim=(1, 2)) @ MATERIAL_VALUES
    references = torch.tensor([record[1] for record in validation], dtype=torch.float64)
    in_range = references.abs() <= MAX_CP
    eligible = in_range.nonzero().flatten().tolist()
    examples = random.Random(SEED).sample(eligible, min(5, len(eligible)))
    val_boards = val_boards.to(device)
    print(f"Cached {len(validation):,} validation positions", flush=True)

    # One continuous stream for the whole run: each "epoch" takes the next
    # POSITIONS_PER_EPOCH rows, so nothing repeats until the dataset runs out.
    # It starts after the rows scanned for validation (same epoch-0 order), so
    # validation games don't also sit in the training stream.
    source.set_epoch(0)
    training = (
        record
        for record in positions(source.skip(VALIDATION_SCAN_ROWS + RESUME_SKIP_ROWS))
        if not is_validation(record[2])
    )

    best_mse = math.inf
    for epoch in range(EPOCHS):
        model.train()
        total_loss = 0.0
        count = 0
        for start in range(0, POSITIONS_PER_EPOCH, BATCH_SIZE):
            records = list(
                islice(training, min(BATCH_SIZE, POSITIONS_PER_EPOCH - start))
            )
            if not records:
                break
            boards, targets = make_batch(records)
            optimizer.zero_grad(set_to_none=True)
            loss = (model(boards.to(device)) - targets.to(device)).square().mean()
            if not torch.isfinite(loss).item():
                raise RuntimeError("Non-finite training loss")
            loss.backward()
            optimizer.step()
            if scheduler is not None:
                scheduler.step()
            previous = count
            count += len(records)
            total_loss += loss.item() * len(records)
            if count // 50_000 > previous // 50_000:
                print(f"Epoch {epoch + 1}: trained {count:,} positions", flush=True)
        if not count:
            raise RuntimeError("No eligible training positions found")

        model.eval()
        with torch.no_grad():
            prediction = model(val_boards).cpu()
        val_mse = (prediction - val_targets).square().mean().item()
        if not math.isfinite(val_mse):
            raise RuntimeError("Non-finite validation loss")
        fp32_cp = prediction.double() * MAX_CP
        int8_cp = to_int8(prediction).double() * CP_PER_UNIT
        clipped_mae = (
            (int8_cp - (val_targets * SCORE_LIMIT).round() * CP_PER_UNIT).abs().mean()
        )
        print(
            f"Epoch {epoch + 1}/{EPOCHS} | Rows {count:,} | Train MSE {total_loss / count:.6f} | "
            f"Val MSE {val_mse:.6f} | INT8 MAE vs clipped targets {clipped_mae:.1f} cp | "
            f"LR {optimizer.param_groups[0]['lr']:.2e}",
            flush=True,
        )
        if eligible:
            fp32_mae = (fp32_cp - references).abs()[in_range].mean()
            int8_mae = (int8_cp - references).abs()[in_range].mean()
            material_mae = (material - references).abs()[in_range].mean()
            print(
                f"In-range MAE ({len(eligible):,}/{len(validation):,}) | FP32 {fp32_mae:.1f} cp | "
                f"INT8 {int8_mae:.1f} cp | Material {material_mae:.1f} cp",
                flush=True,
            )
            print(" Reference       FP32       INT8   Material  FEN")
            for i in examples:
                print(
                    f"{references[i]:+10.1f} {fp32_cp[i]:+10.1f} {int8_cp[i]:+10.1f} "
                    f"{material[i]:+10d}  {validation[i][3]}",
                    flush=True,
                )
        else:
            print(
                "In-range MAE unavailable because all validation labels exceed the output range",
                flush=True,
            )

        if val_mse < best_mse:
            best_mse = val_mse
            weights = {name: value.cpu() for name, value in model.state_dict().items()}
            temporary = CHECKPOINT.with_suffix(".pt.tmp")
            torch.save(weights, temporary)
            temporary.replace(CHECKPOINT)
            print(f"Saved best FP32 weights to {CHECKPOINT}", flush=True)


if __name__ == "__main__":
    from datasets import load_dataset

    source = load_dataset(DATASET, revision=REVISION, split="train", streaming=True)
    train(source.shuffle(seed=SEED, buffer_size=SHUFFLE_BUFFER))
