# Pictures and graphs of the submitted tile

Every picture here shows the layout of commit 02c3891 (GDS SHA-1 `b4e58624e51f5181f5d6e8b6fd023a27071e351e`), the
revision on the Tiny Tapeout GF 26c shuttle. Each one was made by the tool named below; none was drawn by hand or
by a script of this repository. They were made on 29 Nov 2026. The scripts and commands are in `src/`.

## Layout

| File | Tool | Contents |
| --- | --- | --- |
| `tile_tinytapeout_render.png` | Tiny Tapeout `tt_tool.py --create-png` (tt-support-tools 21568ef, the version the `gds` workflow of 02c3891 used), with `GDS_PATH` set to the submitted GDS | the whole 346.64 x 325.36 um tile, in the colours of the Tiny Tapeout render |
| `tile_tinytapeout_render_cells.png` | the same render, cropped to x = 146 to 340 um, y = 160 to 325 um | the cells. From the top: the pin drivers, nine controller rows, the rows of DUT4, DUT3 and DUT2 (short, on the right), the front-end row with DUT1 and the delay line, and the four rows of the bank. The lowest row, of 3.3 V cells, holds N2 (left) and N1 |
| `klayout_cells.png` | KLayout 0.30.14 (Python module, `LayoutView`), layer properties `gf180mcu.lyp` of the PDK; `src/klayout_views.py` | the same area in KLayout |
| `klayout_three_nand_flipflops.png` | as above | the rows of DUT2 (bottom), DUT3 and DUT4 (top), nine cells each |
| `klayout_delay_line.png` | as above | the current-starved delay cell `meta_dly_cs` in the front-end row |
| `klayout_bank.png` | as above | the four rows of the bank, y = 165 to 199.5 um |
| `klayout_n2_jamb_latch.png` | as above | N2, the jamb-latch flip-flop of 32 drawn 3.3 V transistors (`meta_j3a`) |
| `klayout_n1_nand_3v3.png` | as above | N1, the NAND flip-flop of nine 3.3 V library cells (`meta_n3ffb`) |
| `klayout_power_metal3_metal4.png` | as above, Metal3, Via3 and Metal4 only | the three `VDPWR` and three `VGND` stripes on Metal4 (2.00 um wide) and the routing on Metal3 and Metal4 |
| `magic_cells.png`, `magic_n2_jamb_latch.png` | Magic 8.3.573 with the PDK's `gf180mcuD.magicrc`, window on a virtual display (Xvfb), screenshot with ImageMagick `import` | `layout/mag/tt_um_metastability_characterizer.mag` expanded: the cell area, and N2 |
| `terminal_drc_lvs.png` | xterm on the virtual display | the commit, the SHA-1 of the GDS, Magic 8.3.573 DRC of the GDS (`layout/magic_checks.tcl`: 0), and Netgen 1.5.133 LVS of that extraction against `layout/chip_lvs.spice` ("Circuits match uniquely", 208 devices, 209 nets), run on 29 Nov 2026 |

Tiny Tapeout's precheck of 02c3891 on GitHub (run 45834998571) reports 0 violations in the KLayout rule deck and 0 in
the antenna deck. The GDS of the `main` branch can be viewed in 3D with the Tiny Tapeout GDS viewer (link in
`README.md`).

## Graphs

Each graph is drawn by gnuplot 6.0 from ngspice 42 results (`src/graphs/`: `make_series.py` writes the series,
`g1.gp` to `g6.gp` draw them). All results are simulations of the layout extracted by Magic 8.3.573, at the
typical corner (3.3 V, 27 C) unless a graph says otherwise; nothing has been measured.

| File | Source of the numbers | Contents |
| --- | --- | --- |
| `graph_dut2_latch_growth.png` | `layout/make_tb_tau.py` on the extraction of 02c3891, run on 29 Nov 2026 | the master latch of DUT2 released from balance in two copies, one tipped 100 times harder; they cross 0.75 VDD 0.657 ns apart, so tau = 0.657 ns / ln 100 = 142.6 ps |
| `graph_three_latches_log_scale.png` | the same run | the difference between the latch nodes of DUT2, DUT3 and DUT4 on a log scale: straight lines of slope 1/tau (142.6, 119.2, 169.2 ps) |
| `graph_delay_against_ua0.png` | `verification/physical/sim/dly_post573_*.json` | *d* against the voltage on `ua[0]` at the slow, typical and fast corners |
| `graph_tau_all_flipflops.png` | `verification/bank_driver/sim/tau_magic8.3.573.json` | tau of DUT2, DUT3, DUT4, N3, N1 and N2 at three corners; DUT1's latch nodes are inside the library cell |
| `graph_count_dut2.png` | `verification/physical/sim/count_dut2.json` | the predicted count of DUT2 against *d*: the straight part begins at 3.21 ns |
| `graph_n2_count_time_constant.png` | `verification/physical/sim/count_n2.json`, `verification/bank_driver/sim/count_n2_divider_edge.json` | N2: the time constant of the predicted count with the capture driver of e449093 (11.7 ps) and of 02c3891 (28.7 ps), against the latch's 29.6 ps |

## Schematics

`docs/schematics/` holds the 15 presentation sheets exported by Xschem. Any other sheet of `xschem/` can be
exported the same way (`README_analog.md`, "Using the schematics").
