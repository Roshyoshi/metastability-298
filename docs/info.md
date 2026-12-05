## How it works

This tile measures how quickly four GF180 flip-flops recover from
metastability: their time constant τ. It uses the on-chip early/late method of
Beer et al. (ISCAS 2011).

One capture edge clocks the same asynchronous data into all four flip-flops
under test:

| DUT | Flip-flop |
| --- | --- |
| 1 | library `dffq_1` |
| 2 | NAND flip-flop, baseline sizing |
| 3 | NAND flip-flop, keeper doubled |
| 4 | NAND flip-flop, forward gate doubled |

A bank of three more flip-flops, two of them faster designs, is read by the
same controller. It is described under "Bank of faster flip-flops" below.

A 4:1 selector picks one output. An early observer samples it a short delay
*d* after capture, and the controller samples it again at 50 ns and 100 ns,
when it has certainly settled. When the early sample disagrees with the late
one, the flip-flop was still undecided at *d*, and that trial counts as an
event.

The early observer is clocked from the pin `ui[5]`. The bench sends one rising
edge per trial, a time *t* after the clock edge that makes the capture edge,
and steps *t* off the chip. All other steps of a 200 ns trial are timed by the
20 MHz clock:

| Time | Step |
| --- | --- |
| 0 ns | capture |
| *d* = *t* − 1.40 ns (typical corner) | early sample, from the edge on `ui[5]` |
| 50 ns | first late sample |
| 100 ns | second late sample |
| 150 ns | count |

A block is 65,535 trials, about 13.1 ms. The 16-bit result K is the number of
trials whose early sample disagreed with the second late sample. `fault` is set
if the two late samples ever disagreed, which means the reference itself had
not settled.

The fraction of trials still undecided at *d* falls as e^(−d/τ), so the slope
of ln(K) against *d* is −1/τ. *d* and *t* differ by a fixed delay, the path
from the clock pin to the capture edge less the path from `ui[5]` to the early
observer's clock, so the slope of ln(K) against *t* is the same. Only
differences of *t* enter the fit: the delays of the pads, of the board and of
the tile need not be known.

Every electrical number on this page comes from circuit simulation of the
extracted layout, at the typical corner, 3.3 V and 27 °C unless stated
otherwise; no chip has been measured. The layout of 5 December 2026 was
extracted with Magic 8.3.703 (`verification/early_clock/` in the repository).
Earlier layouts were also extracted with Magic 8.3.573, which gives more
capacitance on the wires; which of the two is nearer the silicon is not known,
so numbers taken from those runs name their extraction.

*d* against *t* at the typical corner:

| *t* | 2.0 ns | 3.0 ns | 4.0 ns | 5.0 ns | 6.0 ns | 7.0 ns | 8.0 ns |
| --- | --- | --- | --- | --- | --- | --- | --- |
| *d* | 0.60 ns | 1.60 ns | 2.60 ns | 3.60 ns | 4.60 ns | 5.60 ns | 6.60 ns |

The useful settings are the high ones. After a capture, the flip-flop's new
value needs 1.5 to 2.2 ns to reach the early observer, depending on the
flip-flop and on which way its output changes, and the observer needs it some
time before its own clock. Below a floor of *d* the early sample still reads
the old value, and K then counts every trial in which the output changed. The
floors in continuous operation:

| Flip-flop | Floor, rising data | Floor, falling data |
| --- | --- | --- |
| DUT1 | *d* = 2.07 ns (*t* = 3.47 ns) | *d* = 2.48 ns (*t* = 3.88 ns) |
| DUT2 | *d* = 1.58 ns (*t* = 2.98 ns) | *d* = 2.16 ns (*t* = 3.56 ns) |
| DUT3 | *d* = 1.71 ns (*t* = 3.11 ns) | *d* = 2.35 ns (*t* = 3.75 ns) |
| DUT4 | *d* = 1.66 ns (*t* = 3.06 ns) | *d* = 2.30 ns (*t* = 3.70 ns) |

Above its floor K falls with *d*, slowly at first. For DUT2 the straight part
of ln(K) begins at *d* = 3.06 ns (*t* = 4.46 ns), 0.90 ns above the
falling-data floor, and its slope is that of the selected output: 131.7 ps
over 3.06 to 3.66 ns and 135.0 ps over 4.06 to 5.06 ns, 0.967 and 0.991 of
the latch's τ. On the layout of 26 Nov 2026 (8.3.573) the same model gave 129
and 135 ps, 0.91 and 0.95 of τ. The other three flip-flops were not computed
this way.

The delay from the clock pin to the capture edge moves with process, supply
and temperature, so *d* at a given *t* does too: at *t* = 12 ns *d* is
10.60 ns at the typical corner, 11.18 ns at the fast one (3.6 V, −40 °C) and
9.29 ns at the slow one (3.0 V, 125 °C). With the arrival of the new value,
which also moves, the floors of DUT2 lie at *t* = 1.73 and 2.04 ns at the fast
corner (*d* = 0.91 and 1.22 ns) and at *t* = 5.83 and 7.06 ns at the slow one
(*d* = 3.12 and 4.35 ns). The slope is not affected.

τ of the master latch of the three NAND flip-flops:

| Extraction | DUT2 | DUT3 | DUT4 | DUT3 / DUT2 | DUT4 / DUT2 |
| --- | --- | --- | --- | --- | --- |
| Magic 8.3.703, layout of 5 Dec 2026 | 136.1 ps | 113.9 ps | 163.2 ps | 0.837 | 1.199 |
| Magic 8.3.573, layout of 26 Nov 2026 | 142.6 ps | 119.2 ps | 169.2 ps | 0.836 | 1.187 |

The latches are the same cells in both layouts. At the slow corner (3.0 V,
125 °C) τ is 259.0, 216.7 and 309.7 ps, and at the fast corner (3.6 V, −40 °C)
82.4, 69.0 and 98.9 ps (8.3.703). τ of DUT1, the library flip-flop, was not
computed on the extracted layout.

## How to test

1. Supply the 20 MHz clock. Hold `rst_n` low for at least two rising clock
   edges, then release it.
2. Choose a flip-flop with `{uio[6], ui[3]}`: 00 = DUT1, 01 = DUT2, 10 = DUT3,
   11 = DUT4. Hold `ui[7]` low.
3. Drive `ui[5]` (`early_clock`) with one rising edge per trial: a 5 MHz
   square wave locked to the 20 MHz clock, whose rising edge follows the clock
   edge that makes the capture edge (the one after which `uio[4]` rises) by
   the delay *t*.
4. Drive `ui[6]` (`data_in`) with a free-running square wave that is not
   derived from the 20 MHz clock, so its edges land at random times relative
   to capture.
5. Raise `ui[4]` (`start`) and hold it high. `busy` (`uio[1]`) goes high about
   200 to 400 ns later.
6. Wait for `done` (`uio[2]`), about 13.1 ms later.
7. Read K: with `ui[0]` (`byte_sel`) low, `uo[7:0]` is the low byte; with it
   high, the high byte. Discard the block if `fault` (`uio[3]`) is high.
8. Lower `start`. This clears K, `done` and `fault` for the next block.

Before measuring, check the tile without the square wave. With `data_in` held
constant, every block gives K = 0. With `data_in` changed once per trial, far
from the capture edge (for example toggled at each falling edge of `uio[4]`),
every trial changes the flip-flop's output: with *t* = 0.2 ns the early sample
comes before the capture and K = 65,535; with *t* = 8 ns it sees every change
and K = 0. Stepping *t* up between the two shows the floors: K falls to about
32,767 where *d* passes the rising-data floor and to 0 where it passes the
falling-data floor. These limit the measurement from below, and they move with
process, supply and temperature.

Then measure with the square wave on `data_in`, for several values of *t* and
each flip-flop, and fit ln(K) against *t*. Use only settings in the straight
part, which begins about 0.9 ns above the falling-data floor (DUT2: *d* above
about 3.06 ns, *t* above about 4.46 ns). There a block holds about one event
or fewer: for DUT2 the simulation gives 0.53 events per block for each MHz of
data frequency at *d* = 3.0 ns, 0.11 at 3.2 ns and 0.023 at 3.4 ns. Sum K
over many blocks at each setting (100 events give about 10 % on that point) and fit the sums. The four flip-flops and the bank
share the one edge on `ui[5]`, so ratios of τ do not depend on the size of the
steps of *t*.

`uio[4]` and `uio[5]` carry buffered copies of the capture clock and the early
sample clock. They show *d* on an oscilloscope: in simulation the delay between
the two pins differs from *d* by −0.05 to +0.01 ns over *t* = 2 to 8 ns,
and grows by 0.03 ns from *t* = 4 to 8 ns, under 1 % of the change of *d*. They
are a check on the steps of *t* and on the floors; the fit of τ against *t* does
not need them.

## Bank of faster flip-flops (added 25 November 2026)

The tile holds a second set of flip-flops under test, the bank, read by the
same controller and counter as the four above:

| Bank input | Flip-flop | τ typical | τ slow | τ fast |
| --- | --- | --- | --- | --- |
| N1 | NAND flip-flop of 3.3 V library cells (`gf180mcu_as_sc_mcu7t3v3`), forward and keeper gates of strength 4 | 41.5 ps | 65.6 ps | 29.3 ps |
| N2 | jamb-latch flip-flop drawn from 3.3 V transistors | 29.6 ps | 48.1 ps | 20.3 ps |
| N3 | copy of DUT3 | 119.3 ps | 226.8 ps | 72.3 ps |

τ is that of the master latch, simulated on the extracted layout (8.3.573):
typical corner at 3.3 V and 27 °C, slow corner at 3.0 V and 125 °C, fast
corner at 3.6 V and −40 °C.


The bank has its own data input (`uio[0]`), its own capture edge, made from
the 20 MHz clock once per 200 ns trial, and its own early observer, clocked
from the same pin `ui[5]` as that of DUT1 to DUT4. With τ of 30 to 40 ps the
delay has to move in steps of about 15 ps of known size, which the clock
manager of an FPGA provides.

`ui[7]` (`bank_enable`) chooses what the controller reads. Low: the selected
output and early sample of DUT1 to DUT4, through two 2:1 multiplexers, and
everything above applies. High: those of the bank. `{ui[2], ui[1]}` selects
the bank input: 00 = N1, 01 = N2, 10 = N3, 11 = a constant 0.

To measure a bank flip-flop:

1. Supply the 20 MHz clock and hold `rst_n` low for at least two rising clock
   edges, so that the bank's trial counter starts in step with the
   controller's.
2. Raise `ui[7]` and choose the flip-flop with `{ui[2], ui[1]}`.
3. Drive `uio[0]` (`bank_data_in`) with a free-running square wave that is not
   derived from the 20 MHz clock.
4. Drive `ui[5]` (`early_clock`) with the edge described in "How to test",
   step 3.
5. Raise `start`, wait for `done` and read K as in steps 5 to 8 above.
6. Repeat for several values of *t* and fit ln(K) against *t*. The slope is
   −1/τ.

Simulated timing of the bank path on the layout of 26 Nov 2026 (8.3.573,
typical corner; in brackets the fast and the slow corner, from the runs with
N2). The bank is unchanged in the layout of 5 Dec 2026; `ui[5]` now also
drives the early observer of DUT1 to DUT4:

| Quantity | Value |
| --- | --- |
| Clock pin to the bank's capture edge at the flip-flops | 1.77 ns (1.05 ns, 3.40 ns) |
| `ui[5]` pin to the clock of the early observer | 0.27 ns (0.17 ns, 0.49 ns) |
| Capture edge to new value at the early observer, N1 | 1.22 ns rising, 1.38 ns falling |
| Capture edge to new value at the early observer, N2 | 1.63 ns rising, 2.24 ns falling (1.02 and 1.42 ns, 3.02 and 4.12 ns) |
| Capture edge to new value at the early observer, N3 | 1.66 ns rising, 1.96 ns falling |

The bank's capture edge comes 0.30 ns before the capture edge of DUT1 to DUT4. An early sample taken before the new value arrives reads the old
one, and K then counts every trial in which the output changed; so K starts
to fall when the `ui[5]` edge is about 2.7 to 3.7 ns after the clock edge at the typical corner, and the straight part of ln(K) lies above that.
One step of 15 ps is half of τ for N2, so the fall from full count to less
than one event per block takes some tens of steps.

**Capture driver of the bank, changed on 26 Nov 2026.** On the layout of 25
Nov the bank's capture edge reached N1, N2 and N3 with a rise time of about 1
ns. The slave of N2 is opened by this edge, and most of the lateness of its
latch was hidden behind it: the simulated count of N2 fell with a local time
constant of 7 to 14 ps, not with the 29.6 ps of the latch. The two inverters
that drive the edge were therefore replaced by stronger ones. The edge now
rises in 0.29 ns, and in the same simulation the last output crossing of N2
follows a time constant of 24 to 29 ps; the predicted count falls with 28.7
ps. Nothing above the bank was changed, and τ of all six latches is the same
as before. Details: `verification/bank_driver/README.md` in the repository.

Check the bank before measuring. With bank input 11 every block gives K = 0.
With `uio[0]` changed once per trial, far from the capture edge, a `ui[5]`
edge 0.2 ns after the clock edge gives K = 65,535 and one 6 ns after it gives
K = 0 (simulated for N2: 4 events in 4 counted trials, and 0 in 4). N3
is the same circuit as DUT3 measured through the bank's capture edge and
observer: the two values of τ from one chip should agree (113.8 and 113.9 ps
simulated, 8.3.703), which tests the bank's path.

## Early edge from `ui[5]` (changed on 5 December 2026)

Until 5 December 2026 the early sample of DUT1 to DUT4 was clocked by an
on-chip current-starved delay line, set by an analog voltage on `ua[0]`, while
the bank's was already clocked from `ui[5]`. The delay line, its control
transistor, its antenna diode and the wire from `ua[0]` were removed, and the
early observer of DUT1 to DUT4 is now clocked from `ui[5]` through two buffers.
The reasons:

- The off-chip edge moves in steps of known size. The delay line needed a
  voltage held to about 1 mV and a calibration of *d* against it on every chip,
  at every corner.
- Both sets of flip-flops are now measured against one source, so N3 against
  DUT3 compares the two paths and not two different delay generators.

The tile stays on the analog 1x2 template. `ua[0]` is reserved for a circuit of
its own in another part of the tile, not yet drawn; for now it carries only a
short stub of metal and connects to nothing. Leave it unconnected.

The driver of the capture edge of DUT1 to DUT4 was strengthened at the same
time, as that of the bank was on 26 November: `inv_4` then `inv_12` in place
of two `inv_2`, which made a rise time of 1.22 ns at the flip-flops. τ of
every latch is unchanged. Checks of this layout: KLayout DRC and antenna 0
violations, Magic DRC 0, Netgen LVS "Circuits match uniquely", the Tiny
Tapeout precheck 13 of 13 (`verification/early_clock/README.md`).

## Supply current and physical checks

Simulated on the extracted layout at the typical corner, the tile draws about
45 µA from the 3.3 V supply while it counts. On the layout of 26 Nov
2026, with the delay line, the audit found 46 µA (53 µA with the bank
selected), about 20 µA in reset with the clock running, and 5 nA with the
clock stopped; the peaks at each capture edge were 1.9 to 4.5 mA. Measure the
supply current before reading any count: a value many times larger points to a
fault.

In trials in which `data_in` is high at the capture edge, *d* is at most
0.3 ps longer than in trials in which it is low, far below a step of *t*; with
the delay line it was 22 ps.

The tile's supply is 3.3 V. N1 and N2 are built from 3.3 V transistors and
must not be run above 3.6 V.

The audit of the layout for supply voltage drop, current density, latch-up
distances and coupling, and the list of ways the tile could fail with the
check that covers each, are in the repository: `verification/physical/README.md`
and `verification/FAILURE_SPACE.md`. The audit was made on the layout of 26
Nov 2026; `verification/early_clock/README.md` lists what the change of 5 Dec
2026 alters in it.

## External hardware

- Asynchronous square-wave source for `data_in` (`ui[6]`): a function
  generator or a crystal oscillator with its own time base, at a few MHz but
  not a multiple or simple fraction of 5 MHz, the trial rate. K is
  proportional to its frequency. A second output of the microcontroller that
  makes the 20 MHz clock will not do: its edges fall at a few fixed points
  relative to capture. For the bank, a second such source for `uio[0]`.
- A source of the 20 MHz clock and of a 5 MHz clock for `ui[5]` locked to it,
  with a phase adjustable in steps of known size: about 15 ps for the bank,
  a few tens of ps suffice for DUT1 to DUT4 (τ of 114 to 163 ps). The clock
  manager of an FPGA board does this. The demo board's RP2 alone cannot.
- Microcontroller or logic analyzer to raise `start`, wait for `done`, and read
  the two result bytes. `host/metachar_host.py` in the repository does this
  from the demo board's RP2.
- Oscilloscope on `uio[4]` and `uio[5]` to check *d* and the steps of *t*:
  not needed for τ.
