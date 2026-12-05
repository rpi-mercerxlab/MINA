"""The 784 -> 32 -> 32 -> 32 -> 16 -> 8 -> 1 chess evaluator."""

import chess
import numpy as np
import torch
from torch import nn

WIDTHS = (784, 32, 32, 32, 16, 8, 1)
BOARD_VALUES = 8 * 8 * 12
SCORE_LIMIT = 127
CP_PER_UNIT = 10
MAX_CP = SCORE_LIMIT * CP_PER_UNIT
PIECE_TO_PLANE = {
    chess.KING: 0,
    chess.QUEEN: 1,
    chess.ROOK: 2,
    chess.BISHOP: 3,
    chess.KNIGHT: 4,
    chess.PAWN: 5,
}


def encode_board(board):
    """Flatten [rank, file, plane] into 768 bytes, followed by 16 zeros.

    Row 0 is the moving side's back rank. Files stay a through h.
    Planes 0–5 hold the moving side and planes 6–11 hold the opponent.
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


def to_int8(prediction):
    return (
        (prediction * SCORE_LIMIT)
        .round()
        .clamp(-SCORE_LIMIT, SCORE_LIMIT)
        .to(torch.int8)
    )


class ChessSplitMLP(nn.Module):
    def __init__(self):
        super().__init__()
        layers = []
        for in_size, out_size in zip(WIDTHS, WIDTHS[1:]):
            layers.append(nn.Linear(in_size, out_size, bias=False))
            if out_size != 1:
                layers.append(nn.Hardtanh(0.0, 1.0))  # Clipped ReLU
        self.layers = nn.Sequential(*layers)

    def forward(self, boards):
        return self.layers(boards.float()).squeeze(-1)

    @torch.no_grad()
    def predict_int8(self, boards):
        return to_int8(self(boards))
