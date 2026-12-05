"""Material + positional MLP chess evaluator.

eval = material(mover - opponent, in cp) + MLP(784 inputs)

The MLP is 784 -> 32 -> 32 -> 32 -> 16 -> 8 -> 1 and only has to learn the
positional correction. Material is a fixed 5-number table (Q R B N P), stored
as a buffer in the checkpoint so training and engine use the same values.
"""

import chess
import numpy as np
import torch
from torch import nn

WIDTHS = (784, 32, 32, 32, 16, 8, 1)
BOARD_VALUES = 8 * 8 * 12
SCORE_LIMIT = 127
CP_PER_UNIT = 10
MAX_CP = SCORE_LIMIT * CP_PER_UNIT
USE_BIAS = False  # set True to try biases (breaks a bias-free int8 pipeline)
PIECE_TO_PLANE = {
    chess.KING: 0,
    chess.QUEEN: 1,
    chess.ROOK: 2,
    chess.BISHOP: 3,
    chess.KNIGHT: 4,
    chess.PAWN: 5,
}
DEFAULT_MATERIAL_CP = (900, 500, 330, 320, 100)  # Q R B N P


def encode_board(board):
    """Flatten [rank, file, plane] into 768 bytes, followed by 16 zeros.

    Row 0 is the moving side's back rank. Files stay a through h.
    Planes 0-5 hold the moving side and planes 6-11 hold the opponent.
    A piece is 1, or 2 for a king with at least one castling right.
    """
    encoded = np.zeros(WIDTHS[0], dtype=np.int8)
    planes = encoded[:BOARD_VALUES].reshape(8, 8, 12)
    for square, piece in board.piece_map().items():
        row = chess.square_rank(square)
        if board.turn == chess.BLACK:
            row = 7 - row
        plane = PIECE_TO_PLANE[piece.piece_type]
        if piece.color != board.turn:
            plane += 6
        has_castling = piece.piece_type == chess.KING and board.has_castling_rights(
            piece.color
        )
        planes[row, chess.square_file(square), plane] = 2 if has_castling else 1
    return encoded


def material_counts(boards):
    """(N, 784) encoded boards -> (N, 5) float: mover minus opponent Q R B N P."""
    planes = boards[:, :BOARD_VALUES].reshape(-1, 8, 8, 12)
    counts = planes.sum(dim=(1, 2))  # (N, 12)
    return (counts[:, 1:6] - counts[:, 7:12]).float()


def to_int8(prediction):
    return (
        (prediction * SCORE_LIMIT)
        .round()
        .clamp(-SCORE_LIMIT, SCORE_LIMIT)
        .to(torch.int8)
    )


class ChessResidualMLP(nn.Module):
    def __init__(self, material_cp=DEFAULT_MATERIAL_CP):
        super().__init__()
        layers = []
        for in_size, out_size in zip(WIDTHS, WIDTHS[1:]):
            layers.append(nn.Linear(in_size, out_size, bias=USE_BIAS))
            if out_size != 1:
                layers.append(nn.Hardtanh(0.0, 1.0))  # Clipped ReLU
        self.net = nn.Sequential(*layers)
        self.register_buffer(
            "material_cp", torch.tensor(material_cp, dtype=torch.float32)
        )

    def set_material(self, material_cp):
        self.material_cp.copy_(torch.tensor(material_cp, dtype=torch.float32))

    def material(self, boards):
        """Mover-relative material in cp."""
        return material_counts(boards) @ self.material_cp

    def positional(self, boards):
        """Network output in units where 1.0 == MAX_CP."""
        return self.net(boards.float()).squeeze(-1)

    def forward(self, boards):
        """Total eval in units where 1.0 == MAX_CP (unclamped)."""
        return self.material(boards) / MAX_CP + self.positional(boards)

    @torch.no_grad()
    def predict_int8(self, boards):
        """Int8 positional correction only (units of CP_PER_UNIT cp)."""
        return to_int8(self.positional(boards))

    @torch.no_grad()
    def evaluate_cp(self, boards):
        """Deployable eval in cp: integer material + int8 correction, clamped."""
        total = (
            self.material(boards).round()
            + self.predict_int8(boards).float() * CP_PER_UNIT
        )
        return total.clamp(-MAX_CP, MAX_CP)
