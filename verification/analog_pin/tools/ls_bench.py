#!/usr/bin/env python3
"""Design bench for the level shifter behind N4.
N4 (meta_dut_n3ffb) and an inverter (as_sc inv_2) run on vl = ua[0]; the level shifter runs on VDPWR = 3.3 V:
  MN1 xa q  0     MN2 xb qb 0         (nfet_03v3, W = WN, two fingers)
  MP1 xa xb VDD   MP2 xb xa VDD       (pfet_03v3, W = WP, L = LP)
  output inverter on xa: out = q (nfet 1.0 / pfet 1.38)
Data toggles each trial; clock 20 MHz-like edges from 3.3 V drivers. Reports the delay clk -> out (rise, fall),
q -> out, and the supply current of VDPWR after settling.
usage: ls_bench.py corner temp vl [vl ...]   env WN WP LP (um)"""
import sys, os, re, subprocess
M = os.path.join(os.environ.get("PDK_ROOT", "/usr/local/share/pdk"), "gf180mcuD", "libs.tech", "ngspice")
WN, WP, LP = (float(os.environ.get(k, d)) for k, d in (("WN", "2.0"), ("WP", "0.3"), ("LP", "0.28")))
corner, temp = sys.argv[1], sys.argv[2]
CELLS = os.environ.get("CELLS", "n1cells.spice")     # the 3.3 V cells and meta_dut_n3ffb from layout/chip_sim.spice

def deck(vl):
    J = lambda w: f"W={w}u L={{L}} ad={w*0.5:.3f}p as={w*0.5:.3f}p pd={2*(w+0.5):.3f}u ps={2*(w+0.5):.3f}u"
    return f"""* level shifter at vl = {vl}
.include {M}/design.ngspice
.lib {M}/sm141064.ngspice {corner}
.param sw_stat_global=0 sw_stat_mismatch=0
.temp {temp}
.include {CELLS}
VDD VDPWR 0 3.3
VL vl 0 {vl}
* 3.3 V drivers of data and clock (as bank_data1 / bank_cap1 would drive)
VCK0 ck0 0 PULSE(0 3.3 20n 0.2n 0.2n 50n 100n)
VD0 d0 0 PULSE(0 3.3 5n 0.2n 0.2n 100n 200n)
XC1 VDPWR VDPWR 0 0 ckb ck0 gf180mcu_as_sc_mcu7t3v3__inv_2
XC2 VDPWR VDPWR 0 0 clk ckb gf180mcu_as_sc_mcu7t3v3__inv_2
XD1 VDPWR VDPWR 0 0 db d0 gf180mcu_as_sc_mcu7t3v3__inv_2
XD2 VDPWR VDPWR 0 0 d db gf180mcu_as_sc_mcu7t3v3__inv_2
XN d clk q vl 0 meta_dut_n3ffb
XI vl vl 0 0 qb q gf180mcu_as_sc_mcu7t3v3__inv_2
.param L=0.28u
XMN1 xa q 0 0 nfet_03v3 {J(WN)}
XMN2 xb qb 0 0 nfet_03v3 {J(WN)}
.param LPP={LP}u
XMP1 xa xb VDPWR VDPWR pfet_03v3 W={WP}u L={{LPP}} ad={WP*0.5:.3f}p as={WP*0.5:.3f}p pd={2*(WP+0.5):.3f}u ps={2*(WP+0.5):.3f}u
XMP2 xb xa VDPWR VDPWR pfet_03v3 W={WP}u L={{LPP}} ad={WP*0.5:.3f}p as={WP*0.5:.3f}p pd={2*(WP+0.5):.3f}u ps={2*(WP+0.5):.3f}u
XMNO out xa 0 0 nfet_03v3 {J(1.0)}
XMPO out xa VDPWR VDPWR pfet_03v3 {J(1.38)}
CW out 0 20f
CWX xa 0 2f
CWY xb 0 2f
.control
tran 10p 400n
meas tran qr TRIG v(q) VAL={vl/2} RISE=1 TD=200n TARG v(out) VAL=1.65 RISE=1 TD=200n
meas tran qf TRIG v(q) VAL={vl/2} FALL=1 TD=300n TARG v(out) VAL=1.65 FALL=1 TD=300n
meas tran o1 FIND v(out) AT=60n
meas tran o2 FIND v(out) AT=160n
meas tran o3 FIND v(out) AT=260n
meas tran o4 FIND v(out) AT=360n
meas tran iq AVG i(VDD) FROM=350n TO=360n
let a=qr*1e9
let b=qf*1e9
let i=-iq*1e9
echo RESULT q_out_rise_ns $&a
echo RESULT q_out_fall_ns $&b
echo RESULT out_60 $&o1
echo RESULT out_160 $&o2
echo RESULT out_260 $&o3
echo RESULT out_360 $&o4
echo RESULT idd_nA $&i
.endc
.end
"""

for v in sys.argv[3:]:
    vl = float(v)
    fn = f"ls_{corner}_{temp}_{v}.sp"
    open(fn, "w").write(deck(vl))
    o = subprocess.run(["ngspice", "-b", fn], capture_output=True, text=True).stdout
    r = dict(re.findall(r"^RESULT (\w+) (\S+)", o, re.M))
    if not r:
        print(o[-1500:])
    print(f"{corner:7s} {temp:>4s} C vl={vl:4.2f}  " + "  ".join(f"{k}={float(x):.3g}" if x not in ('failed',) else f"{k}=FAIL" for k, x in r.items()), flush=True)
