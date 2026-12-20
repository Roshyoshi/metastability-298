# Floors at the slow and fast corners, and the supply of N4 from 1.2 to 1.6 V (20 Dec 2026)

This folder closes two items that the documentation of 20 Dec 2026 listed as open: the floors of DUT1, DUT3 and DUT4
had been computed at the typical corner only (those of DUT2 at all three), and the sag of N4's supply had been
simulated at 3.3 and 2.0 V only, with a bound in its place from 1.2 to 1.6 V. The floors of N1 to N4 at the slow and
fast corners, which no earlier run had computed, are added.

## How it was run

The layout is the submitted one, `gds/tt_um_metastability_characterizer.gds` of commit cd91b39 (SHA-1
`381b218151951251ee96f7e7462cae2433f3f195`).

- **Tools.** Magic 8.3.703 built from git; the gf180mcuD Magic technology files preprocessed from open_pdks e8daeda
  (1.0.594) with the gf180mcuD definitions of its Makefile; the transistor models of gf180mcu_fd_pr at the commit that
  open_pdks pins (6e186e9, from `fossi-foundation/globalfoundries-pdk-libs-gf180mcu_fd_pr`); ngspice 42.
- **Extraction.** `tools/extract.tcl` is the extraction part of `layout/magic_checks.tcl` without the DRC; it took
  6 s. The cut-out is `verification/analog_pin/tools/cutout.py` (82 cells, 2,452 capacitors kept).
- **Check of the setup.** τ of N4 at V_UA = 1.5 V, typical corner, came out 193.072 and 193.023 ps (latch released
  to either side), the values in `verification/analog_pin/sim/tau_corners.json` to the last digit. The rising-data
  floor of DUT2 at the typical corner came out *d* = 1.582 ns against 1.576 ns on the layout of 5 Dec 2026
  (`verification/early_clock/sim/floors/`), 6 ps later.
- **Benches.** `verification/early_clock/tools/floor_obs.py` (DUT1 to DUT4), `verification/early_clock/tools/floor_bank.py`
  (N1 to N3), `verification/analog_pin/tools/floor_bank.py` (N4, V_UA equal to the corner's supply) and
  `verification/analog_pin/tools/droop.py`, unchanged. The commands are in `sim/jobs.txt` (`<repo>` the repository,
  `<work>` the folder of the cut-out, `<out>` this folder's `sim/`); the results are in `sim/floors/` and
  `sim/droop_low.json`. 31 runs, about 15 min each.

## Floors at the slow and fast corners

The method is that of `verification/early_clock/README.md`: three trials 10 ns apart, the data toggled 2 ns before
each capture, the edge on `ui_in[5]` bisected until the early sample of the third trial takes the new value. The table
gives the floor of each flip-flop at the two corners, so that a sweep on the bench can start above it whichever corner
the chip turns out to be near.

DUT1, DUT3 and DUT4: *d* at the boundary and the arrival of the new value at the selector output, after the capture
edge at the flip-flops (ns).

| Flip-flop | Corner | Floor, rising | Floor, falling | Arrival, rising | Arrival, falling |
| --- | --- | --- | --- | --- | --- |
| DUT1 | slow 3.0 V 125 C | 4.11 | 4.93 | 4.01 | 4.21 |
| DUT3 | slow 3.0 V 125 C | 3.39 | 4.78 | 3.29 | 4.03 |
| DUT4 | slow 3.0 V 125 C | 3.30 | 5.16 | 3.20 | 4.42 |
| DUT1 | fast 3.6 V −40 C | 1.20 | 1.42 | 1.19 | 1.25 |
| DUT3 | fast 3.6 V −40 C | 0.99 | 1.33 | 0.98 | 1.15 |
| DUT4 | fast 3.6 V −40 C | 0.96 | 1.30 | 0.95 | 1.12 |

With DUT2 (`verification/early_clock/README.md`: 3.12 and 4.35 ns slow, 0.91 and 1.22 ns fast), the highest floor of
DUT1 to DUT4 is DUT4's falling-data floor at the slow corner, 5.16 ns, against 2.48 ns (DUT1, falling) at the typical
corner.

N1 to N4: the boundary as the time of the `ui_in[5]` edge after the start of the bank's capture ramp, and the arrival
of the new value at the bank selector (ns). N4 is supplied at V_UA equal to the corner's supply, where it is N1 behind
its level shifter.

| Flip-flop | Corner | Floor, rising | Floor, falling | Arrival, rising | Arrival, falling |
| --- | --- | --- | --- | --- | --- |
| N1 | slow 3.0 V 125 C | 2.30 | 3.46 | 2.07 | 2.55 |
| N2 | slow 3.0 V 125 C | 3.08 | 4.91 | 2.85 | 3.99 |
| N3 | slow 3.0 V 125 C | 3.25 | 4.77 | 3.02 | 3.83 |
| N4 | slow 3.0 V 125 C | 2.60 | 4.38 | 2.36 | 3.44 |
| N1 | fast 3.6 V −40 C | 0.68 | 1.00 | 0.66 | 0.78 |
| N2 | fast 3.6 V −40 C | 0.99 | 1.60 | 0.97 | 1.38 |
| N3 | fast 3.6 V −40 C | 0.92 | 1.30 | 0.89 | 1.08 |
| N4 | fast 3.6 V −40 C | 0.81 | 1.38 | 0.78 | 1.15 |

At the typical corner (`verification/early_clock/README.md`, `verification/analog_pin/README.md`) the same boundaries
are N1 1.16 and 1.72 ns, N2 1.58 and 2.54 ns, N3 1.61 and 2.29 ns, N4 1.37 and 2.32 ns. The level shifter delays N4
behind N1 by 0.30 and 0.92 ns at the slow corner and 0.13 and 0.38 ns at the fast corner (rising, falling), against
0.21 and 0.60 ns at the typical corner.

The floors move by a factor of about three between the fast and the slow corner, as the delays of the cells do. The
bench finds the floor of its own chip by the toggle scan (`host/README.md`, step 3); these tables give the range in
which to look.

## Supply of N4 from 1.2 to 1.6 V

The bench of `verification/analog_pin/README.md` (Section 4, "Supply of N4"): `ua[0]` fed from an ideal source
through 500 ohm and decoupled by 31 pF on the tile; N4's master latch held at balance for a dwell time, then released
with its nodes 10 uV apart; τ of the release against the same with an ideal supply on the tile. The dwell is 4 ns
from 1.4 to 1.6 V and about ten time constants below that (7 ns at 1.3 V, 17 ns at 1.2 V). Typical corner, 27 C:

| V_UA | Dwell | Supply at the release | Sag | τ, pad path | τ, ideal supply | Change |
| --- | --- | --- | --- | --- | --- | --- |
| 1.6 V | 4 ns | 1.59569 V | 4.31 mV | 137.28 ps | 135.07 ps | +1.6 % |
| 1.5 V | 4 ns | 1.49757 V | 2.43 mV | 195.76 ps | 193.04 ps | +1.4 % |
| 1.4 V | 4 ns | 1.39881 V | 1.19 mV | 328.58 ps | 324.97 ps | +1.1 % |
| 1.3 V | 7 ns | 1.29922 V | 0.78 mV | 680.52 ps | 674.24 ps | +0.9 % |
| 1.2 V | 17 ns | 1.19952 V | 0.48 mV | 1719.33 ps | 1709.08 ps | +0.6 % |

With the runs at 3.3 V (+0.4 %) and 2.0 V (+1.9 %), the change of τ through the pad path is below 2 % at every
voltage simulated, and it has one sign: a longer event ends on a lower supply. The bound that the documentation gave
in place of these runs, at most 5.6 % at 1.5 V and 0.7 % at 1.2 V, holds. Over the same range τ itself changes by a
factor of about 44 (39.2 ps at 3.3 V, 1.71 ns at 1.2 V).
