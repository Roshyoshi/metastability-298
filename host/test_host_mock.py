#!/usr/bin/env python3
"""Runs metachar_host.py under CPython against a software model of the demo board and the tile.

The model follows src/gf180/compact_control.v at the level the host sees: start is a level, busy
rises about 300 ns later, done rises 13.107 ms after that, K is held until start is lowered, and
byte_sel picks the byte on uo_out. Events are drawn from a probability per trial that the test
sets. It checks the host's handshake, byte order, fault handling and accounting. It says nothing
about the chip itself.
"""
import sys, types, time as _t, random

# ---- minimal stand-ins for the MicroPython modules --------------------------------------------
clock = {"t": 0.0}                                   # simulated seconds


def _advance(dt):
    clock["t"] += dt
    CHIP.update()


fake_time = types.ModuleType("time")
fake_time.sleep_ms = lambda ms: _advance(ms * 1e-3)
fake_time.sleep_us = lambda us: _advance(us * 1e-6)
fake_time.ticks_ms = lambda: int(clock["t"] * 1e3)
fake_time.ticks_us = lambda: int(clock["t"] * 1e6)
fake_time.ticks_diff = lambda a, b: a - b

machine = types.ModuleType("machine")
class Pin:
    IN, OUT = 0, 1
    def __init__(self, n): self.n, self.v, self.mode = n, 0, Pin.IN
    def init(self, mode, pull=-1): self.mode = mode
    def value(self, v=None):
        if v is None: return self.v
        self.v = v
machine.Pin = Pin
machine.freq = lambda: 120_000_000

rp2 = types.ModuleType("rp2")
class PIO: OUT_LOW = 0
rp2.PIO = PIO
rp2.asm_pio = lambda **kw: (lambda f: f)
class StateMachine:
    def __init__(self, i, prog, freq, in_base, set_base):
        assert freq <= machine.freq()
        self.active_flag = 0
        CHIP.toggling = False
    def active(self, x):
        self.active_flag = x
        CHIP.toggling = bool(x)
rp2.StateMachine = StateMachine


class Port:
    def __init__(self, name, n=8, on_write=None):
        self.name, self.bits, self.on_write = name, [0] * n, on_write
    def __getitem__(self, i):
        CHIP.update(); return self.bits[i]
    def __setitem__(self, i, v):
        self.bits[i] = 1 if v else 0
        _advance(10e-6)                              # a MicroPython pin write takes some microseconds
        if self.on_write: self.on_write()
    @property
    def value(self):
        CHIP.update(); return sum(b << i for i, b in enumerate(self.bits))
    @value.setter
    def value(self, v):
        self.bits = [(v >> i) & 1 for i in range(len(self.bits))]
        if self.on_write: self.on_write()


class Chip:
    """The tile as the host sees it."""
    def __init__(self):
        self.p_event = 0.0
        self.p_func = None          # p(flip-flop, t_ps) for the survey test
        self.t_ps = 0.0
        self.p_fault_block = 0.0
        self.toggling = False
        self.static = False
        self.reset_state()
    def selected(self):
        b = BOARD
        if b.ui_in.bits[7]:
            return "N%d" % (1 + (b.ui_in.bits[2] << 1 | b.ui_in.bits[1]))
        return "DUT%d" % (1 + (b.uio_in.bits[6] << 1 | b.ui_in.bits[3]))
    def reset_state(self):
        self.run = False; self.t_run = None; self.k = 0; self.fault = 0; self.done = False
    def update(self):
        tt = BOARD
        if tt is None or not tt.enabled or not tt.clock: return
        start = tt.ui_in.bits[4]
        now = clock["t"]
        if start and not self.run:
            self.run = True; self.t_run = now + 300e-9
            self.k = 0; self.fault = 0; self.done = False
            self.decided = False
        if not start and self.run:
            self.reset_state()
        if self.run and not self.done and now >= self.t_run + 65_535 * 200e-9 + 100e-9:
            # the whole block happened: draw its result
            if self.toggling:
                p = 1.0 if self.short_d else 0.0
            elif self.static:
                p = 0.0
            elif self.p_func is not None:
                p = self.p_func(self.selected(), self.t_ps)
            else:
                p = self.p_event
            if 0 < p < 1:
                self.k = sum(1 for _ in range(65_535) if random.random() < p) if p > 0.01 else _poisson(65_535 * p)
            else:
                self.k = int(65_535 * p)
            self.nblock = getattr(self, 'nblock', 0) + 1
            self.fault = 1 if (self.p_fault_block and self.nblock % 3 == 0) else 0   # every third block
            self.done = True
        busy = self.run and now >= self.t_run and not self.done
        tt.uio_out.bits[1] = 1 if busy else 0
        tt.uio_out.bits[2] = 1 if self.done else 0
        tt.uio_out.bits[3] = self.fault if self.done else 0
        byte = (self.k >> 8) & 0xFF if tt.ui_in.bits[0] else self.k & 0xFF
        tt.uo_out.bits = [(byte >> i) & 1 for i in range(8)]


def _poisson(lam):
    # Knuth; lam is small here
    import math
    L, k, q = math.exp(-lam), 0, 1.0
    while True:
        q *= random.random()
        if q < L:
            return k
        k += 1


class Pins:
    def __init__(self):
        for name in ["ui_in%d" % i for i in range(8)] + ["uio%d" % i for i in range(8)]:
            setattr(self, name, types.SimpleNamespace(raw_pin=Pin(0), mode=Pin.IN))


class Board:
    def __init__(self):
        self.enabled = False; self.clock = 0
        self.ui_in = Port("ui_in", on_write=lambda: CHIP.update())
        self.uio_in = Port("uio_in"); self.uio_out = Port("uio_out"); self.uo_out = Port("uo_out")
        self.uio_oe_pico = Port("uio_oe_pico")
        self.pins = Pins(); self.mode = None
        proj = types.SimpleNamespace(enable=self._enable)
        self.shuttle = types.SimpleNamespace(tt_um_metastability_characterizer=proj)
    def _enable(self): self.enabled = True
    def clock_project_PWM(self, hz): self.clock = hz
    def reset_project(self, r):
        if r: CHIP.reset_state()


BOARD = None
CHIP = Chip()
CHIP.short_d = True

ttboard = types.ModuleType("ttboard"); demo = types.ModuleType("ttboard.demoboard"); mode = types.ModuleType("ttboard.mode")
class DemoBoard:
    @staticmethod
    def get():
        global BOARD
        if BOARD is None: BOARD = Board()
        return BOARD
demo.DemoBoard = DemoBoard
mode.RPMode = types.SimpleNamespace(ASIC_RP_CONTROL=1)

real_time = sys.modules["time"]
sys.modules.update({"machine": machine, "rp2": rp2, "ttboard": ttboard, "ttboard.demoboard": demo,
                    "ttboard.mode": mode, "time": fake_time})
import metachar_host as mh
sys.modules["time"] = real_time


class FakeEdge:
    def set(self, t_ps):
        CHIP.short_d = t_ps < 1000
        CHIP.t_ps = t_ps
        return t_ps


def main():
    random.seed(3)
    c = mh.Characterizer(early=FakeEdge())
    assert BOARD.clock == 20_000_000 and BOARD.uio_oe_pico.value == 0x40

    # Bring-up: static data -> 0; toggle, short delay -> 65,535; toggle, long delay -> 0
    out = c.bringup(dut=2, t_short=200, t_long=8000)
    assert out["static"] == (0, 0), out
    assert out["toggle_short_d"] == (65_535, 0), out
    assert out["toggle_long_d"] == (0, 0), out
    assert 13.1 <= out["block_ms"] <= 14.5, out

    # Byte order: K = 0x1234 must read back as 0x1234
    CHIP.p_event = 0.0
    CHIP.update()
    c.select(3)
    BOARD.ui_in[4] = 1
    _advance(20e-3)
    CHIP.k = 0x1234
    CHIP.update()
    assert c.read_k() == 0x1234
    BOARD.ui_in[4] = 0
    _advance(1e-3)

    # Selection pins
    for dut, code in mh.DUT_CODE.items():
        c.select(dut)
        assert (BOARD.uio_in.bits[6] << 1 | BOARD.ui_in.bits[3]) == code

    # Accounting with events and faulted blocks
    CHIP.p_event = 2e-3
    CHIP.p_fault_block = 0.25
    r = c.count(2, n_blocks=8)
    assert r["blocks"] == 8 and r["trials"] == 8 * 65_535 and r["faults"] >= 1, r
    assert abs(r["events"] / r["trials"] - 2e-3) < 4 * (2e-3 / r["trials"]) ** 0.5, r
    CHIP.p_fault_block = 0.0
    r = c.count(4, min_events=1000)
    assert r["events"] >= 1000 and r["faults"] == 0, r

    # A block started while done is still high must be refused
    BOARD.ui_in[4] = 1
    _advance(20e-3)
    try:
        c.block()
        raise AssertionError("block() started while done was high")
    except RuntimeError:
        pass
    BOARD.ui_in[4] = 0
    _advance(1e-3)

    # Bank selection: ui[7] high, {ui[2], ui[1]} the input; DUT selection lowers ui[7] again
    for name, (bank, code) in mh.FLIPFLOPS.items():
        if name == "N4":
            continue
        c.select(name)
        assert BOARD.ui_in.bits[7] == bank and CHIP.selected() == name, name
        if bank:
            assert (BOARD.ui_in.bits[2] << 1 | BOARD.ui_in.bits[1]) == code
    # N4 is refused until a voltage in range has been recorded
    try:
        c.select("N4")
        raise AssertionError("N4 selected without set_ua")
    except RuntimeError:
        pass
    try:
        c.set_ua(3.6)
        raise AssertionError("set_ua accepted 3.6 V")
    except ValueError:
        pass
    c.set_ua(1.5)
    assert c.select("N4") == "N4" and CHIP.selected() == "N4"

    # The bank's toggle drives uio[0] (and enables it as an RP2 output); release gives it back
    c.select("N1")
    c.toggle_data()
    assert BOARD.uio_oe_pico.value == 0x41 and BOARD.pins.uio0.mode == Pin.OUT
    c.external_data()
    assert BOARD.uio_oe_pico.value == 0x40 and BOARD.pins.uio0.mode == Pin.IN
    c.select("DUT2")
    c.toggle_data()
    assert BOARD.uio_oe_pico.value == 0x40 and BOARD.pins.ui_in6.mode == Pin.OUT
    c.external_data()

    # Survey -> save_csv -> fit_tau on counts drawn from known tails
    import math, os, tempfile, fit_tau
    tau = {"DUT2": 136.1, "DUT3": 113.9, "N1": 39.2, "N4": 193.0}
    t_ref = {"DUT2": 4500.0, "DUT3": 4500.0, "N1": 3000.0, "N4": 3000.0}
    CHIP.p_func = lambda ff, t: min(1.0, 2e-3 * math.exp(-(t - t_ref[ff]) / tau[ff]))
    rows = []
    for ffs, delays in ((["DUT2", "DUT3"], range(4500, 5101, 100)), (["N1"], range(3000, 3161, 20)),
                        (["N4"], range(3000, 3801, 100))):
        rows += c.survey(ffs, list(delays), min_events=400, max_blocks=20_000)
    CHIP.p_func = None
    path = os.path.join(tempfile.mkdtemp(), "survey.csv")
    mh.save_csv(rows, path)
    data = fit_tau.load(path)
    assert set(data) == {"DUT2", "DUT3", "N1", "N4@1.500V"}, set(data)
    for ff, s_true in tau.items():
        key = "N4@1.500V" if ff == "N4" else ff
        f = fit_tau.fit(data[key])
        assert abs(f["slope_ps"] - s_true) < 4 * f["err_ps"] + 0.02 * s_true, (ff, f["slope_ps"], f["err_ps"])
        print("survey %-9s true %6.1f ps, fitted %6.1f +/- %.1f ps" % (key, s_true, f["slope_ps"], f["err_ps"]))
    print("mock test passed:", out)


if __name__ == "__main__":
    main()
