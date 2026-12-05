#!/usr/bin/env python3
"""Floor of the early sample of DUT1 to DUT4 in continuous operation, on the cut-out, for the tile of 5 Dec 2026
whose early observer is clocked from the pin ui_in[5]. The bench of verification/physical/tools/sim/floor.py (three
trials 10 ns apart, the data toggled 2 ns before each capture, the third trial examined, capture as a 50 ps ramp on
`capture`) with the edge of floor_bank.py: ui_in[5] rises (0.1 ns) x after the start of each capture ramp, and x is
bisected until the early sample catches the new value. Reported: d = capture_local -> early_clk (both rising through
VDD/2) of the third trial at the boundary, the floor in the d of the earlier tables; x itself; and the arrival of the
new value at the selector.
usage: floor_obs.py <body> <outdir> <tag> <corner> <vdd> <temp> <dut 1-4> <rise|fall>      (restart-safe)
env: XTOL (default 0.5e-12 s)"""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import simlib as S
body, outdir, tag, corner, vdd, temp, dut, pol = sys.argv[1:9]
vdd = float(vdd); temp = float(temp); h = vdd / 2; dut = int(dut)
XTOL = float(os.environ.get("XTOL", "0.5e-12"))
outdir = os.path.abspath(outdir); os.makedirs(outdir + "/decks", exist_ok=True); os.makedirs(outdir + "/cache", exist_ok=True)
name = f"floor_{tag}_{corner}_{vdd}_{temp}_d{dut}{pol}"; rpath = f"{outdir}/{name}.json"
if os.path.exists(rpath):
    print(f"RESULT {name}: exists, skipped"); sys.exit(0)
cpath = f"{outdir}/cache/{name}.json"; cache = S.jload(cpath)
seq = [1, 0, 1] if pol == "rise" else [0, 1, 0]
lvl = lambda b: vdd if b else 0.0
dpwl = f"PWL(0 {lvl(seq[0])} 9n {lvl(seq[0])} 9.1n {lvl(seq[1])} 19n {lvl(seq[1])} 19.1n {lvl(seq[2])})"
cpwl = "PWL(" + " ".join(f"{a}n {x}" for a, x in [(0, 0), (1, 0), (1.05, vdd), (7, vdd), (7.05, 0), (11, 0), (11.05, vdd),
                                                 (17, vdd), (17.05, 0), (21, 0), (21.05, vdd), (27, vdd), (27.05, 0)]) + ")"
edge = "rise" if seq[2] else "fall"

def run(x):
    key = f"{x:.6e}"
    if key not in cache:
        pts = []
        for t0 in (1e-9, 11e-9, 21e-9):
            pts += [(t0 + x, 0), (t0 + x + 0.1e-9, vdd), (t0 + x + 3.0e-9, vdd), (t0 + x + 3.1e-9, 0)]
        opwl = "PWL(0 0 " + " ".join(f"{t:.7e} {v}" for t, v in pts) + ")"
        L = S.header(f"floor {tag} dut{dut} {pol} {corner} {vdd} {temp} x={x}", body, corner, vdd, temp)
        L += S.pins(vdd, dut=dut, data=dpwl, obs=opwl, capture=cpwl)
        L += [".control", "set filetype=ascii", "set num_threads=1", "tran 2p 34n", "let d3=-1", "let ar=-1",
              f"meas tran d3 trig v(capture_local) val={h} td=20n rise=1 targ v(early_clk) val={h} td=20n rise=1",
              f"meas tran ar trig v(capture_local) val={h} td=20n rise=1 targ v(selected_q) val={h} td=20n {edge}=1",
              "meas tran e3 find v(early_q) at=33.5n", "meas tran s3 find v(selected_q) at=33.5n",
              "let a=d3*1e12", "let c=ar*1e12", "echo RESULT d3 $&a", "echo RESULT e3 $&e3", "echo RESULT s3 $&s3",
              "echo RESULT ar $&c", ".endc", ".end"]
        p = f"{outdir}/decks/{name}_{key}.spice"; r, out = S.run(p, L)
        if r.get("d3") is None or r.get("e3") is None or r["d3"] < -1e11:
            # ngspice stopped ("timestep too small"): repeat once with a maximum step of 5 ps, as floor.py does
            r, out = S.run(p.replace(".spice", "_tmax5p.spice"), [x_.replace("tran 2p 34n", "tran 2p 34n 0 5p") for x_ in L])
        if r.get("d3") is None or r.get("e3") is None:
            open(p.replace(".spice", ".log"), "w").write(out); raise SystemExit(f"no result for {p}")
        cache[key] = [r["d3"], r["e3"], r["s3"], r["ar"]]; S.jsave(cpath, cache); os.remove(p)
    d3, e3, s3, ar = cache[key]
    assert (s3 > h) == bool(seq[2]), f"selected output did not take the new value: {s3}"
    return d3, (e3 > h) != (s3 > h), ar

t0 = time.time(); lo, hi = 0.3e-9, 7.5e-9          # short x: event; long x: none
dlo, evlo, _ = run(lo); dhi, evhi, _ = run(hi)
if not (evlo and not evhi):
    print(f"RESULT {name}: bracket fails (event at x={lo}: {evlo}; at x={hi}: {evhi})"); sys.exit(1)
while hi - lo > XTOL:
    mid = 0.5 * (lo + hi); d3, ev, ar = run(mid)
    if ev: lo, dlo = mid, d3
    else: hi, dhi = mid, d3
_, _, ar_hi = run(hi)
S.jsave(rpath, {"tag": tag, "dut": dut, "pol": pol, "corner": corner, "vdd": vdd, "temp": temp, "body": os.path.abspath(body),
                "x_floor_s": [lo, hi], "d_floor_ps": [dlo, dhi], "arrival_selected_q_ps": ar_hi, "simulations": len(cache),
                "wall_s": round(time.time() - t0, 1)})
print(f"RESULT {name}: floor d = {dlo:.1f} .. {dhi:.1f} ps (x = {lo*1e12:.1f} .. {hi*1e12:.1f} ps after the start of the "
      f"capture ramp); arrival {ar_hi:.1f} ps; {len(cache)} simulations, {time.time()-t0:.0f} s", flush=True)
