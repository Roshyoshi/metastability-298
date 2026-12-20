# Metastability characterizer — Tiny Tapeout GF 26c, analog 1x2 tile

Measures flip-flop metastability resolution on GF180 silicon across four flip-flop designs, and a bank with two faster designs, a second copy of one of the four, and N4, a copy of one of the faster designs supplied from the analog pin `ua[0]` so that its time constant can be measured against its supply voltage. Pinout and usage: [docs/info.md](docs/info.md). Schematics, layout and checks: [README_analog.md](README_analog.md).

Project documentation, in the folder `documentation/`: [the documentation](documentation/metastability_characterizer_documentation_2026-12-20.pdf) (683 pages, edition of 20 Dec 2026; its chapter "The chip as submitted", after the Project Overview, describes the chip on the shuttle, and the chapters written for the layout of 26 Nov 2026 carry notes where the submitted chip differs) and [the oral-exam slides](documentation/oral_exam_slides_2026-12-09.pptx).

On the shuttle: commit cd91b39 (layout of 6 Dec 2026, GDS SHA-1 `381b218151951251ee96f7e7462cae2433f3f195`), submitted as pull request 115 of TinyTapeout/tinytapeout-gf-26c and named in the shuttle's record of the project since 6 Dec 2026: the early edge of every observer from `ui[5]` (the analog delay line removed on 5 Dec 2026) and N4 on `ua[0]`. 3D view of the layout of the `main` branch: [Tiny Tapeout GDS viewer](https://gds-viewer.tinytapeout.com/?pdk=gf180mcuD&model=https%3A%2F%2Froshyoshi.github.io%2Fmetastability-298%2F%2Ftinytapeout.oas).

![The tile of 5 Dec 2026 as Tiny Tapeout renders it, cropped to the cells](docs/figs/tile_tinytapeout_render_cells.png)

| Folder | Contents |
|---|---|
| `gds/`, `lef/`, `src/project.v` | Tile layout, abstract, and black-box Verilog submitted to Tiny Tapeout |
| `xschem/` | Schematic hierarchy: `chip.sch` → `blocks/` → `cells_tx/` (each standard cell at transistor level); `focus/` presentation sheets; `flat/` blocks opened to transistors; `benches/` simulation benches |
| `docs/schematics/` | SVG exports of the presentation sheets |
| `layout/` | LVS reference and simulation netlists, and the scripts that run DRC, LVS, extraction and the simulations (`run_layout.sh`, `run_postlayout.sh`) |
| `tools/`, `netlist/`, `README_analog.md` | TT verification: the Python generators for the netlist, schematics and layout, and how the layout was checked |
| `verification/` | Sign-off logs (Nov 17 2026): KLayout DRC and antenna clean, Magic DRC clean, Netgen LVS match, pre/post-layout tile simulation, block simulations. `verification/independent/`: a second check of that layout (Nov 22 and 23 2026) with two versions of Magic. `verification/bank/`: the checks and simulations of the revised layout with the bank (Nov 25 2026). `verification/physical/`: the physical-design audit and the simulations of Nov 26 2026. `verification/bank_driver/`: the change of the bank's capture driver and the checks of the submitted layout (Nov 26 2026). `verification/early_clock/`: the tile without the analog delay line, its early observer clocked from `ui[5]` (Dec 5 2026). `verification/analog_pin/`: N4 on the analog pin `ua[0]`, its level shifter and decoupling (Dec 6 2026). `verification/corners_and_sag/`: the floors of every flip-flop at the slow and fast corners and the supply of N4 from 1.2 to 1.6 V, on the submitted layout (Dec 20 2026). `verification/FAILURE_SPACE.md`: the ways the tile could fail and the check that covers each |
| `docs/figs/` | Pictures of the layout (KLayout pictures of 6 Dec 2026; Tiny Tapeout render and Magic of 5 Dec 2026) and graphs of the main simulation results; `docs/figs/README.md` says how each was made |
| `host/` | Measurement programs for the demo board, the reader of the FPGA harness's log and the fit of tau, tested against models (not yet run on hardware). The FPGA harness itself, 14.88 ps steps, is on branch `design/fpga-harness-15ps`, folder `fpga/` |

Schematics on ecetesla0: `cd xschem && bash setup.sh` once, then `bash view.sh F04` to open a sheet.
