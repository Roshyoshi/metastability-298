# FPGA harness

The bench for the returned chip: an Arty A7 (Artix-7, XC7A35T or XC7A100T) that makes the chip's 20 MHz clock and the
early edge on `ui[5]`, steps that edge in 14.88 ps steps, runs one block per step and prints the counts on its UART.
Written by Roshan Hegde (25 Nov 2026, branch `design/fpga-harness`, then for the tile of 26 Nov 2026); changed on
20 Dec 2026 for the submitted chip (commit cd91b39) and for a step half as large. Not yet run on hardware.

| File | What it is |
|---|---|
| `rtl/tt_harness_top.v` | Top level: clocks, chip reset, alignment of the early edge to the capture slot, sweep, UART lines |
| `rtl/phase_stepper.v` | Walks the MMCM's dynamic fine phase shift to a target position |
| `rtl/slot_probe.v` | Finds in which 50 ns slot of a trial the capture and the early edge each sit |
| `rtl/uart_tx.v` | 115200 8N1 transmitter |
| `arty_a7.xdc` | Pins and timing constraints for the Arty A7 |
| `sim/tb_harness.v`, `sim/tt_chip_model.v`, `sim/xilinx_stubs.v` | Testbench: the harness against the real controller (`src/gf180/compact_control.v` on the cell models) and a behavioral front end of the submitted chip; behavioral stand-ins for BUFG, ODDR and MMCME2_ADV |

## The step

One MMCM runs its VCO at 100 MHz x 12 = 1200 MHz and makes two 20 MHz clocks, one for the chip's `clk` and one whose
phase it shifts. A dynamic fine phase shift moves an MMCM output by 1/56 of the VCO period per step (Xilinx UG472), so
one step is 1 / (1200 MHz x 56) = 14.88 ps. The early edge is the shifted 20 MHz clock divided by four in the fabric,
one rising edge per 200 ns trial; an output of the MMCM divides by at most 128, so 5 MHz cannot come from the MMCM
directly at this VCO. The step size per time constant: DUT2 136 / 14.88 = 9.1 steps, N1 39 / 14.88 = 2.6, N2
28 / 14.88 = 1.9. The harness of 25 Nov ran the VCO at 600 MHz, 29.76 ps per step (4.6, 1.3 and 0.95 steps per tau).

1200 MHz is the top of the VCO range that the Artix-7 data sheet (DS181) gives for the -1 speed grade of the Arty's
devices; Vivado's checks refuse a configuration out of range, so a failed implementation says the board's part is
different.

## Simulation

    iverilog -g2012 -s tb_harness -P tb_harness.INIT_SLOT=1 -P tb_harness.BANK=1 -P tb_harness.SEL=0 \
      -o build/fpga/tb.vvp fpga/rtl/*.v fpga/sim/*.v src/gf180/compact_control.v test/models/gf180_cells.v
    vvp -n build/fpga/tb.vvp > uart.log
    python3 host/harness_log.py uart.log -o survey.csv --trials 1023     # the testbench's blocks are 1023 trials

Results of 20 Dec 2026 (iverilog 12; the chip model's tau is 1 ns x (1 + input/4), far above silicon, so that a short
block shows a slope): the alignment found the capture slot from all four starting slots (`# A 2`, `# A 1`, `# A 0`,
`# A 3` for INIT_SLOT 0 to 3), every sweep ran to `# Z 0` without a fault, and fitting the logs with `host/fit_tau.py`
over the tail gave tau within 1.5 standard errors of the model's for N1 (four starting slots), DUT2, DUT4 and N4:

| Run (INIT_SLOT, flip-flop) | Model tau | Fitted tau |
|---|---|---|
| 0, N1 | 1000 ps | 991 +/- 46 ps |
| 1, N1 | 1000 ps | 1048 +/- 50 ps |
| 2, N1 | 1000 ps | 1070 +/- 52 ps |
| 3, N1 | 1000 ps | 982 +/- 47 ps |
| 2, DUT2 | 1250 ps | 1341 +/- 61 ps |
| 3, DUT4 | 1750 ps | 1677 +/- 71 ps |
| 1, N4 | 1750 ps | 1799 +/- 75 ps |

The fitted values carry the step size: a wrong step would scale all of them. The alignment moves the early edge by up
to three slots, 10,080 steps, before the sweep, so the runs also check that the divider keeps its count while the
phase moves through whole periods. The stand-in for the MMCM is behavioral; the hardware's own phase-shift behaviour,
the pin delays and the timing closure are checked only on the board.
