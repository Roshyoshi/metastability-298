#!/usr/bin/env python3
"""Supply sag of N4 during a long metastable event, on the cut-out (verification/analog_pin/tools/cutout.py).
ua[0] is fed from an ideal source V_UA through the pad path, 500 ohm (the Tiny Tapeout limit), and decoupled on the
tile by an ideal capacitor CDEC (the 30 rows of meta_uadecap: 31 pF, from verification/analog_pin/sim/cdec.txt;
the cut-out does not hold the rows). N4's master latch is held at its balance by a switch across its two nodes for
a dwell time T (the clock held high, so the master is closed), then released with the nodes 10 uV apart.
Reported: V(ua[0]) at the end of the dwell, and tau of the release (growth from 0.632 mV to 20 mV), against the same
with an ideal supply on the tile.
usage: droop.py <cut.spice> <out.json> <corner:vdd:temp:vua:T_ns> ...      env CDEC (F, default 31e-12), RPAD (500)"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import simlib as S
body, out = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
CDEC = float(os.environ.get("CDEC", "31e-12")); RPAD = float(os.environ.get("RPAD", "500"))
work = os.path.join(os.path.dirname(out), "decks_droop"); os.makedirs(work, exist_ok=True)
A_, B_ = 0.632e-3, 20e-3
a, b = "e_meta_n4_0_mq", "e_meta_n4_0_mqb"
res = S.jload(out)
for spec in sys.argv[3:]:
    corner, vdd, temp, vua, T = spec.split(":"); vdd, temp, vua, T = float(vdd), float(temp), float(vua), float(T) * 1e-9
    for mode in ("pad", "ideal"):
        key = f"{spec}|{mode}"
        if key in res:
            continue
        L = S.header(f"droop {key}", body, corner, vdd, temp)
        L += S.pins(vdd, dut=2, data="0", capture="0", extra=[f"VFBC bank_cap 0 {vdd}"])
        if mode == "pad":
            L += [f"VUA uasrc 0 {vua}", f"RPAD uasrc ua[0] {RPAD}", f"CDEC ua[0] 0 {CDEC}"]
        else:
            L += [f"VUA ua[0] 0 {vua}"]
        # switch across the latch: closed (1 mohm) until T, then open
        L += [f"VSW sw 0 PWL(0 1 {T:.6e} 1 {T + 1e-12:.6e} 0)",
              f"SHOLD {a} {b} sw 0 swmod", ".model swmod sw vt=0.5 vh=0.01 ron=1e-3 roff=1e15",
              # 10 uV between the nodes at the release: a small current source while held
              f"IOFF 0 {a} PWL(0 2e-8 {T:.6e} 2e-8 {T + 1e-12:.6e} 0)",
              ".options method=gear reltol=1e-6 abstol=1e-12 vntol=1e-12 chgtol=1e-14 trtol=1 rshunt=1e12",
              f".ic v(ua[0])={vua} v(uasrc)={vua}" if mode == "pad" else ".ic v(ua[0])=" + str(vua),
              ".nodeset " + f"v({a})={vua*0.45:.3f} v({b})={vua*0.45:.3f}"]
        tst = T + (6e-9 if vua > 1.55 else 40e-9)
        L += [".control", "set num_threads=1", f"tran 2p {tst:.6e} uic" if False else f"tran 2p {tst:.6e}",
              f"let dm = abs(v({a}) - v({b}))", "let ta=-1", "let tb=-1",
              f"meas tran vend find v(ua[0]) at={T:.6e}",
              f"meas tran ta when dm={A_} cross=1 from={T + 1e-12:.6e}", f"meas tran tb when dm={B_} cross=1 from={T + 1e-12:.6e}",
              "let tap=ta*1e12", "let tbp=tb*1e12", "echo RESULT vend $&vend", "echo RESULT ta $&tap", "echo RESULT tb $&tbp",
              ".endc", ".end"]
        r, o = S.run(f"{work}/{key.replace('|', '_').replace(':', '_')}.spice", L)
        if r.get("ta") in (None, -1) or r.get("tb") in (None, -1):
            open(f"{work}/{key.replace('|', '_').replace(':', '_')}.log", "w").write(o)
            print("no result", key, r, flush=True); continue
        tau = (r["tb"] - r["ta"]) / math.log(B_ / A_)
        res[key] = {"v_end": r["vend"], "tau_ps": tau}
        S.jsave(out, res)
        print(f"RESULT {key}: V(ua[0]) at release {r['vend']:.4f} V, tau after release {tau:.2f} ps", flush=True)
