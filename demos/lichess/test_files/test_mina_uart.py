"""Smoke-test the MINA chess UART protocol without the GUI."""

import argparse
from time import monotonic

START_GAME = bytes.fromhex("44 58 02 00")  # 600 seconds, engine Black.
PLAY_E4 = bytes.fromhex("33 58 02 01 04 03 04 00")  # e2e4, 600 seconds.
START_ACK, BOT_MOVE, LOG_BYTE = 0x45, 0x55, 0xAA
TRACE_READY = "uart-trace waiting for start packet"
TRACE_STARTED = "uart-trace start_game returned"


class Receiver:
    def __init__(self, port, show_hex):
        self.port = port
        self.show_hex = show_hex
        self.log = bytearray()
        self.command = None
        self.move = bytearray()

    def send(self, packet):
        print(f"TX  {packet.hex(' ').upper()}", flush=True)
        if self.port.write(packet) != len(packet):
            raise RuntimeError("UART wrote only part of the packet.")

    def wait_for(self, expected, timeout):
        deadline = monotonic() + timeout
        wait_for_checkpoint = isinstance(expected, str)
        received = 0
        sample = bytearray()
        console = bytearray()
        while monotonic() < deadline:
            data = self.port.read(1)
            if not data:
                continue
            received += 1
            if len(sample) < 24:
                sample.extend(data)
            if self.show_hex:
                print(f"RX  {data.hex().upper()}", flush=True)
            byte = data[0]

            if self.command == LOG_BYTE:
                self.command = None
                if byte == 10:
                    line = self.log.decode("ascii", errors="replace").rstrip("\r")
                    print(f"MINA {line}", flush=True)
                    self.log.clear()
                    if line == expected:
                        return b""
                elif len(self.log) < 1024:
                    self.log.append(byte)
            elif wait_for_checkpoint and byte != LOG_BYTE:
                # SDK crash diagnostics are plain ASCII. During these stages
                # an ASCII E or U is not a protocol ACK or move command.
                if byte == 10:
                    line = console.decode("ascii", errors="replace").rstrip("\r")
                    if line:
                        print(f"MINA (raw) {line}", flush=True)
                    console.clear()
                elif (32 <= byte <= 126 or byte == 13) and len(console) < 1024:
                    console.append(byte)
            elif self.command == BOT_MOVE:
                self.move.append(byte)
                if len(self.move) == 5:
                    self.command = None
                    payload = bytes(self.move)
                    self.move.clear()
                    if expected == BOT_MOVE:
                        return payload
            elif byte in (LOG_BYTE, BOT_MOVE):
                self.command = byte
            elif byte == START_ACK and expected == START_ACK:
                return b""

        stage = {
            START_ACK: "start ACK (45)",
            BOT_MOVE: "bot move (55)",
            TRACE_READY: "UART-ready checkpoint",
            TRACE_STARTED: "start_game exit checkpoint",
        }[expected]
        raw = sample.hex(" ").upper() if sample else "none"
        if self.log:
            print(
                f"MINA (partial) {self.log.decode('ascii', errors='replace')}",
                flush=True,
            )
        if console:
            print(
                f"MINA (raw, partial) {console.decode('ascii', errors='replace')}",
                flush=True,
            )
        raise RuntimeError(
            f"No {stage} after {timeout:g}s. RX bytes: {received}; first bytes: {raw}."
        )


def move_uci(payload):
    from_rank, from_file, to_rank, to_file, promotion = payload
    if max(from_rank, from_file, to_rank, to_file) > 7:
        raise ValueError(f"invalid square in move payload {payload.hex(' ')}")
    promotions = {0: "", 2: "n", 3: "b", 4: "r", 5: "q"}
    if promotion not in promotions:
        raise ValueError(f"invalid promotion code {promotion}")
    return (
        f"{chr(97 + from_file)}{from_rank + 1}"
        f"{chr(97 + to_file)}{to_rank + 1}{promotions[promotion]}"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--port", required=True, help="serial device, e.g. /dev/ttyUSB1"
    )
    parser.add_argument("--baud", type=int, default=115200)
    parser.add_argument(
        "--move", action="store_true", help="after the start ACK, play e2e4"
    )
    parser.add_argument("--ack-timeout", type=float, default=5.0)
    parser.add_argument("--move-timeout", type=float, default=65.0)
    parser.add_argument(
        "--hex", action="store_true", help="also show each raw received byte"
    )
    parser.add_argument(
        "--trace-start",
        action="store_true",
        help="listen for diagnostic firmware checkpoints before expecting an ACK",
    )
    args = parser.parse_args()
    if not 0 < args.ack_timeout < float("inf") or not 0 < args.move_timeout < float(
        "inf"
    ):
        parser.error("timeouts must be positive and finite")

    try:
        import serial

        if not hasattr(serial, "Serial"):
            raise ImportError("the imported serial module does not provide Serial")
    except ImportError as exc:
        parser.exit(1, f"pyserial is required: {exc}\n")

    try:
        with serial.Serial(
            args.port, args.baud, timeout=0.05, write_timeout=0.5
        ) as port:
            port.reset_input_buffer()
            receiver = Receiver(port, args.hex)
            if args.trace_start:
                print("Listening for startup. Switch MINA to run mode now.", flush=True)
                receiver.wait_for(TRACE_READY, 30.0)
            receiver.send(START_GAME)
            if args.trace_start:
                receiver.wait_for(TRACE_STARTED, args.ack_timeout)
            receiver.wait_for(START_ACK, args.ack_timeout)
            print("PASS  RX 45 (game-start ACK)", flush=True)
            if args.move:
                receiver.send(PLAY_E4)
                payload = receiver.wait_for(BOT_MOVE, args.move_timeout)
                print(
                    f"PASS  RX 55 {payload.hex(' ').upper()} (bot played {move_uci(payload)})"
                )
    except (OSError, RuntimeError, ValueError) as exc:
        parser.exit(1, f"FAIL  {exc}\n")


if __name__ == "__main__":
    main()
