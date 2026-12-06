#!/usr/bin/env python3
"""Design bench: growth time constant of the N1 master latch (meta_dut_n3ffb, schematic) against its supply.
Method of verification/early_clock/tools/tau.py: clock held high (master closed), latch nodes start at the
balance voltage +/- 10 uV, tau = (t(20 mV) - t(0.632 mV)) / ln(20/0.632). A load of CL on q stands for the wire
and the input that the flip-flop drives.
usage: tau_vdd.py corner temp vdd1 vdd2 ...   (env MODELS = folder of design.spice / sm141064.spice, CL in fF)"""
import sys, os, re, math, subprocess
M = os.environ.get("MODELS", os.path.join(os.environ.get("PDK_ROOT", "/usr/local/share/pdk"), "gf180mcuD", "libs.tech", "ngspice"))
EXT = os.environ.get("EXT", "ngspice")
CL = float(os.environ.get("CL", "10"))
corner, temp = sys.argv[1], sys.argv[2]
A, B = 0.632e-3, 20e-3

def run(lines, name):
    open(name, "w").write("\n".join(lines) + "\n")
    o = subprocess.run(["ngspice", "-b", name], capture_output=True, text=True).stdout
    return {m.group(1): float(m.group(2)) for m in re.finditer(r"^RESULT (\w+) (\S+)", o, re.M)}, o

def head(vdd):
    return [f"* tau of N1 at {vdd} V", f".include {M}/design.{EXT}", f".lib {M}/sm141064.{EXT} {corner}",
            ".param sw_stat_global=0 sw_stat_mismatch=0", f".temp {temp}", ".include n1cells.spice",
            f"VDD vl 0 {vdd}", f"VCK clk 0 {vdd}", "VD d 0 0", "XN d clk q vl 0 meta_dut_n3ffb", f"CQ q 0 {CL}f"]

for v in sys.argv[3:]:
    vdd = float(v)
    r, o = run(head(vdd) + ["VSHORT XN.mq XN.mqb 0", ".options rshunt=1e12", f".nodeset v(XN.mq)={vdd*0.45}",
                            ".control", "op", "let vb=v(XN.mq)", "echo RESULT vb $&vb", ".endc", ".end"], f"bal_{corner}_{v}.sp")
    if "vb" not in r:
        print(vdd, "no balance"); print(o[-2000:]); continue
    vb = r["vb"]; taus = []
    for s in (1, -1):
        L = head(vdd) + [".options method=gear reltol=1e-6 abstol=1e-12 vntol=1e-12 chgtol=1e-14 trtol=1",
                         f".ic v(XN.mq)={vb + s*10e-6:.12f} v(XN.mqb)={vb - s*10e-6:.12f}",
                         ".control", f"tran {1 if vdd>1.5 else 5}p {6 if vdd>1.5 else (40 if vdd>1.15 else 400)}n", "let dm=abs(v(XN.mq)-v(XN.mqb))",
                         f"meas tran ta when dm={A} cross=1", f"meas tran tb when dm={B} cross=1",
                         "let tap=ta*1e12", "let tbp=tb*1e12", "echo RESULT ta $&tap", "echo RESULT tb $&tbp", ".endc", ".end"]
        r2, o2 = run(L, f"gr_{corner}_{v}_{s}.sp")
        if "ta" in r2 and "tb" in r2:
            taus.append((r2["tb"] - r2["ta"]) / math.log(B / A))
    print(f"RESULT {corner} {temp} C  VDD {vdd:.2f} V  balance {vb:.4f} V  tau " + " / ".join(f"{t:.1f}" for t in taus) + " ps", flush=True)
