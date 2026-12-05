# Pictures and graphs of the tile

Every picture here shows the layout of 5 Dec 2026 (GDS SHA-1 `23e4dbe53bd4115f1c500f7d207293e56820c1c6`): the
early observer of DUT1 to DUT4 clocked from `ui_in[5]`, the delay line removed, and the analog pin `ua[0]` kept,
reserved, with a Metal4 stub that connects to nothing. It is not yet on the shuttle: the shuttle's record names
02c3891, the layout of 26 Nov 2026. Each picture was made by the tool named below; none was drawn by hand or by a
script of this repository. They were made on 5 Dec 2026. The scripts and commands are in `src/`.

## Layout

| File | Tool | Contents |
| --- | --- | --- |
| `tile_tinytapeout_render.png` | Tiny Tapeout `tt_tool.py --project-dir . --create-png` (tt-support-tools 53ac72e), with `GDS_PATH` set to the GDS | the whole 346.64 x 325.36 um tile, in the colours of the Tiny Tapeout render; the small square at the bottom edge, near the right, is the stub on `ua[0]` |
| `tile_tinytapeout_render_cells.png` | the same render, cropped to x = 146 to 340 um, y = 159 to 325 um | the cells. From the top: the pin drivers, nine controller rows, the rows of DUT4, DUT3 and DUT2 (short, on the right), the front-end row with DUT1, the selector, the early observer with its two buffers and the capture driver, and the four rows of the bank. The lowest row, of 3.3 V cells, holds N2 (left) and N1 |
| `klayout_cells.png` | KLayout 0.30.14 (Python module, `LayoutView`), layer properties `gf180mcu.lyp` of the PDK; `src/klayout_views.py` | the same area in KLayout |
| `klayout_three_nand_flipflops.png` | as above | the rows of DUT2 (bottom), DUT3 and DUT4 (top), nine cells each |
| `klayout_early_observer_buffers.png` | as above | in the front-end row: `obs0` (`inv_1`) and `obs1` (`inv_2`), which carry the edge on `ui_in[5]`, and the early observer (`dffq_1`) they clock |
| `klayout_ua0_stub.png` | as above | the reserved analog pin `ua[0]` at the bottom edge (the lighter part, y = 0 to 1 um) and the Metal4 stub above it, to y = 4 um |
| `klayout_bank.png` | as above | the four rows of the bank, y = 165 to 199.5 um |
| `klayout_n2_jamb_latch.png` | as above | N2, the jamb-latch flip-flop of 32 drawn 3.3 V transistors (`meta_j3a`) |
| `klayout_n1_nand_3v3.png` | as above | N1, the NAND flip-flop of nine 3.3 V library cells (`meta_n3ffb`) |
| `klayout_power_metal3_metal4.png` | as above, Metal3, Via3 and Metal4 only | the three `VDPWR` and three `VGND` stripes on Metal4 (2.00 um wide) and the routing on Metal3 and Metal4 |
| `magic_cells.png`, `magic_n2_jamb_latch.png` | Magic 8.3.703 with the PDK's `gf180mcuD.magicrc`, window on a virtual display (Xvfb), screenshot with ImageMagick `import` | `layout/mag/tt_um_metastability_characterizer.mag` expanded: the cell area, and N2. The layer list on the right covers the right edge of each view |
| `terminal_drc_lvs.png` | xterm on the virtual display | the jj change of the layout, the SHA-1 of the GDS, Magic 8.3.703 DRC of the GDS (`layout/magic_checks.tcl`: 0), and Netgen 1.5.334 LVS of that extraction against `layout/chip_lvs.spice` ("Circuits match uniquely", 200 devices, 203 nets), run on 5 Dec 2026 |

The other checks of this layout, among them Tiny Tapeout's precheck (13 of 13), are in
`verification/early_clock/README.md`. The GDS of the `main` branch can be viewed in 3D with the Tiny Tapeout GDS
viewer (link in `README.md`).

## Graphs

Each graph is drawn by gnuplot 6.0 from ngspice 45 results (`src/graphs/`: `make_series.py` writes the series,
`g1.gp` to `g6.gp` draw them). All results are simulations of the layout extracted by Magic 8.3.703, at the
typical corner (3.3 V, 27 C) unless a graph says otherwise; nothing has been measured.

| File | Script | Source of the numbers | Contents |
| --- | --- | --- | --- |
| `graph_dut2_latch_growth.png` | `g1.gp` | `layout/make_tb_tau.py` on the extraction of the layout of 5 Dec 2026, run on 5 Dec 2026 | the master latch of DUT2 released from balance in two copies, one tipped 100 times harder; they cross 0.75 VDD 0.627 ns apart, so tau = 0.627 ns / ln 100 = 136.2 ps |
| `graph_three_latches_log_scale.png` | `g2.gp` | the same run | the difference between the latch nodes of DUT2, DUT3 and DUT4 on a log scale: straight lines of slope 1/tau (136.2, 113.9, 163.2 ps) |
| `graph_delay_against_t.png` | `g3.gp` | `verification/early_clock/results_postlayout.txt`, whole tile | *d* against *t*, the time of the edge on `ui[5]` after the clock edge that makes the capture edge: *d* = *t* - 1.40 ns on the layout, *t* - 0.92 ns on the schematic |
| `graph_tau_all_flipflops.png` | `g4.gp` | `verification/early_clock/sim/tau_*.json` | tau of DUT2, DUT3, DUT4, N3, N1 and N2 at three corners; DUT1's latch nodes are inside the library cell |
| `graph_count_dut2.png` | `g5.gp` | `verification/early_clock/sim/count_dut2.json` | the predicted count of DUT2 against *d*: the straight part begins at 3.06 ns |
| `graph_n2_count_time_constant.png` | `g6.gp` | `verification/physical/sim/count_n2.json`, `verification/bank_driver/sim/count_n2_divider_edge.json` | N2: the time constant of the predicted count with the capture driver of e449093 (11.7 ps) and of 02c3891 (28.7 ps), against the latch's 29.6 ps. These are the simulations of 26 Nov 2026 (ngspice 42, Magic 8.3.573); the bank is the same in the layout of 5 Dec 2026 and was not simulated again for this graph |

## Schematics

`docs/schematics/` holds the 13 presentation sheets exported by Xschem. Any other sheet of `xschem/` can be
exported the same way (`README_analog.md`, "Using the schematics").
