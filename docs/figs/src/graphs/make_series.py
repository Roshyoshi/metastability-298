#!/usr/bin/env python3
"""Writes the .dat files that the gnuplot scripts g1.gp to g6.gp plot, from the result files of the repository and
from the waveforms of the tau bench. Run in this folder:
  python3 ../../../../layout/make_tb_tau.py <extracted netlist> tb_tau.spice <PDK_ROOT>/gf180mcuD post
  ngspice -b tb_tau.spice        # writes tb_tau_post.dat (the latch waveforms of DUT2, DUT3, DUT4)
  python3 make_series.py ../../../.. tb_tau_post.dat
  for g in g1 g2 g3 g4 g5 g6; do (echo 'set terminal pngcairo size 1800,1050 enhanced font "DejaVu Sans,20"'; echo "set output '$g.png'"; cat $g.gp) | gnuplot; done
The extracted netlist is the one layout/magic_checks.tcl writes (Magic 8.3.573, parasitic extraction)."""
import json, sys, re
R = sys.argv[1].rstrip("/") + "/"; wave = sys.argv[2]
for c, f in [("typ", "typical_3.3_27.0"), ("ss", "ss_3.0_125.0"), ("ff", "ff_3.6_-40.0")]:
    d = json.load(open(R + f"verification/physical/sim/dly_post573_{f}.json"))
    pts = sorted((float(k), v["d_ps"] / 1000) for k, v in d["points"].items())
    open(f"d_{c}.dat", "w").write("".join(f"{v} {x}\n" for v, x in pts))
t = json.load(open(R + "verification/bank_driver/sim/tau_magic8.3.573.json"))
with open("tau.dat", "w") as f:
    for ff, lab in [("dut2", "DUT2"), ("dut3", "DUT3"), ("dut4", "DUT4"), ("n3", "N3"), ("n1", "N1"), ("n2", "N2")]:
        v = [t[f"{c}|{ff}|p"]["tau_ps"] for c in ("ss_3.0_125.0", "typical_3.3_27.0", "ff_3.6_-40.0")]
        f.write(f'"{lab}" {v[0]:.2f} {v[1]:.2f} {v[2]:.2f}\n')
for path, name in [("verification/physical/sim/count_dut2.json", "count_dut2.dat"),
                   ("verification/physical/sim/count_n2.json", "count_n2_old.dat"),
                   ("verification/bank_driver/sim/count_n2_divider_edge.json", "count_n2_new.dat")]:
    d = json.load(open(R + path))
    open(name, "w").write("".join(f'{r["d_ns"]:.3f} {r["events_per_block_per_MHz"]:.6g} {r["local_tau_ps"]:.4g}\n'
                                  for r in d["table"] if r["events_per_block_per_MHz"] > 0))
# latch waveforms: wrdata writes (time, value) pairs in the order of the bench's wrdata line
bench = open("tb_tau.spice").read()
names = re.search(r"^wrdata \S+ (.*)$", bench, re.M).group(1).split()
rows = [list(map(float, l.split())) for l in open(wave) if l.strip()]
col = {n: [r[2 * i + 1] for r in rows] for i, n in enumerate(names)}
tt = [r[0] * 1e9 for r in rows]
order = ["keeper0", "keeper1", "base0", "base1", "forward0", "forward1"]
with open("growth.dat", "w") as f:          # t, then mq and mqb of each copy in the order above
    for j in range(len(tt)):
        vals = [col[f"v({m}_{k})"][j] for k in order for m in ("mq", "mqb")]
        f.write(" ".join([f"{tt[j]:.6g}"] + [f"{v:.6g}" for v in vals]) + "\n")
with open("sep.dat", "w") as f:             # t, |mq - mqb| of the copy with the small tip: base, keeper, forward
    for j in range(len(tt)):
        f.write(f"{tt[j]:.6g} " + " ".join(f"{abs(col[f'v(mq_{k}1)'][j] - col[f'v(mqb_{k}1)'][j]):.6g}"
                                          for k in ("base", "keeper", "forward")) + "\n")
print("series written")
