"""Pack a quantized ChessSplitMLP NPZ into MINA weight RAM order."""

import argparse
from pathlib import Path

import numpy as np


WIDTHS = (784, 32, 32, 32, 16, 8, 1)
TILE = 8


def pack_weights_col_tile_major(weight):
    """Pack (output, input) weights by output tile, then input tile."""
    outputs, inputs = weight.shape
    padded_outputs = ((outputs + TILE - 1) // TILE) * TILE
    matrix = np.pad(weight.T, ((0, 0), (0, padded_outputs - outputs)))
    tiled = matrix.reshape(inputs // TILE, TILE, padded_outputs // TILE, TILE)
    return np.ascontiguousarray(tiled.transpose(2, 0, 1, 3))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="NPZ from quantize_chess_mlp.py")
    parser.add_argument("-o", "--output", type=Path, default=Path("weights.bin"))
    args = parser.parse_args()
    chunks = []
    base = 0
    try:
        with np.load(args.input, allow_pickle=False) as data:
            for layer, (inputs, outputs) in enumerate(zip(WIDTHS, WIDTHS[1:]), start=1):
                key = f"W{layer}_q"
                if key not in data:
                    raise ValueError(f"{args.input} is missing {key}")
                weight = data[key]
                if weight.shape != (outputs, inputs) or weight.dtype != np.int8:
                    raise ValueError(f"{key} must be int8 with shape {(outputs, inputs)}")
                blob = pack_weights_col_tile_major(weight).tobytes(order="C")
                chunks.append(blob)
                vectors = len(blob) // TILE
                print(f"W{layer}_BASE = {base}: {vectors} vectors ({len(blob)} bytes)")
                base += vectors
        args.output.write_bytes(b"".join(chunks))
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    print(f"Total: {base} vectors ({base * TILE} bytes) -> {args.output}")


if __name__ == "__main__":
    main()
