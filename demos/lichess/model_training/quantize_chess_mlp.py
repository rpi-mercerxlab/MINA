"""Export a trained ChessSplitMLP to an INT8 NPZ for MINA."""

import argparse
import math
from pathlib import Path

import numpy as np


WIDTHS = (784, 32, 32, 32, 16, 8, 1)
WEIGHT_LIMIT = 127
CP_PER_UNIT = 10
SHIFT_MIN = 12
SHIFT_MAX = 27
MAX_MULTIPLIER = 511  # Signed 10-bit hardware field.
MAX_GAIN = MAX_MULTIPLIER / (1 << SHIFT_MIN)
MAX_INPUT_MULTIPLIER = 127 // 2  # A king with castling rights is encoded as 2.


def load_weights(checkpoint):
    import torch

    state = torch.load(checkpoint, map_location="cpu", weights_only=True)
    if not isinstance(state, dict):
        raise ValueError("expected a ChessSplitMLP state dict")
    weights = []
    for layer, (inputs, outputs) in enumerate(zip(WIDTHS, WIDTHS[1:])):
        key = f"layers.{2 * layer}.weight"
        weight = state.get(key)
        if weight is None or tuple(weight.shape) != (outputs, inputs):
            raise ValueError(f"expected {key} with shape {(outputs, inputs)}")
        if not weight.is_floating_point():
            raise ValueError(f"{key} must contain floating-point weights")
        weights.append(weight.detach().to(dtype=torch.float64).numpy())
    return weights


def solve_mult_shift(gain):
    """Return the positive multiplier and full right shift nearest to gain."""
    if not math.isfinite(gain) or not 0 <= gain <= MAX_GAIN:
        raise ValueError(f"gain {gain:g} is outside MINA's range [0, {MAX_GAIN:g}]")
    if gain == 0:
        return 0, SHIFT_MIN

    choices = []
    for shift in range(SHIFT_MIN, SHIFT_MAX + 1):
        denominator = 1 << shift
        multiplier = round(gain * denominator)
        if 1 <= multiplier <= MAX_MULTIPLIER:
            error = abs(multiplier / denominator - gain)
            choices.append((error, -shift, multiplier))
    if not choices:
        raise ValueError(f"gain {gain:g} is too small for a nonzero multiplier")
    _, negative_shift, multiplier = min(choices)
    return multiplier, -negative_shift


def quantize(weights, input_multiplier=None):
    if len(weights) != len(WIDTHS) - 1:
        raise ValueError("expected six weight matrices")
    maxima = []
    for layer, ((inputs, outputs), weight) in enumerate(
        zip(zip(WIDTHS, WIDTHS[1:]), weights), start=1
    ):
        if weight.shape != (outputs, inputs) or not np.isfinite(weight).all():
            raise ValueError(f"layer {layer} needs finite weights of shape {(outputs, inputs)}")
        maxima.append(float(np.abs(weight).max()))

    # First layer gain is its weight maximum divided by the input multiplier.
    if maxima[0] > MAX_INPUT_MULTIPLIER * MAX_GAIN:
        raise ValueError("the first layer needs more input scaling than its INT8 features allow")
    minimum_input_multiplier = max(1, math.ceil(maxima[0] / MAX_GAIN))
    if input_multiplier is None:
        input_multiplier = minimum_input_multiplier
    if not minimum_input_multiplier <= input_multiplier <= MAX_INPUT_MULTIPLIER:
        raise ValueError(
            f"this checkpoint requires --input-multiplier {minimum_input_multiplier} "
            f"or higher (maximum {MAX_INPUT_MULTIPLIER})"
        )

    params = {
        "widths": np.asarray(WIDTHS, dtype=np.int32),
        "input_multiplier": input_multiplier,
        "output_cp_per_unit": CP_PER_UNIT,
    }
    input_scale = 1.0 / input_multiplier
    activation_scale = 1.0 / WEIGHT_LIMIT
    for layer, (weight, largest) in enumerate(zip(weights, maxima), start=1):
        weight_scale = largest / WEIGHT_LIMIT
        gain = input_scale * weight_scale / activation_scale
        try:
            multiplier, shift = solve_mult_shift(gain)
        except ValueError as exc:
            raise ValueError(f"layer {layer}: {exc}") from exc
        if largest == 0:
            quantized = np.zeros(weight.shape, dtype=np.int8)
        else:
            quantized = np.rint(weight / weight_scale).clip(-127, 127).astype(np.int8)
        params[f"W{layer}_q"] = quantized
        params[f"m{layer}"] = multiplier
        params[f"n{layer}"] = shift
        input_scale = activation_scale
        print(
            f"L{layer}: DRN_R {'0b01' if layer < 6 else '0b00'}, "
            f"{multiplier}, {shift - SHIFT_MIN}, r3  "
            f"(gain {gain:.8g}, actual {multiplier / (1 << shift):.8g})"
        )
    return params


def verify_on_fens(weights, params, fen_file):
    """Compare trained FP32 scores with the RTL integer arithmetic on FENs."""
    import chess
    from chess_split_mlp import encode_board

    features = []
    for number, line in enumerate(fen_file.read_text().splitlines(), start=1):
        fen = line.strip()
        if not fen or fen.startswith("#"):
            continue
        try:
            board = chess.Board(fen)
        except ValueError as exc:
            raise ValueError(f"{fen_file}:{number}: {exc}") from exc
        if not board.is_valid():
            raise ValueError(f"{fen_file}:{number}: invalid chess position")
        features.append(encode_board(board))
    if not features:
        raise ValueError("the FEN file contains no positions")

    fp32 = np.asarray(features, dtype=np.float32)
    integer = np.asarray(features, dtype=np.int32) * params["input_multiplier"]
    for layer, weight in enumerate(weights, start=1):
        fp32 = fp32 @ weight.astype(np.float32).T
        acc = integer @ params[f"W{layer}_q"].astype(np.int32).T
        shift = params[f"n{layer}"]
        product = acc.astype(np.int64) * params[f"m{layer}"]
        shifted = (product + (1 << (shift - 1))) >> shift
        integer = shifted.clip(0 if layer < 6 else -128, 127).astype(np.int32)
        if layer < 6:
            fp32 = fp32.clip(0, 1)
    fp32_codes = np.rint(fp32 * WEIGHT_LIMIT).clip(-127, 127)
    error_cp = np.abs(integer - fp32_codes) * CP_PER_UNIT
    print(f"INT8 vs. FP32 on {len(features)} FENs: MAE {error_cp.mean():.1f} cp, "
          f"max {error_cp.max():.0f} cp")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkpoint", type=Path, help="ChessSplitMLP FP32 .pt state dict")
    parser.add_argument("-o", "--output", type=Path, default=Path("chess_mlp_int8.npz"))
    parser.add_argument(
        "--input-multiplier", type=int,
        help="scale the input feature bytes by this factor (default: smallest that fits)",
    )
    parser.add_argument("--fens", type=Path, help="optional verification file with one FEN per line")
    args = parser.parse_args()

    try:
        weights = load_weights(args.checkpoint)
        params = quantize(weights, args.input_multiplier)
        if args.fens:
            verify_on_fens(weights, params, args.fens)
        with args.output.open("wb") as output:
            np.savez(output, **params)
    except (ImportError, OSError, RuntimeError, ValueError) as exc:
        parser.error(str(exc))
    multiplier = params["input_multiplier"]
    print(f"Input multiplier: {multiplier} (feature bytes 0, {multiplier}, {2 * multiplier}).")
    if multiplier != 1:
        print("Use these scaled feature bytes in MINA_score.c before loading the input.")
    print(f"Output: {CP_PER_UNIT} cp per signed INT8 count. Saved {args.output}")


if __name__ == "__main__":
    main()
