# Measuring the chip

Programs for the measurement described in `docs/info.md`. None has been run on hardware: no chip exists yet.

| File | Runs on | What it does |
|---|---|---|
| `metachar_host.py` | the demo board's RP2040 or RP2350, MicroPython with the Tiny Tapeout SDK (`ttboard`) | Selects the project, clocks it at 20 MHz, runs blocks and reads K, runs the bring-up checks, the toggle scan and the survey, and writes a CSV file |
| `fit_tau.py` | a computer, Python 3 with numpy | Fits ln(K) against the delay *t* of the early edge by Poisson maximum likelihood and prints τ, its error, the local slopes and the ratios of τ; `--selftest` checks the fit on synthetic counts |
| `test_host_mock.py` | a computer, Python 3 | Runs `metachar_host.py` against a software model of the board and the tile, to check its handshake, byte order, fault handling, accounting, the selection of DUT1 to DUT4 and N1 to N4, the refusal of N4 without a recorded `ua[0]` voltage, and the chain survey → `save_csv` → `fit_tau` on counts drawn from known tails |
| `harness_log.py` | a computer, Python 3 | Turns the UART log of the FPGA harness (branch `design/fpga-harness-15ps`, folder `fpga/`) into the same `survey.csv`, so `fit_tau.py` fits either source |

    python3 fit_tau.py --selftest            # synthetic counts, labelled as such; no measurement
    python3 test_host_mock.py                # host program against a model; no hardware
    python3 harness_log.py uart.log -o survey.csv --step 14.88   # FPGA harness log -> survey.csv

Flip-flops are named `DUT1` to `DUT4` and `N1` to `N4` in the programs and in the data file (`1` to `4` in older files
still mean DUT1 to DUT4). `fit_tau.py` fits N4 separately at each recorded `ua[0]` voltage and prints the ratios
DUT1, DUT3 and DUT4 to DUT2, N2 to N1, and the two checks of the instrument, N3/DUT3 and N4 at 3.3 V over N1, which
should both be 1.

## The bench

- **Data.** A square wave on `ui[6]` from a source with its own time base: a function generator or a crystal
  oscillator. Choose a frequency of a few megahertz that is not a multiple or simple fraction of 5 MHz, the trial
  rate. The RP2 cannot make this signal: everything it produces is derived from the clock that also makes the
  20 MHz, so its edges would fall at a few fixed positions relative to capture. Check the independence on the chip:
  K divided by the data frequency must not change when the frequency is moved by a few percent.
- **Early edge.** `ui[5]` clocks the early observer of DUT1 to DUT4 and of the bank. It needs one rising edge per
  trial: a 5 MHz square wave locked to the 20 MHz clock, whose rising edge follows the clock edge that makes the
  capture edge (the one after which `uio[4]` rises) by an adjustable delay *t*. τ is 110 to 170 ps (DUT1 to DUT4)
  and 30 to 120 ps (the bank), so *t* has to move in steps of a few tens of picoseconds of known size: the clock
  manager of an FPGA board does this, and the same board then makes the 20 MHz clock. The RP2 alone cannot. Class
  `EarlyEdge` only records the setting; replace its `set()` with the driver of the FPGA. Only differences of *t*
  enter the fit, so the delays of the pads and of the board need not be known. The FPGA harness on branch
  `design/fpga-harness-15ps` makes both clocks itself, steps *t* by 14.88 ps (1/56 of a 1200 MHz VCO period), runs
  the blocks and prints the counts on its UART; `harness_log.py` turns that log into `survey.csv`.
- **Bank data.** N1 to N4 take their data on `uio[0]`, DUT1 to DUT4 on `ui[6]`; the same oscillator may drive both.
  For the static and toggle tests the program drives the pin of the selected group and releases it afterwards.
- **Oscilloscope** on `uio[4]` (capture monitor) and `uio[5]` (early-sample monitor), to measure the delay *M*
  between them with averaging. It checks the steps of *t* and shows where the floors lie in *d*; the fit of τ does
  not need it, because the slope against *t* is the slope against *d*.
- **`ua[0]` (since 6 Dec 2026).** The supply of the bank flip-flop N4 (bank input 11). Hold it at 0 V unless N4 is
  measured; then set it from 1.2 V to the 3.3 V supply with a low-noise source and at least 100 nF at the board
  pin, and record the voltage there with each block. The programs here do not set it: after setting it on the
  bench, call `c.set_ua(volts)`, which records it in every row that follows; `select("N4")` is refused until a
  voltage between 1.2 and 3.3 V has been recorded.

## Procedure

1. Power, clock, reset: `c = Characterizer(EarlyEdge())`.
2. Bring-up, without the oscillator: `c.bringup()`. Constant data must give K = 0; data toggled once per trial must
   give K = 65,535 with *t* = 0.2 ns (the early sample comes before the capture) and K = 0 with *t* = 8 ns. One block
   takes about 13.1 ms.
3. Toggle scan, without the oscillator: `c.toggle_scan(dut, delays)` for each flip-flop, with *t* stepped up from
   about 4 ns. The fraction of events falls from 1 to about 1/2 where the rising (or falling) outputs start to be
   caught, and to 0 where both are: those are the two floors. Measure *M* at each.
4. Survey, with the oscillator: `rows = c.survey(["DUT2", "DUT3", "DUT4", "DUT1"], delays)` (or the bank,
   `["N1", "N2", "N3"]`; N4 after `c.set_ua(v)`, one voltage at a time) over delays *t* above the upper floor found
   in step 3, then `save_csv(rows)`. In the straight part a block holds about one event or fewer, so `survey()` sums
   blocks at each setting until 200 events are counted or 300,000 blocks (about 66 min) have run. Taking every
   flip-flop at one setting before moving to the next makes a drift of the delay common to all of them.
5. Fit: `python3 fit_tau.py survey.csv --dmin <ps> --dmax <ps>`, with the limits in *t*, over the straight part
   only: the local slopes printed for neighbouring settings must agree within their errors. The deviance per degree
   of freedom near 1 shows that the points scatter as counting predicts; well above 1, the range reaches into the
   shoulder above the floor or the delay drifted.
6. Checks: repeat one flip-flop with the data frequency changed by a few percent (the slope and K per unit
   frequency must not change), and repeat the first setting at the end (its count must agree within counting
   error).
