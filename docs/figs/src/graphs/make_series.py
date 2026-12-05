#!/usr/bin/env python3
"""Writes the .dat files that the gnuplot scripts g1.gp to g6.gp plot, from the result files of the repository and
from the waveforms of the tau bench. Run in this folder:
  python3 ../../../../layout/make_tb_tau.py <extracted netlist> tb_tau.spice <PDK_ROOT>/gf180mcuD post
  ngspice -b tb_tau.spice        # writes tb_tau_post.dat (the latch waveforms of DUT2, DUT3, DUT4)
  python3 make_series.py ../../../.. tb_tau_post.dat
  for g in g1 g2 g3 g4 g5 g6; do (echo 'set terminal pngcairo size 1800,1050 enhanced font "DejaVu Sans,20"'; echo "set output '$g.png'"; cat $g.gp) | gnuplot; done
The extracted netlist is the one layout/magic_checks.tcl writes (Magic 8.3.703, parasitic extraction of the layout
of 5 Dec 2026)."""
import json, sys, re
from collections import defaultdict
R = sys.argv[1].rstrip("/") + "/"; wave = sys.argv[2]
E = R + "verification/early_clock/"
# d against t, the time of the ui_in[5] edge: mean of captures 2 and 3 of each whole-tile run, schematic and layout
res = defaultdict(dict)
for line in open(E + "results_postlayout.txt"):
    f = line.split()
    if len(f) >= 4 and f[0] == "RESULT":
        res[f[1]][f[2]] = f[3]
def d_ns(tag):
    try:
        return sum(float(res[tag][f"d_trial{k}_ps"]) for k in (2, 3)) / 2e3
    except (KeyError, ValueError):
        return None
ts = sorted({float(t.split("_obs_")[1].replace("p", ".")) for t in res if "_obs_" in t})
with open("d_t.dat", "w") as f:
    for t in ts:
        tag = f"{t:.1f}".replace(".", "p")
        a, b = d_ns(f"pre_obs_{tag}"), d_ns(f"post_obs_{tag}")
        f.write(f"{t} {'NaN' if a is None else f'{a:.4f}'} {'NaN' if b is None else f'{b:.4f}'}\n")
t = {}
for c in ("ss", "typical", "ff"):
    t.update(json.load(open(E + f"sim/tau_{c}.json")))
with open("tau.dat", "w") as f:
    for ff, lab in [("dut2", "DUT2"), ("dut3", "DUT3"), ("dut4", "DUT4"), ("n3", "N3"), ("n1", "N1"), ("n2", "N2")]:
        v = [t[f"{c}|{ff}|p"]["tau_ps"] for c in ("ss_3.0_125.0", "typical_3.3_27.0", "ff_3.6_-40.0")]
        f.write(f'"{lab}" {v[0]:.2f} {v[1]:.2f} {v[2]:.2f}\n')
# the bank is unchanged since 26 Nov 2026: the N2 series stay those of its records
for path, name in [("verification/early_clock/sim/count_dut2.json", "count_dut2.dat"),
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
