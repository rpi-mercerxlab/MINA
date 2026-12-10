"""Play a local 10+0 game against the firmware's chess bot."""

import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import tkinter as tk
import tkinter.font as tkfont

import chess
from PIL import Image, ImageTk

from host_engine import Activity, HostEngine, build_engine, load_int8_evaluator
from host_game import HostGame, NANOSECONDS, side_name


BG = "#111a17"
PANEL = "#1c2923"
ACTIVE = "#2d3e32"
INK = "#eef3e8"
MUTED = "#afbeb2"
ACCENT = "#d6eb9f"
LIGHT_SQUARE = "#e1e6ce"
DARK_SQUARE = "#75917c"
LAST_LIGHT, LAST_DARK = "#d5df8e", "#a0b46a"
SELECT_LIGHT, SELECT_DARK = "#e3e89a", "#b2ca7f"
WORK_SLICE_MS = 8


def clock_text(remaining):
    if remaining < 20 * NANOSECONDS:
        tenths = (remaining + 99_999_999) // 100_000_000
        return f"0:{tenths // 10:02d}.{tenths % 10}"
    seconds = (remaining + NANOSECONDS - 1) // NANOSECONDS
    return f"{seconds // 60}:{seconds % 60:02d}"


class ChessWindow:
    def __init__(self, root, game, evaluator_name):
        self.root, self.game = root, game
        root.title("Host Chess")
        root.geometry("1020x730")
        root.minsize(730, 540)
        root.configure(bg=BG)
        root.protocol("WM_DELETE_WINDOW", self.close)
        root.columnconfigure(0, weight=1)
        root.rowconfigure(1, weight=1)

        self.ui_font = tkfont.nametofont("TkDefaultFont", root).actual("family")
        self.mono_font = tkfont.nametofont("TkFixedFont", root).actual("family")
        self.piece_tiles = self.load_piece_tiles()
        self.piece_images = {}
        self.tile_size = 0
        self.selected = self.pressed = None
        self.promotion_choices = {}
        self.history_size = -1
        self.last_refresh = 0
        self.job = None
        self.color = tk.StringVar(root, "White")

        header = tk.Frame(root, bg=BG)
        header.grid(row=0, column=0, columnspan=2, sticky="ew", padx=24, pady=(16, 9))
        self.label(header, "Host Chess", size=24, bold=True).pack(side="left")
        self.label(header, "10+0", size=15, color=ACCENT, bold=True).pack(
            side="right", padx=(18, 0)
        )
        self.label(header, evaluator_name, size=10, color=MUTED).pack(side="right")

        self.board = tk.Canvas(root, bg=BG, highlightthickness=0)
        self.board.grid(row=1, column=0, sticky="nsew", padx=(20, 10), pady=(0, 18))
        self.board.bind("<Configure>", lambda _event: self.draw_board())
        self.board.bind("<ButtonPress-1>", self.on_press)
        self.board.bind("<ButtonRelease-1>", self.on_release)

        side = tk.Frame(root, bg=BG)
        side.grid(row=1, column=1, sticky="ns", padx=(8, 24), pady=(0, 18))
        controls = tk.Frame(side, bg=BG)
        controls.pack(fill="x", pady=(4, 12))
        for color in ("White", "Black"):
            tk.Radiobutton(
                controls, text=color, variable=self.color, value=color,
                indicatoron=False, font=(self.ui_font, 10), padx=8, pady=6,
                bg=PANEL, fg=INK, selectcolor=ACTIVE, activebackground=ACTIVE,
                activeforeground=INK, relief="flat", borderwidth=0,
                highlightthickness=0,
            ).pack(side="left", padx=(0, 4))
        self.button(controls, "New game", self.new_game).pack(side="right")

        self.clock_panels = []
        for _ in range(2):
            card = tk.Frame(side, bg=PANEL, padx=13, pady=6)
            card.pack(fill="x", pady=(0, 5))
            caption = self.label(card, "", 10, MUTED, bg=PANEL)
            caption.pack(anchor="w")
            value = self.label(card, "10:00", 23, INK, True, PANEL, self.mono_font)
            value.pack(anchor="w")
            self.clock_panels.append((card, caption, value))

        self.status = self.label(side, "", 13, INK, True, wraplength=245)
        self.status.pack(anchor="w", pady=(9, 1))
        self.details = self.label(side, "", 10, MUTED, wraplength=245)
        self.details.pack(anchor="w")
        self.search_details = self.label(side, "", 10, MUTED, wraplength=245)
        self.search_details.pack(anchor="w", pady=(0, 5))

        self.promote = tk.Frame(side, bg=BG)
        self.label(self.promote, "Promote to", 10, MUTED).pack(side="left", padx=(0, 7))
        for piece in (chess.QUEEN, chess.ROOK, chess.BISHOP, chess.KNIGHT):
            self.button(
                self.promote, chess.piece_symbol(piece).upper(),
                lambda choice=piece: self.choose_promotion(choice), padx=7,
            ).pack(side="left", padx=(0, 4))
        self.promote.pack(fill="x", pady=(3, 5))
        self.promote.pack_forget()

        history = tk.Frame(side, bg=PANEL, padx=8, pady=6)
        history.pack(fill="both", expand=True, pady=(6, 0))
        self.label(history, "Moves", 11, INK, True, PANEL).pack(anchor="w", padx=3)
        scroll = tk.Scrollbar(history, highlightthickness=0)
        scroll.pack(side="right", fill="y")
        self.moves = tk.Text(
            history, width=29, height=7, bg=PANEL, fg=INK, font="TkFixedFont",
            padx=3, pady=4, bd=0, wrap="none", highlightthickness=0,
            yscrollcommand=scroll.set, state="disabled", takefocus=False,
        )
        self.moves.pack(side="left", fill="both", expand=True)
        scroll.configure(command=self.moves.yview)

        self.new_game()

    def label(self, parent, text, size, color=INK, bold=False, bg=BG,
              family=None, **kwargs):
        return tk.Label(
            parent, text=text, fg=color, bg=bg,
            font=(family or self.ui_font, size, "bold" if bold else "normal"),
            anchor="w", justify="left", **kwargs,
        )

    def button(self, parent, text, command, padx=10):
        return tk.Button(
            parent, text=text, command=command, padx=padx, pady=5,
            bd=0, bg=PANEL, fg=ACCENT, activebackground=ACTIVE,
            activeforeground=ACCENT, highlightthickness=0, relief="flat",
            cursor="hand2",
        )

    def new_game(self):
        self.game.start(self.color.get() == "White")
        for color, (_, caption, _) in zip(
            (self.game.bot_color, self.game.human_color), self.clock_panels
        ):
            role = "You" if color == self.game.human_color else "Bot"
            caption.configure(text=f"{role} · {side_name(color)}")
        self.selected = self.pressed = None
        self.clear_promotion()
        self.history_size = -1
        self.refresh()
        if self.job is None:
            self.job = self.root.after(1, self.tick)

    def close(self):
        if self.job is not None:
            self.root.after_cancel(self.job)
        self.game.engine.stop()
        self.root.destroy()

    def tick(self):
        self.job = None
        if self.game.result is None:
            try:
                self.game.poll(WORK_SLICE_MS)
            except RuntimeError as error:
                self.game.stop(str(error), self.game.now())

        now = self.game.now()
        if (
            len(self.game.history) != self.history_size
            or self.game.result is not None and self.status.cget("text") != self.game.result
            or now - self.last_refresh >= 50_000_000
        ):
            self.refresh()

        if self.game.result is None:
            busy = self.game.engine.activity in (
                Activity.SEARCHING, Activity.PREDICTING, Activity.PONDERING
            )
            self.job = self.root.after(1 if busy else 30, self.tick)

    def refresh(self):
        now = self.game.now()
        self.last_refresh = now
        for color, (card, caption, value) in zip(
            (self.game.bot_color, self.game.human_color), self.clock_panels
        ):
            active = self.game.result is None and self.game.board.turn == color
            background = ACTIVE if active else PANEL
            remaining = self.game.time_left(color, now)
            foreground = "#ffac98" if remaining < 20 * NANOSECONDS else INK
            card.configure(bg=background)
            caption.configure(bg=background, fg=ACCENT if active else MUTED)
            value.configure(bg=background, fg=foreground, text=clock_text(remaining))

        detail = ""
        if self.game.result is not None:
            title = self.game.result
            self.selected = None
            self.clear_promotion()
        elif self.game.human_turn:
            title = "Your move"
            activity = self.game.engine.activity
            if activity == Activity.PREDICTING:
                detail = "Bot is predicting your move"
            elif activity in (Activity.PONDERING, Activity.PONDER_READY):
                depth = self.game.engine.depth
                prefix = "Pondering its reply" if activity == Activity.PONDERING else "Pondered reply ready"
                detail = f"{prefix} · depth {depth}" if depth else prefix
        else:
            title = "Bot to move"
            depth = self.game.engine.depth
            search = "Ponder hit" if self.game.ponder_hit else "Fresh search"
            budget = self.game.engine.budget_ms / 1000
            detail = f"{search} · depth {depth} · {budget:.1f} s budget"

        previous = self.game.last_bot_move
        stats = ""
        if previous is not None:
            score = f"depth {previous.depth}, {previous.score:+d} cp" if previous.depth else "legal fallback"
            stats = f"Last bot move · {previous.think_ms / 1000:.2f} s · {score}"
            if self.game.last_bot_ponder_hit:
                stats += " · ponder hit"
        self.status.configure(text=title)
        self.details.configure(text=detail)
        self.search_details.configure(text=stats)

        if len(self.game.history) != self.history_size:
            self.history_size = len(self.game.history)
            self.update_history()
            self.draw_board()
        elif self.game.result is not None:
            self.draw_board()

    def update_history(self):
        moves = self.game.history
        rows = []
        for ply in range(0, len(moves), 2):
            black = moves[ply + 1] if ply + 1 < len(moves) else ""
            rows.append(f"{ply // 2 + 1:>3}. {moves[ply]:<10} {black}")
        self.moves.configure(state="normal")
        self.moves.delete("1.0", "end")
        self.moves.insert("1.0", "\n".join(rows))
        self.moves.see("end")
        self.moves.configure(state="disabled")

    def board_geometry(self):
        width, height = self.board.winfo_width(), self.board.winfo_height()
        unit = max(1, min(width, height) // 8)
        return (width - unit * 8) // 2, (height - unit * 8) // 2, unit

    def oriented_square(self, column, row):
        if self.game.human_color == chess.WHITE:
            return chess.square(column, 7 - row)
        return chess.square(7 - column, row)

    def square_at(self, event):
        left, top, unit = self.board_geometry()
        column, row = (event.x - left) // unit, (event.y - top) // unit
        if 0 <= column < 8 and 0 <= row < 8:
            return self.oriented_square(column, row)
        return None

    @staticmethod
    def load_piece_tiles():
        artwork = Path(__file__).resolve().parent / "assets" / "pieces.png"
        with Image.open(artwork) as atlas:
            edge = atlas.width // 6
            return {
                (color, piece): atlas.crop((x, y, x + edge, y + edge))
                for color, y in ((chess.WHITE, 0), (chess.BLACK, edge))
                for piece, x in enumerate(range(0, atlas.width, edge), start=1)
            }

    def size_pieces(self, unit):
        if unit != self.tile_size:
            self.piece_images = {
                key: ImageTk.PhotoImage(
                    tile.resize((unit, unit), Image.Resampling.LANCZOS), master=self.root,
                )
                for key, tile in self.piece_tiles.items()
            }
            self.tile_size = unit

    def draw_board(self):
        board = self.game.board
        canvas = self.board
        canvas.delete("all")
        left, top, unit = self.board_geometry()
        self.size_pieces(unit)
        previous = board.peek() if board.move_stack else None
        last = {previous.from_square, previous.to_square} if previous else set()
        targets = {
            move.to_square for move in board.legal_moves
            if move.from_square == self.selected
        } if self.selected is not None else set()
        checked = board.king(board.turn) if board.is_check() else None
        for row in range(8):
            for column in range(8):
                square = self.oriented_square(column, row)
                x, y = left + column * unit, top + row * unit
                dark = (row + column) % 2
                fill = DARK_SQUARE if dark else LIGHT_SQUARE
                if square in last:
                    fill = LAST_DARK if dark else LAST_LIGHT
                if square == self.selected:
                    fill = SELECT_DARK if dark else SELECT_LIGHT
                if square == checked:
                    fill = "#c68575"
                canvas.create_rectangle(x, y, x + unit, y + unit, fill=fill, width=0)
                piece = board.piece_at(square)
                if piece:
                    canvas.create_image(
                        x + unit / 2, y + unit / 2,
                        image=self.piece_images[piece.color, piece.piece_type],
                    )
                if square in targets:
                    radius = unit * (0.43 if piece else 0.12)
                    cx, cy = x + unit / 2, y + unit / 2
                    dot = "" if piece else "#496c54"
                    canvas.create_oval(
                        cx - radius, cy - radius, cx + radius, cy + radius,
                        fill=dot, outline="#496c54", width=3 if piece else 1,
                    )
                name = chess.square_name(square)
                coordinate_color = "#f1f2e0" if dark else "#465c49"
                size = max(8, unit // 6)
                if column == 0:
                    canvas.create_text(
                        x + 4, y + 3, text=name[1], anchor="nw",
                        fill=coordinate_color, font=(self.ui_font, -size, "bold"),
                    )
                if row == 7:
                    canvas.create_text(
                        x + unit - 4, y + unit - 3, text=name[0], anchor="se",
                        fill=coordinate_color, font=(self.ui_font, -size, "bold"),
                    )

    def on_press(self, event):
        self.pressed = self.square_at(event)

    def on_release(self, event):
        square = self.square_at(event)
        source, self.pressed = self.pressed, None
        if not self.game.human_turn or self.promotion_choices or square is None:
            return

        board = self.game.board
        if source is not None and source != square and board.color_at(source) == board.turn:
            self.selected = source
        choices = [
            move for move in board.legal_moves
            if move.from_square == self.selected and move.to_square == square
        ]
        if choices and choices[0].promotion:
            self.promotion_choices = {move.promotion: move for move in choices}
            self.promote.pack(fill="x", pady=(3, 5), before=self.moves.master)
        elif choices:
            self.play(choices[0])
        else:
            owned = board.color_at(square) == board.turn
            self.selected = square if owned and square != self.selected else None
        self.draw_board()

    def choose_promotion(self, piece):
        move = self.promotion_choices.get(piece)
        self.clear_promotion()
        if move is not None:
            self.play(move)

    def clear_promotion(self):
        self.promotion_choices.clear()
        self.promote.pack_forget()

    def play(self, move):
        try:
            self.game.play_human(move)
        except RuntimeError as error:
            self.game.stop(str(error), self.game.now())
        self.selected = None
        self.refresh()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--checkpoint", type=Path,
        help="optional split-MLP .pt checkpoint with chess_split_mlp.py beside it",
    )
    args = parser.parse_args()
    with TemporaryDirectory(prefix="host-chess-") as directory:
        try:
            evaluator = load_int8_evaluator(args.checkpoint) if args.checkpoint else None
            game = HostGame(HostEngine(build_engine(directory), evaluator))
            root = tk.Tk()
        except subprocess.CalledProcessError as error:
            parser.error(f"The C engine could not build.\n{error.stderr.strip()}")
        except (ImportError, OSError, RuntimeError, ValueError, tk.TclError) as error:
            parser.error(str(error))

        ChessWindow(root, game, "INT8 model · CPU" if evaluator else "Material evaluator")
        root.mainloop()


if __name__ == "__main__":
    main()
