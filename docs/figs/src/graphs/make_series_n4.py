#!/usr/bin/env python3
"""Writes tau_n4.dat for g7.gp: tau of N4's master latch against the voltage on ua[0], from the growth runs of
verification/analog_pin/tools/tau.py on the Magic 8.3.703 extraction of the layout of 6 Dec 2026
(verification/analog_pin/sim/tau_typical.json, tau_corners.json). Mean of the two starting signs.
  python3 make_series_n4.py; (echo 'set terminal pngcairo size 1800,1050 enhanced font "DejaVu Sans,20"';
  echo "set output 'g7.png'"; cat g7.gp) | gnuplot"""
import json, os, re
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "verification", "analog_pin", "sim")
res = {}
for f in ("tau_typical.json", "tau_corners.json"):
    res.update(json.load(open(os.path.join(S, f))))
pts = {}
for k, v in res.items():
    m = re.match(r"(\w+)_([\d.]+)_([-\d.]+)_ua([\d.]+)\|n4\|([pm])$", k)
    if m and isinstance(v, dict):
        pts.setdefault((m.group(1), float(m.group(4))), []).append(v["tau_ps"])
for corner in ("typical", "ss", "ff"):
    with open(f"tau_n4_{corner}.dat", "w") as fh:
        for (c, ua), t in sorted(pts.items(), key=lambda kv: kv[0][1]):
            if c == corner:
                fh.write(f"{ua:.2f} {sum(t) / len(t):.2f}\n")
print({c: sum(1 for k in pts if k[0] == c) for c in ("typical", "ss", "ff")})
