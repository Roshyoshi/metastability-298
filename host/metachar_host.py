# Host program for tt_um_metastability_characterizer (controller: compact_control) on the Tiny
# Tapeout demo board. MicroPython, for the board's RP2040 or RP2350 running tt-micropython-firmware
# (SDK v3: ttboard.demoboard.DemoBoard).
#
# NOT TESTED ON HARDWARE: no chip exists yet. Written against the SDK as of commit 15ba5ce
# (12 Nov 2026) and the tile's pinout in info.yaml. Check every pin against the shuttle's datasheet
# before use.
#
# Pins of the tile (info.yaml):
#   clk            20 MHz from the RP2 (clock_project_PWM)
#   rst_n          reset, active low
#   ui_in[0]       byte_sel: 0 puts K[7:0] on uo_out, 1 puts K[15:8]
#   ui_in[3]       dut_select[0]        uio_in[6]  dut_select[1]  (the RP2 drives uio[6])
#   ui_in[5]       early_clock: one rising edge per trial from the bench, t after the clock edge
#                  that makes the capture edge (see class EarlyEdge); it clocks the early observer
#   ui_in[4]       start: a level. Raise it and hold it for one block; lower it to clear K, done and
#                  fault. busy rises 200 to 400 ns after start.
#   ui_in[6]       data_in: an asynchronous square wave from an external oscillator, or the
#                  once-per-trial toggle produced by this program (PIO) for the toggle test
#   uo_out[7:0]    one byte of the event count K
#   uio_out[1]     busy    uio_out[2] done    uio_out[3] fault
#   uio_out[4]     capture monitor    uio_out[5] early-sample monitor  (to the oscilloscope)
#   ui_in[7]       bank_enable, held low here: the controller reads DUT1 to DUT4
#
# A block is 65,535 trials of 200 ns, 13.107 ms. Selection {uio[6], ui[3]}: 00 DUT1 (library
# flip-flop dffq_1), 01 DUT2 (NAND, baseline), 10 DUT3 (keeper doubled), 11 DUT4 (forward gate
# doubled).
#
# Data file written by save_csv (one row per early-edge setting and flip-flop):
#   t_ps     delay of the ui_in[5] edge after the clock edge, as the bench set it (ps)
#   dut      1 to 4
#   events   sum of K over the accepted blocks
#   trials   65,535 x accepted blocks
#   blocks   accepted blocks
#   faults   blocks discarded because fault was set
#   source   "async" (external oscillator) or "toggle" (PIO toggle test)

import time
import machine
import rp2
from ttboard.demoboard import DemoBoard
from ttboard.mode import RPMode

PROJECT = "tt_um_metastability_characterizer"
CLOCK_HZ = 20_000_000
TRIALS_PER_BLOCK = 65_535
BLOCK_MS = 13.107                      # 65,535 x 200 ns
DUT_CODE = {1: 0b00, 2: 0b01, 3: 0b10, 4: 0b11}


class EarlyEdge:
    """The early edge on ui_in[5]: a 5 MHz square wave locked to the 20 MHz clock, whose rising edge
    follows the clock edge that makes the capture edge by t. The RP2 cannot make it in steps of known
    size; an FPGA's clock manager can (steps of a few tens of ps). This class only records the setting:
    replace set() with the driver of whatever makes the edge on the bench. Only differences of t
    enter the fit, so the delays of the pads and of the board need not be known."""

    def __init__(self):
        self.t_ps = None

    def set(self, t_ps):
        print("set the early edge to %.1f ps after the clock edge, then press Enter" % t_ps)
        input()
        self.t_ps = t_ps
        return t_ps


@rp2.asm_pio(set_init=rp2.PIO.OUT_LOW)
def _toggle_after_capture():
    # Toggle test: data that change once per trial, far from the capture edge. The capture monitor
    # (uio_out[4]) is high from 0 to 100 ns of each 200 ns trial; ui_in[6] changes at each of its
    # falling edges, about 100 ns before the next capture.
    wrap_target()
    wait(1, pin, 0)
    wait(0, pin, 0)
    set(pins, 1)
    wait(1, pin, 0)
    wait(0, pin, 0)
    set(pins, 0)
    wrap()


class Characterizer:
    def __init__(self, early=None):
        tt = DemoBoard.get()
        tt.mode = RPMode.ASIC_RP_CONTROL
        getattr(tt.shuttle, PROJECT).enable()
        tt.uio_oe_pico.value = 1 << 6       # the RP2 drives uio[6] only; uio[1] to uio[5] are tile outputs
        tt.ui_in.value = 0                  # start low, byte_sel low, DUT1, bank_enable low
        tt.uio_in[6] = 0
        self.tt, self.early, self.sm = tt, early, None
        self.source = "async"
        self.external_data()
        tt.clock_project_PWM(CLOCK_HZ)       # may change the RP2's system clock (see toggle_data)
        self.reset()

    # ---- basic operations ---------------------------------------------------------------------
    def reset(self):
        self.tt.ui_in[4] = 0
        self.tt.reset_project(True)
        time.sleep_ms(2)
        self.tt.reset_project(False)
        time.sleep_ms(2)

    def select(self, dut):
        code = DUT_CODE[dut]
        self.tt.ui_in[3] = code & 1
        self.tt.uio_in[6] = (code >> 1) & 1

    def set_delay(self, t_ps):
        if self.early is None:
            raise RuntimeError("no early edge configured: give Characterizer an EarlyEdge")
        return self.early.set(t_ps)

    def read_k(self):
        tt = self.tt
        tt.ui_in[0] = 0
        lo = int(tt.uo_out.value)
        tt.ui_in[0] = 1
        hi = int(tt.uo_out.value)
        tt.ui_in[0] = 0
        return (hi << 8) | lo

    def block(self, timeout_ms=40):
        """One block of 65,535 trials. Returns (K, fault). K is read after done, when the counter
        receives no more clock edges."""
        tt = self.tt
        if tt.uio_out[2] or tt.uio_out[1]:
            raise RuntimeError("done or busy high before start: lower start and wait")
        tt.ui_in[4] = 1                              # start, held high for the whole block
        t0 = time.ticks_ms()
        time.sleep_ms(1)
        if not tt.uio_out[1]:
            tt.ui_in[4] = 0
            raise RuntimeError("busy did not rise: check the clock, reset, ena and project selection")
        time.sleep_ms(13)
        while not tt.uio_out[2]:                     # done
            if time.ticks_diff(time.ticks_ms(), t0) > timeout_ms:
                tt.ui_in[4] = 0
                raise RuntimeError("done did not rise within %d ms" % timeout_ms)
        fault = 1 if tt.uio_out[3] else 0
        k = self.read_k()
        tt.ui_in[4] = 0                              # clears K, done and fault within 400 ns
        t1 = time.ticks_us()
        while tt.uio_out[2]:
            if time.ticks_diff(time.ticks_us(), t1) > 2000:
                raise RuntimeError("done did not fall after start was lowered")
        return k, fault

    def count(self, dut, n_blocks=None, min_events=None, max_blocks=10_000_000):
        """Run blocks on one flip-flop; stop after n_blocks accepted blocks, or once min_events have
        been counted. Blocks that end with fault set are discarded and counted separately."""
        self.select(dut)
        events = blocks = faults = 0
        while blocks + faults < max_blocks:
            k, fault = self.block()
            if fault:
                faults += 1
                continue
            events += k
            blocks += 1
            if n_blocks is not None and blocks >= n_blocks:
                break
            if min_events is not None and events >= min_events:
                break
        return {"dut": dut, "events": events, "trials": blocks * TRIALS_PER_BLOCK,
                "blocks": blocks, "faults": faults, "source": self.source}

    # ---- data sources -------------------------------------------------------------------------
    def external_data(self):
        """Release ui_in[6] so that the external asynchronous oscillator drives it. The RP2 cannot
        produce this signal itself: everything it generates is locked to the clock that also makes
        the 20 MHz, so its edges would fall at a few fixed positions relative to capture."""
        if self.sm is not None:
            self.sm.active(0)
            self.sm = None
        self.tt.pins.ui_in6.mode = machine.Pin.IN
        self.source = "async"

    def hold_data(self, level=0):
        """Drive ui_in[6] with a constant level (disconnect the external oscillator first)."""
        self.external_data()
        self.tt.pins.ui_in6.mode = machine.Pin.OUT
        self.tt.pins.ui_in6.raw_pin.value(level)
        self.source = "static"

    def toggle_data(self):
        """Drive ui_in[6] with data that change once per trial (disconnect the external oscillator
        first). The state machine runs at the RP2's system clock, which clock_project_PWM may
        have changed."""
        self.external_data()
        mon = self.tt.pins.uio4.raw_pin
        out = self.tt.pins.ui_in6.raw_pin
        self.sm = rp2.StateMachine(0, _toggle_after_capture, freq=machine.freq(),
                                   in_base=mon, set_base=out)
        self.sm.active(1)
        self.source = "toggle"

    # ---- bring-up and measurement procedures --------------------------------------------------
    def bringup(self, dut=2, t_short=200, t_long=8000):
        """Checks that need no oscillator. Expected: constant data gives K = 0; toggled data with
        a short delay t (ps) gives K = 65,535, every trial an event; toggled data with a long
        delay gives K = 0. Times one block."""
        out = {}
        self.select(dut)
        self.hold_data(0)
        t0 = time.ticks_us()
        out["static"] = self.block()
        out["block_ms"] = time.ticks_diff(time.ticks_us(), t0) / 1000
        self.toggle_data()
        if self.early is not None:
            self.set_delay(t_short)
            out["toggle_short_d"] = self.block()
            self.set_delay(t_long)
            out["toggle_long_d"] = self.block()
        else:
            out["toggle"] = self.block()
        self.external_data()
        print("bring-up:", out)
        return out

    def toggle_scan(self, dut, delays, blocks_per_step=2):
        """Toggle test: K / 65,535 falls from 1 through about 1/2 to 0 as the delay t (ps) passes
        the floors of the two directions of the data, where the flip-flop's new value reaches the
        early observer in time. Fit only delays well above both floors."""
        self.toggle_data()
        out = []
        for t in delays:
            t = self.set_delay(t)
            r = self.count(dut, n_blocks=blocks_per_step)
            frac = r["events"] / max(1, r["trials"])
            out.append((t, frac))
            print("toggle scan dut%d t=%.1f ps fraction %.4f" % (dut, t, frac))
        self.external_data()
        return out

    def survey(self, duts, delays, min_events=200, max_blocks=300_000):
        """Counts at each early-edge delay t (ps) for each flip-flop in turn, with the external
        asynchronous oscillator on ui_in[6]. Interleaving the flip-flops at each setting makes
        their ratios insensitive to drift of the delay."""
        self.external_data()
        rows = []
        for t in delays:
            if self.early is not None:
                t = self.set_delay(t)
            for dut in duts:
                r = self.count(dut, min_events=min_events, max_blocks=max_blocks)
                r["t_ps"] = t
                rows.append(r)
                print("t=%.1f ps dut%d events=%d trials=%d faults=%d" % (t, dut, r["events"], r["trials"], r["faults"]))
        return rows


def save_csv(rows, path="survey.csv"):
    with open(path, "w") as f:
        f.write("t_ps,dut,events,trials,blocks,faults,source\n")
        for r in rows:
            f.write("%.1f,%d,%d,%d,%d,%d,%s\n" % (r["t_ps"], r["dut"], r["events"], r["trials"],
                                                  r["blocks"], r["faults"], r["source"]))
