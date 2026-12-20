# N4 on the analog pin `ua[0]`: layout of 6 Dec 2026

This folder holds the design, the checks and the simulations of the revision of 6 Dec 2026, whose GDS SHA-1 is
`381b218151951251ee96f7e7462cae2433f3f195` (LEF `6a072d4395f893d2a0c6060fc933e9c5965cc5dc`). It is the layout of 5 Dec 2026 (commit 1953e36: the early edge of every observer from
`ui_in[5]`, `ua[0]` reserved) with a fourth bank flip-flop, N4, supplied from `ua[0]`. Tools: Magic 8.3.703, Netgen
1.5.334, ngspice 42, PDK `gf180mcuD` (open_pdks 1.0.594, e8daeda), KLayout 0.30.14 and tt-support-tools in the
`gds` workflow on GitHub. No chip has been measured.

## 1. The change

The analog pin bought for the project carried nothing after the delay line was removed on 5 Dec. It now sets the
supply of one flip-flop, so that τ of one latch can be measured against its supply voltage V_UA. To first order
τ = C/g_m (the capacitance of a latch node over the transconductance of the gates that drive it); lowering the supply
lowers g_m of the same transistors on the same nodes, so N4 measures τ over a range of g_m of about 40 at nearly
constant C. That is the relation the sizing of DUT2 to DUT4 rests on.

| Block | Circuit | Supply |
| --- | --- | --- |
| N4 `meta_dut_n4` (`layout/blocks/meta_n4.gds`) | the block of N1 (`meta_n3ffb`: nine cells of `gf180mcu_as_sc_mcu7t3v3`, forward and keeper `nand2_4`) unchanged, an `inv_2` that gives `qb`, a tap cell | rail and n-well on `ua[0]` |
| Level shifter `meta_ls` (`tools/ls_gen.py`) | input NMOS 2 x 1.0 um gated by `q` and by `qb`, cross-coupled PMOS 0.3 um, output inverter 1.0 / 1.38 um; L = 0.28 um, 3.3 V transistors | `VDPWR` |
| Decoupling `meta_uadecap` x 30 | 16 `fillcap_16` and 9 tap cells per row | `ua[0]` |

N4 takes the bank's data input (`bank_data`), capture edge (`bank_cap`) and early observer, as N1 does; the level
shifter's output is bank selector input 11, where a tie cell was. The input transistors of the level shifter see only
gate voltages from the `ua[0]` domain, so the block lies in the tile's supply and n-well. With V_UA at 0 V, N4 is
unpowered, both inputs of the level shifter are low, it holds one state and input 11 is a constant, as before.

**Sizing of the level shifter.** An input NMOS driven by V_UA must pull its node below the switching point against a
PMOS whose gate is at 0 V. The cross-coupled PMOS are therefore of minimum width (0.3 um, as in the slave of N2) and the
input NMOS 2 x 1.0 um. Schematic simulation (`sim/ls_corners.txt`, bench `tools/ls_bench.py`): the output follows `q`
at every corner from V_UA = 1.1 V to 3.3 V, with no current from the 3.3 V supply once switched (0.04 to 0.17 nA):

| Corner | V_UA = 1.1 V | 1.2 V | 1.5 V | 3.3 V |
| --- | --- | --- | --- | --- |
| typical, 27 C | 1.03 / 1.16 | 0.72 / 0.90 | 0.39 / 0.62 | 0.17 / 0.41 |
| ss, 125 C | 1.71 / 1.89 | 1.16 / 1.43 | 0.59 / 0.93 | 0.23 / 0.60 |
| ss, -40 C | 3.42 / 3.16 | 1.54 / 1.58 | 0.53 / 0.77 | 0.18 / 0.45 |
| ff, -40 C | 0.57 / 0.69 | 0.43 / 0.56 | 0.25 / 0.42 | 0.12 / 0.30 |
| fs, -40 C | 1.28 / 1.30 | 0.77 / 0.90 | 0.35 / 0.57 | 0.15 / 0.37 |
| sf, -40 C | 1.71 / 1.80 | 0.89 / 1.01 | 0.37 / 0.56 | 0.14 / 0.36 |

Delay from `q` crossing V_UA/2 to the output crossing 1.65 V, rising / falling, ns (N4 and its inverter on V_UA, 20 fF
on the output, the 3.3 V supply at 3.3 V). The output level was checked 40 ns after each of four captures.

## 2. Layout

| Item | Where | Notes |
| --- | --- | --- |
| Row `BN` | y = 160.64 um, under row B0 | level shifter at x = 246.00 um, N4 at x = 260.96 um (right edge 309.12 um, as N1's) |
| Wells | | the n-well of N4 (`ua[0]`) and that of the level shifter (`VDPWR`) are 4.0 um apart |
| N4 supply | VDD rail of the row, extended right to the `ua[0]` column; VSS rail to the right `VGND` stripe | Via stacks Via1 to Via3 |
| Level-shifter supply | both rails extended left to the middle pair of stripes | Via stacks |
| `ua[0]` column | Metal4, x = 325.82 to 328.82 um, from the pin (y = 0) to the rail of row `BN` | replaces the stub of 5 Dec |
| Decoupling rows | 30 rows, x = 155.68 to 309.12 um, y = 40.76 to 158.36 um, mirrored in pairs | each `ua[0]` rail stacked onto the column, each VSS rail onto the `VGND` stripes it crosses |
| Routing | the bank router: every pin of row `BN` escapes upwards; `q`, `qb` to the level shifter in the channel above; its output to the selector in row B3 | |

Nothing above the bank changes. The rows, channels and wiring of the bank above row `BN` are those the router draws
for the extra row; the cells of B0 to B3 are the same.

**Regeneration of commit 1953e36.** With the inputs named in `README_analog.md` ("Regenerating"), the generators of
commit 0427950 reproduce the GDS of 0427950 exactly (KLayout XOR: no difference on any layer), but those of 1953e36
give a GDS that differs from the committed one in 0.26 um shifts of a few Via1 and Metal2 landings in the rows of
DUT2 to DUT4 and N3 (four layers). The cause is outside the repository (the machine on which 1953e36 was generated);
the GDS of this revision is generated here, and every check below was run on it.

## 3. Checks of the layout

| Check | Result | File |
| --- | --- | --- |
| Magic DRC, full style (8.3.703) | 0 errors | `layout/drc_magic.txt` |
| Netgen LVS against `layout/chip_lvs.spice` | Circuits match uniquely | `layout/lvs_report.txt` |
| Blocks alone: Magic DRC of `meta_n4`, `meta_ls`, `meta_uadecap` | 0, 0, 0 | `layout/blocks_drc.txt` |
| The generator's checks (`tools/drc_lite.py`) | no rule violation, short or open; worst antenna ratio 188 of 400 | `layout/drc_lite_report.json` |
| The Tiny Tapeout file checks (`tools/precheck_lite.py`) | all pass, `ua[0]` connected | |
| The Tiny Tapeout precheck (`gds` workflow on GitHub, tt-gds-action `ttgf26c`): KLayout rule deck, antenna deck and the template checks | passed on commit 2c6e65e, this layout with 10 decoupling rows in place of 30 (run 18, 6 Dec 2026); passed again on cd91b39, this layout (run 19), the commit submitted to the shuttle (pull request 115 of TinyTapeout/tinytapeout-gf-26c) | |
| Schematics against the netlist | `tools/sch_check.py` SAME CIRCUIT, 3,066 transistors; `tools/check_focus.py` ALL SAME | |
| Whole tile before and after layout | busy, done, fault right; *d* and controller timing as on 5 Dec; N4 through the controller: 4 of 4 events at 3.3 V, none at 0 V (Section 4) | `layout/tb_chip_pre.log`, `tb_chip_post.log`, `tb_b4_*.log` |

The KLayout decks were not run here: the KLayout of Ubuntu 24.04 (0.28.16) stops in the PDK's deck, and the
conda-forge build of 0.30.14 has no Ruby. They run in the `gds` workflow.

## 4. Simulations

**τ of N4 against V_UA** (`sim/tau_*.json`, `tools/tau.py`: growth of the balanced master latch on the cut-out of the
extracted tile; the two values of each pair agree to 0.1 %). ps:

| V_UA | typical (3.3 V, 27 C) | slow (3.0 V, 125 C) | fast (3.6 V, -40 C) |
| --- | --- | --- | --- |
| equal to the supply | 39.17 | 62.09 | 27.60 |
| 2.5 V | 49.60 | | |
| 2.0 V | 68.85 | 107.28 | 44.17 |
| 1.6 V | 135.1 | | |
| 1.5 V | 193.0 | 308.6 | 97.6 |
| 1.4 V | 325.1 | | |
| 1.3 V | 675.3 | | |
| 1.2 V | 1717.6 | 1805.0 | 738.4 |
| 1.0 V | 16480 | | |

At V_UA = 3.3 V, N4 gives 39.17 ps and N1 39.19 ps in the same netlist; at the slow and fast corners N4 with V_UA equal
to the supply gives 62.1 and 27.6 ps, N1's values of 5 Dec. Schematic (`sim/tau_schematic.txt`): 32.5 ps at 3.3 V,
57.2 ps at 2.0 V, 268 ps at 1.4 V, 1.40 ns at 1.2 V, 13.3 ns at 1.0 V.

**Path of N4 through the level shifter, selector and observer** (`sim/floors/`, `tools/floor_bank.py` with N4 and V_UA):
three trials 10 ns apart, the bank data toggled 2 ns before each capture, the `ui_in[5]` edge bisected to 5 ps until
the early sample of the third trial takes the new value:

| V_UA | Data | Boundary: `ui_in[5]` edge after the start of the capture ramp | *t* = `bank_cap` to `bank_obs_clk` | New value at the bank selector |
| --- | --- | --- | --- | --- |
| 3.3 V | rising | 1.372 to 1.375 ns | 1.344 to 1.347 ns | 1.282 ns |
| 3.3 V | falling | 2.319 to 2.322 ns | 2.291 to 2.294 ns | 1.875 ns |
| 2.0 V | rising | 1.565 to 1.569 ns | 1.540 to 1.543 ns | 1.478 ns |
| 2.0 V | falling | 2.619 to 2.622 ns | 2.593 to 2.596 ns | 2.178 ns |
| 1.5 V | rising | 1.980 to 1.983 ns | 1.956 to 1.959 ns | 1.894 ns |

For N1 on the layout of 5 Dec 2026 the boundary was 1.16 ns (rising data) and 1.72 ns (falling): the level shifter
adds about 0.21 ns and 0.60 ns at V_UA = 3.3 V, its falling output being the slower (Section 1).

**Supply of N4.** The decoupling is 1.04 pF per row (16 `fillcap_16`, simulated at 1 MHz: 1.01 pF at 1.2 V, 1.04 pF
at 3.3 V), 31 pF for the 30 rows (`sim/cdec.txt`). While its latch is held at balance, N4 draws 1.25 mA at 3.3 V,
0.16 mA at 2.0 V, 21 uA at 1.5 V and 1.5 uA at 1.2 V (schematic, `sim/ibal.txt`); otherwise it draws only when its
data changes. The sag through the pad path (`tools/droop.py`, `sim/droop.json`): with
`ua[0]` fed through 500 ohm and decoupled by 31 pF, a latch held at balance for 2 ns at V_UA = 3.3 V takes the
supply of N4 down to 3.225 V, and the latch released then grows with τ = 39.32 ps against 39.15 ps on an ideal
supply (+0.4 %); held 4 ns at V_UA = 2.0 V, the supply falls to 1.982 V and τ is 70.14 ps against 68.83 ps (+1.9 %).
The longer an event, the lower V_UA at its end, so the count of the latest events falls a little more slowly than
the latch's τ predicts; comparing N4 at V_UA = 3.3 V with N1 on the same chip bounds this. From 1.2 to 1.6 V the
same bench (20 Dec 2026, `verification/corners_and_sag/`) gives +0.6 % at 1.2 V to +1.6 % at 1.6 V.

**Whole tile** (`layout/run_layout.sh` and `layout/make_tb_chip.py`: reset, START and four counted trials of the whole
tile, 1.6 us, typical corner; logs in `layout/`):

| Run | Result |
| --- | --- |
| Before layout, `ui_in[7]` low (DUT2), *t* = 6 ns, `ua[0]` = 3.3 V | busy high, done and fault low, no events; *d* = 5.08 ns; every number within 0.02 ps of the record of 5 Dec (`verification/early_clock/layout/tb_chip_pre.log`); supply current 25.0 uA against 24.6 uA |
| After layout, the same | busy high, done and fault low, no events; *d* = 4.60 ns; within 0.06 ps of the record of 5 Dec; controller timing identical to 0.05 ps; supply current 39.3 uA against 38.7 uA |
| Before layout, bank input 11 (N4), `ua[0]` = 3.3 V, *t* = 0.2 ns | 4 events in 4 counted trials (the early sample is taken before N4's new value arrives), busy high, done and fault low |
| Before layout, bank input 11, `ua[0]` = 0 V, *t* = 0.2 ns | no events: N4 unpowered and the level shifter held, the control of input 11; busy high, done and fault low; supply current 28.8 uA |

The 0.4 to 0.6 uA more than on 5 Dec is the clock input of N4 on the bank's capture edge.

## 5. What the change does to `verification/FAILURE_SPACE.md`

| # | Entry | Now |
| --- | --- | --- |
| 2.1 | LVS | Circuits match uniquely (Section 3) |
| 2.2 | Netlist against schematic | SAME CIRCUIT, 3,066 transistors, no diode |
| 5.6 | Latch-up | the n-well of N4 and of the decoupling rows is on `ua[0]`, which must stay between 0 V and `VDPWR`; it is tied by the tap cells of every row (one every 19.04 um in the decoupling rows, the taps of N1's block in N4). The inputs from the 3.3 V domain reach only gates in it |
| 5.7 | ESD on `ua[0]` | open, changed: the pin now reaches the PMOS sources and n-wells of N4 and of the decoupling rows (the gates of the decoupling cells are held through their own transistors, not tied to the pin). The well-to-substrate junction clamps negative excursions; protection otherwise that of Tiny Tapeout's pad and analog switch |
| 5.8 | 3.3 V transistors over-stressed | bounded if V_UA stays at or below `VDPWR` (at most 3.6 V): N4 and the level shifter are 3.3 V transistors; `docs/info.md` states the limit |
| 5.11 (new) | The supply of N4 sags through the pad path while its latch resolves | simulated: τ at most 1.9 % longer from 1.2 to 3.3 V (Section 4, "Supply of N4"; `verification/corners_and_sag/`) |
| 5.12 (new) | `ua[0]` left floating | open: the level shifter's inputs then float and it may draw a static current from `VDPWR`, limited by its 0.3 um PMOS; `docs/info.md` asks for 0 V when N4 is not measured |
| 6.10 (new) | The level shifter adds its own lateness to N4's count | bounded: its delay depends on V_UA (Section 1) but not on how late N4 resolves, so it shifts the floor and not the slope; N4 against N1 at V_UA = 3.3 V checks it |
| 7.1 | τ outside the range the instrument can measure | N4: 27.6 ps (fast corner, V_UA = 3.6 V) to 1.8 ns (slow corner, 1.2 V), Section 4. Below about 1.2 V τ exceeds a few ns and the later samples at 50 and 100 ns stop being certain (V_UA = 1.0 V: 16.5 ns at the typical corner) |

## 6. How to repeat

The layout and its checks: `python3 tools/bank_blocks.py n4 ls uadecap` (needs Magic), then the steps of
`README_analog.md`, "Regenerating", and `layout/run_layout.sh`. The cut-out benches: `tools/cutout.py` (this folder's
copy keeps `ua[0]` as a port) on the extraction of `layout/run_layout.sh`, then `tools/tau.py`, `tools/floor_bank.py`
and `tools/droop.py`; `sim/jobs.txt` lists the commands.
