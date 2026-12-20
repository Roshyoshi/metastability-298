## Constraints for tt_harness_top on a Digilent Arty A7 (XC7A35T or XC7A100T).
## SPONGE: the board is an assumption. Check the on-board pins against
##         Digilent's master XDC for your board revision.

## On-board
set_property -dict {PACKAGE_PIN E3  IOSTANDARD LVCMOS33} [get_ports clk100]
create_clock -period 10.000 -name clk100 [get_ports clk100]

set_property -dict {PACKAGE_PIN D9  IOSTANDARD LVCMOS33} [get_ports btn_sweep]
set_property -dict {PACKAGE_PIN A8  IOSTANDARD LVCMOS33} [get_ports {sw_dut[0]}]
set_property -dict {PACKAGE_PIN C11 IOSTANDARD LVCMOS33} [get_ports {sw_dut[1]}]
set_property -dict {PACKAGE_PIN C10 IOSTANDARD LVCMOS33} [get_ports sw_bank]
set_property -dict {PACKAGE_PIN H5  IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN J5  IOSTANDARD LVCMOS33} [get_ports {led[1]}]
set_property -dict {PACKAGE_PIN T9  IOSTANDARD LVCMOS33} [get_ports {led[2]}]
set_property -dict {PACKAGE_PIN T10 IOSTANDARD LVCMOS33} [get_ports {led[3]}]
set_property -dict {PACKAGE_PIN D10 IOSTANDARD LVCMOS33} [get_ports uart_tx]

## To the Tiny Tapeout demo board.
## SPONGE: no PACKAGE_PIN yet. Pick PMOD pins to match the cable; until then
##         bitgen stops on the unplaced ports, which is intended. Put tt_clk
##         and tt_early on the same PMOD with equal-length wires.
## SPONGE: the demo board's RP2040 normally drives clk and rst_n. Confirm how
##         to hand both to an external source before wiring them.
set_property IOSTANDARD LVCMOS33 [get_ports {tt_*}]
set_property -dict {SLEW FAST DRIVE 12} [get_ports {tt_clk tt_early}]

## Timing
## The two MMCM outputs are one related clock family; clk100 is asynchronous
## to them. Every crossing goes through a two-flop synchronizer.
set_clock_groups -asynchronous \
    -group [get_clocks clk100] \
    -group [get_clocks -of_objects [get_pins {mmcm/CLKOUT0 mmcm/CLKOUT1}]]

## The chip's pins are asynchronous to the FPGA except tt_clk and tt_early,
## whose skew is fixed by construction and calibrated on the chip as d0.
set_false_path -to   [get_ports {tt_rst_n tt_byte_sel tt_start tt_dut_sel[*]}]
set_false_path -to   [get_ports {tt_bank_sel[*] tt_bank_en}]
set_false_path -from [get_ports {tt_k_byte[*] tt_done tt_fault}]
set_false_path -from [get_ports tt_cap_mon]
set_false_path -from [get_ports {btn_sweep sw_dut[*] sw_bank}]

## slot_probe samples the early clock (early_int, clk20s domain) as data, only while the phase is still.
set_false_path -to [get_cells probe/early_s0_reg]
set_false_path -to   [get_ports {uart_tx led[*]}]
