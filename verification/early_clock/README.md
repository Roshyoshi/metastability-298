# The early edge from `ui[5]`: layout of 5 Dec 2026

This folder holds the checks and simulations of the layout of 5 Dec 2026, whose GDS SHA-1 is
`23e4dbe53bd4115f1c500f7d207293e56820c1c6` (LEF `389d5d3c25f74f57cefd187484678cfac520bbde`). Tools: Magic
8.3.703, Netgen 1.5.334, KLayout 0.30.14, ngspice 45, PDK `gf180mcuD`, tt-support-tools 53ac72e. No chip has
been measured. Paths inside the logs are those of the machine on which they ran (`/tmp/mc`, with `~` for the home
folder).

## 1. The change

Until this layout the early observer of DUT1 to DUT4 was clocked by an on-chip current-starved delay line, set by
an analog voltage on `ua[0]`; the bank's early observer was already clocked from the pin `ui_in[5]`. In
`tools/build_master.py` the delay line (`meta_dly_cs`), its antenna diode and its wire from `ua[0]` are removed, and
`ui_in[5]` drives the early observer of DUT1 to DUT4 through `obs0` (`inv_1`) and `obs1` (`inv_2`) to
`early_clk`. The bank is unchanged. The driver of the capture edge of DUT1 to DUT4 is now `inv_4` then `inv_12`
(`cap0`, `cap1`), as that of the bank has been since 26 Nov (`verification/bank_driver/README.md`); two `inv_2`
gave a rise time of 1.22 ns at the flip-flops.

The tile stays on the analog 1x2 template (`tt_analog_1x2.def`, `analog_pins: 1`). `ua[0]` is reserved for a circuit
of its own in the empty lower part of the tile, not yet drawn; `tools/chip_gds.py` draws a Metal4 stub from the pin
to y = 4 um, below the power stripes, which the precheck requires of a used analog pin, and it connects to nothing
else. The tile has 2,012 transistors and no diode (`tools/sch_check.py`: SAME CIRCUIT).

The measurement becomes: K counted against the time *t* of the edge on `ui[5]` after the clock edge that makes the
capture edge. *d*, from the capture edge at the flip-flops to the early observer's clock, is *t* less a fixed
delay, so the slope of ln K against *t* is that against *d*. The FPGA that makes the 20 MHz clock steps *t*
(`host/README.md`).

## 2. Checks of the layout

| Check | Result | File in `layout/` |
| --- | --- | --- |
| KLayout GF180 rule deck, all rules but density | 0 violations | `drc_klayout.log`, `klayout_drc_main.lyrdb` |
| KLayout antenna deck | 0 violations | `drc_antenna.log`, `klayout_antenna.lyrdb` |
| Magic DRC, full style | 0 errors | `drc_magic.txt` |
| Netgen LVS against `layout/chip_lvs.spice` | Circuits match uniquely: 200 devices and 203 nets at the top level | `lvs_report.txt`, `lvs.log` |
| Tiny Tapeout precheck, tt-support-tools 53ac72e, on `gds/` and `lef/` | 13 of 13 checks pass | `tt_precheck.md` |
| Whole tile before and after layout: reset, START, four count pulses, *t* = 6 ns, data constant | busy high, done and fault low, no events, in both; *d* = 5.08 ns (schematic), 4.60 ns (layout) | `tb_chip_pre.log`, `tb_chip_post.log` |
| The generator's own checks (`tools/drc_lite.py`) | no rule violation, short or open; worst antenna ratio 188 of 400 | `layout/drc_lite_report.json` |
| Schematics against the netlist | `tools/sch_check.py` SAME CIRCUIT; `tools/check_focus.py` ALL SAME | |

The bank's cells and wires are the same shapes as in the layout of 26 Nov; τ of every latch is unchanged (Section 3).

## 3. Simulations on the extraction

**Post-layout benches** (`layout/run_postlayout.sh`, whole extracted tile; `results_postlayout.md` and `.txt`).
*d* is *t* − 1.40 ns at the typical corner, from *t* = 2 to 8 ns, to 0.02 ns (schematic: *t* − 0.92 ns). The delay
between the monitor pins `uio[4]` and `uio[5]` differs from *d* by −0.05 to +0.01 ns over *t* = 2 to 8 ns (−0.05 ns at *t* = 3 ns, near the floors). In trials with the data high at capture *d*
is at most 0.33 ps longer than with it low (22 ps with the delay line). At *t* = 12 ns *d* is 10.60 ns typical,
10.06 ns at slow 3.0 V −40 C, 9.29 ns at slow 3.0 V 125 C and 11.18 ns at fast 3.6 V −40 C. The controller's
timing at all four corners is within 1 % of the recorded sign-off (`verification/layout/results_postlayout.md`;
for example the `run` edge 9.53 against 9.50 ns typical, the last count settled 59.7 against 59.6 ns at slow 3.0 V
125 C); busy, done and fault are right in every run and the count pulse is 99.3 to 99.8 ns wide. With *t* = 2.0 ns (*d* = 0.60 ns, before the new value arrives) 4 of 4 counted trials are events; at slow
3.0 V 125 C with *t* = 14 ns (*d* = 11.29 ns) none is. τ from the whole-tile bench (`layout/make_tb_tau.py`, with the
fix of 0427950 for the second keeper flip-flop N3) is 136.2, 113.9 and 163.2 ps for DUT2 to DUT4 at the typical
corner. The average supply current while the controller counts, bank off and DUT2 data toggled, is 44.6 uA at the
typical corner, 38.3 and 40.1 uA at slow 3.0 V −40 C and 125 C, and 50.3 uA at fast 3.6 V −40 C; the audit of the
layout of 26 Nov found 45.85 uA at the typical corner.

**τ** (`sim/tau_*.json`, `tools/tau.py`: growth of the balanced master latch on the cut-out), in ps:

| Flip-flop | typical 3.3 V 27 C | slow 3.0 V 125 C | fast 3.6 V −40 C |
| --- | --- | --- | --- |
| DUT2 | 136.2 / 136.1 | 259.0 / 258.9 | 82.4 / 82.4 |
| DUT3 | 113.9 / 113.9 | 216.7 / 216.6 | 69.0 / 69.0 |
| DUT4 | 163.2 / 163.2 | 309.7 / 309.7 | 98.9 / 98.9 |
| N1 | 39.2 / 39.2 | 62.1 / 62.1 | 27.6 / 27.6 |
| N2 | 28.3 / 28.3 | 46.1 / 46.1 | 19.4 / 19.4 |
| N3 | 113.8 / 113.8 | 216.5 / 216.5 | 68.9 / 68.9 |

The two values are the latch released to either side. DUT2 to DUT4 agree with the extraction of the layout of 26
Nov by the same version of Magic (136.1, 113.8, 163.1 ps).

**Floors** (`sim/floors/`, `tools/floor_obs.py` and `tools/floor_bank.py`): three trials 10 ns apart on the
cut-out, the data toggled 2 ns before each capture, the edge on `ui_in[5]` bisected to 0.5 ps until the early sample
of the third trial takes the new value. *d* at the boundary, and the arrival of the new value at the selector output,
after the capture edge at the flip-flops (ns):

| Flip-flop | Floor, rising | Floor, falling | Arrival, rising | Arrival, falling |
| --- | --- | --- | --- | --- |
| DUT1 | 2.07 | 2.48 | 2.04 | 2.15 |
| DUT2 | 1.58 | 2.16 | 1.54 | 1.82 |
| DUT3 | 1.71 | 2.35 | 1.68 | 2.00 |
| DUT4 | 1.66 | 2.30 | 1.63 | 1.95 |
| DUT2, fast 3.6 V −40 C | 0.91 | 1.22 | 0.90 | 1.05 |
| DUT2, slow 3.0 V 125 C | 3.12 | 4.35 | 3.02 | 3.63 |

For the bank the boundary is given as the time of the `ui_in[5]` edge after the start of the bank's capture ramp:
N1 1.16 and 1.72 ns, N2 1.58 and 2.54 ns, N3 1.61 and 2.29 ns (rising, falling).

The first run of the slow corner (`sim/results.txt`, "bracket fails") read the early sample at 30.5 ns, which at
125 C comes before the early observer's output has switched for an edge 7.5 ns after capture. `floor_obs.py` now reads
it at 33.5 ns; the runs at the typical and the fast corner read it at 30.5 ns, where every bisection point has
switched by then, so the two give the same results there.

**Count model of DUT2** (`sim/count_dut2.txt`; `tools/tchar.py` for the clocked captures, `tools/count_model.py`).
Times are counted from the capture edge of the ordinary capture, because the early clock now comes from a pin; the
capture edge moves by 0.2 ps or less between an ordinary and a near-critical capture, so the choice does not matter
here. The straight part of ln K begins at *d* = 3.06 ns (*t* = 4.46 ns), 0.90 ns above the falling-data floor. The
counted time constant is 131.7 ps over *d* = 3.06 to 3.66 ns and 135.0 ps over 4.06 to 5.06 ns, 0.967 and 0.991 of
the latch's 136.1 ps. Events per block for each MHz of data frequency: 0.53 at *d* = 3.0 ns, 0.11 at 3.2 ns, 0.023
at 3.4 ns.

## 4. What the change does to `verification/FAILURE_SPACE.md`

That file describes the layout of 26 Nov. For this layout:

| # | Entry | Now |
| --- | --- | --- |
| 2.1 | LVS | Circuits match uniquely, 200 devices, 203 nets (Section 2) |
| 2.2 | Netlist against schematic | SAME CIRCUIT, 2,012 transistors, no diode |
| 3.1 | Trial sequence, counter, read-out | whole extracted tile at four corners: busy, done and fault right; events as the floors predict: 4 of 4 with *t* = 2 ns, 0 of 4 with *t* = 14 ns at slow 3.0 V 125 C (Section 3) |
| 4.1 | The delay cannot reach the settings the measurement needs | no longer a limit of the tile: *t* is set off the chip, and *d* = *t* − 1.40 ns over any range. It becomes a requirement on the bench: steps of known size (6.7) |
| 4.2 | Floors at other corners | DUT2 at fast 3.6 V −40 C and slow 3.0 V 125 C (Section 3); DUT1, DUT3, DUT4 and N1 to N4 at both corners on the submitted layout in `verification/corners_and_sag/` (20 Dec 2026) |
| 5.4 | The supply disturbance moves *d* | the delay-sensitive stage is gone; the path from `ui[5]` is two buffers and that from the clock the controller's capture logic, both full-swing CMOS. Not simulated with the resistive supply model |
| 5.7 | ESD on `ua[0]` | no longer applies until the reserved circuit is drawn: the pin reaches no gate or diffusion, only the stub |
| 5.8 | 3.3 V transistors over-stressed | unchanged; `ua[0]` reaches no transistor |
| 5.9 | Substrate noise on the delay line's control transistor | no longer applies |
| 5.10 | Self-heating | 38 to 50 uA while counting over the four corners (Section 3): 0.11 to 0.18 mW |
| 6.1 | K exponential where fitted | DUT2: straight from *d* = 3.06 ns, counted time constant 0.967 to 0.991 of τ (Section 3) |
| 6.4 | Noise on `ua[0]` blurs *d* | no longer applies; its place is taken by the jitter and step error of the bench's edge (6.7) |
| 6.7 | The delay steps are not what the bench source claims | open, now for both sets of flip-flops: they take the same edge. N3 against DUT3 compares the two capture and observer paths (113.8 and 113.9 ps simulated); the oscilloscope on `uio[4]` and `uio[5]` checks the steps |

## 5. How to repeat

The layout checks and the whole-tile benches: `layout/run_layout.sh` and `layout/run_postlayout.sh`, as in
`README_analog.md`. The cut-out benches need the extracted netlist flattened and cut (`tools/pexflat.py`,
`tools/cutout.py`); `sim/jobs.txt` lists the commands, with `<repo>` for the repository and `<work>` for the folder
that holds `cut.spice`. Each tool is restart-safe and writes one JSON file.
