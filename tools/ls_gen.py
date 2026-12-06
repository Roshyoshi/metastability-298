#!/usr/bin/env python3
"""Level shifter meta_ls behind the bank flip-flop N4 (revision of 6 Dec 2026; run by tools/bank_blocks.py).

N4 runs on the voltage of the analog pin ua[0] (about 1.2 to 3.3 V); its output q and the complement qb from the
inverter of its row swing between 0 and ua[0]. This block brings q back to the 3.3 V supply of the tile:

    MN1  xa  q   VSS   nfet_03v3   NF fingers of 1.0 um        MP1  xa  xb  VDD  pfet_03v3  0.3 um
    MN2  xb  qb  VSS   nfet_03v3   NF fingers of 1.0 um        MP2  xb  xa  VDD  pfet_03v3  0.3 um
    MNO  out xa  VSS   nfet_03v3   1.0 um                      MPO  out xa  VDD  pfet_03v3  1.38 um      L = 0.28 um

The input transistors see only gate voltages from the ua[0] domain, so the block lies entirely in the 3.3 V supply
and its n-well is that of the tile. The cross-coupled PMOS are minimum width so that an input NMOS driven by about
1.2 V can pull its node down against them; q high pulls xa low, which turns MP2 on, xb rises, MP1 turns off; out = q.

Drawn in the style of tools/j3a_gen.py (one row of 3.92 um with the rails, wells and implant hints of
gf180mcu_as_sc_mcu7t3v3, the dimensions of its contact columns, gates, pads and 0.3 um fingers, a tap cell at each
end). Floor plan, left to right:
    A  NMOS island of MN1 and MN2 (no PMOS above):  vss q xa q vss qb xb qb vss  (NF = 2)
    B  PMOS island of MP1 and MP2 (no NMOS below):  xa xb vdd xa xb   (gate pads beyond the end columns)
    C  output inverter MNO / MPO
Every net reaches a Metal3 strap over the row through Via1, a Metal2 stub and Via2 (option m3 of j3a_gen.py).
Ports on Metal3: q, qb (inputs), out. The generator checks the spacing of its own Metal1, Metal2, Metal3, poly,
Via1 and Via2 shapes of different nets and stops on a conflict.

usage: ls_gen.py <out.tcl> <name> [--nf 2|4]
Writes <out.tcl> and <name>_info.json."""
import sys, json, os

args = [a for a in sys.argv[1:] if not a.startswith("--")]
out, name = args[0], args[1]
NF = 2
if "--nf" in sys.argv:
    NF = int(sys.argv[sys.argv.index("--nf") + 1])
assert NF in (2, 4)
G = 0.005


def r(v):
    return round(round(v / G) * G, 3)


T = [f"addpath {os.environ.get('GF180_AS_CELLS', '../cells')}", "snap internal", "drc off", f"load {name} -force"]
RECTS = {}


def box(x1, y1, x2, y2):
    return f"box values {r(x1):.3f}um {r(y1):.3f}um {r(x2):.3f}um {r(y2):.3f}um"


def paint(layer, x1, y1, x2, y2, net=None):
    assert x2 - x1 > 1e-6 and y2 - y1 > 1e-6, (layer, x1, y1, x2, y2, net)
    T.append(box(x1, y1, x2, y2))
    T.append(f"paint {layer}")
    RECTS.setdefault(layer, []).append((r(x1), r(y1), r(x2), r(y2), net))


# ---------------------------------------------------------------- vertical plan (as tools/j3a_gen.py)
NB, NT = 0.34, 1.34
PB = 2.20
F = (NB, NT)
P138 = (PB, PB + 1.38)
P3 = (PB, PB + 0.30)
P3C = (PB, PB + 0.36)
MID = (1.585, 1.955, 1.77)
HI = (1.915, 2.285, 2.10)
YN = 0.84                                   # Via1 level on NMOS columns
YP3 = 2.38                                  # Via1 level on the contact of a 0.3 um PMOS column

# ---------------------------------------------------------------- horizontal plan
X0 = 1.44
P4, PJ, GAP = 0.40, 0.42, 0.64
A = [("a_v0", "c", "vss")]
for k in range(NF // 2):
    A += [(f"gq{2*k}", "g", "q"), (f"a_xa{k}", "c", "xa"), (f"gq{2*k+1}", "g", "q"), (f"a_v{k+1}", "c", "vss")]
for k in range(NF // 2):
    j = NF // 2 + 1 + k
    A += [(f"gqb{2*k}", "g", "qb"), (f"a_xb{k}", "c", "xb"), (f"gqb{2*k+1}", "g", "qb"), (f"a_v{j}", "c", "vss")]
B = [("b_xa", "c", "xa"), ("g_p1", "g", "xb"), ("b_vd", "c", "vdd"), ("g_p2", "g", "xa"), ("b_xb", "c", "xb")]
C = [("c_v", "c", "sup"), ("g_o", "g", "xa"), ("c_out", "c", "out")]
X = {}
cur = X0
for k, (nm, kind, net) in enumerate(A):
    if k:
        cur = r(cur + P4)
    X[nm] = cur
cur = r(cur + GAP + 0.36)                   # section B: wider break (its pads hang into the middle channel)
for k, (nm, kind, net) in enumerate(B):
    if k:
        cur = r(cur + PJ)
    X[nm] = cur
cur = r(cur + 1.40)                         # section C: room for the pad of g_p2 beyond the island
for k, (nm, kind, net) in enumerate(C):
    if k:
        cur = r(cur + P4)
    X[nm] = cur
XL, XR = 1.12, r(cur + 0.18 + 0.14)
W = r(XR + 1.12)

# ---------------------------------------------------------------- diffusion islands
# (name, kind, net, (yb, yt))
NISL = [[(nm, k, n, F) for nm, k, n in A],
        [("c_v", "c", "vss", F), ("g_o", "g", "xa", F), ("c_out", "c", "out", F)]]
PISL = [[("b_xa", "c", "xa", P3C), ("g_p1", "g", "xb", P3), ("b_vd", "c", "vdd", P138), ("g_p2", "g", "xa", P3),
         ("b_xb", "c", "xb", P3C)],
        [("c_v", "c", "vdd", P138), ("g_o", "g", "xa", P138), ("c_out", "c", "out", P138)]]
gate, ncol, pcol = {}, {}, {}
for isl, typ in [(i, "n") for i in NISL] + [(i, "p") for i in PISL]:
    layer = "ndiff" if typ == "n" else "pdiff"
    for k, (nm, kind, net, (yb, yt)) in enumerate(isl):
        x = X[nm]
        if kind == "c":
            paint(layer, x - 0.18, yb, x + 0.18, yt)
            (ncol if typ == "n" else pcol)[nm] = (net, (yb, yt))
            continue
        gi = gate.setdefault(nm, {"net": net})
        assert gi["net"] == net
        gi[typ] = (yb, yt)
        bounds = []
        for nb in (isl[k - 1], isl[k + 1]):
            nn, nk, _, (cb, ct) = nb
            assert nk == "c"
            bounds.append(X[nn] + (0.18 if X[nn] < x else -0.18))
            assert cb <= yb + 1e-9 and ct >= yt - 1e-9, f"column {nn} is shorter than gate {nm}"
            if cb < yb - 1e-9 or ct > yt + 1e-9:
                assert abs(X[nn] - x) >= 0.42 - 1e-9, f"jog too near gate {nm} at column {nn}"
        paint(layer, min(bounds), yb, max(bounds), yt)

# ---------------------------------------------------------------- gates, bars, pads
# bars: (net, channel, gates, pad x)
qg = [nm for nm, k, n in A if n == "q" and k == "g"]
qbg = [nm for nm, k, n in A if n == "qb" and k == "g"]
xa_mid = [nm for nm, k, n in A if n == "xa"][len([nm for nm, k, n in A if n == "xa"]) // 2]
xb_mid = [nm for nm, k, n in A if n == "xb"][len([nm for nm, k, n in A if n == "xb"]) // 2]
BARS = [("q", HI, qg, X[xa_mid]), ("qb", HI, qbg, X[xb_mid]),
        # the pads of the two PMOS gates lie outside the island, 0.60 um beyond its end columns, so that their Metal2
        # stubs keep the spacing to those of the end columns
        ("xb", MID, ["g_p1"], r(X["b_xa"] - 0.60)), ("xa", MID, ["g_p2"], r(X["b_xb"] + 0.60)),
        ("xa", MID, ["g_o"], X["c_v"])]
bar_of = {}
for net, ch, gl, xp in BARS:
    for g in gl:
        bar_of[g] = ch
for nm, gi in gate.items():
    ys = [v for k, v in gi.items() if k in "np"]
    lo = min(v[0] for v in ys) - 0.22
    hi = max(v[1] for v in ys) + 0.22
    ch = bar_of[nm]
    lo, hi = min(lo, ch[0]), max(hi, ch[1])
    paint("polysilicon", X[nm] - 0.14, lo, X[nm] + 0.14, hi, gi["net"])
pads = {}
for net, (y1, y2, yc), gl, xp in BARS:
    xs = [X[g] for g in gl]
    paint("polysilicon", min(min(xs) - 0.14, xp - 0.18), y1, max(max(xs) + 0.14, xp + 0.18), y2, net)
    paint("polycontact", xp - 0.115, yc - 0.115, xp + 0.115, yc + 0.115, net)
    paint("metal1", xp - 0.175, yc - 0.21, xp + 0.175, yc + 0.21, net)
    pads.setdefault(net, []).append((xp, yc))
for nm, gi in gate.items():
    if "n" in gi:
        paint("nmos", X[nm] - 0.14, gi["n"][0], X[nm] + 0.14, gi["n"][1])
    if "p" in gi:
        paint("pmos", X[nm] - 0.14, gi["p"][0], X[nm] + 0.14, gi["p"][1])

# ---------------------------------------------------------------- contacts and their Metal1
m1col = {}
for nm, (net, (yb, yt)) in ncol.items():
    x = X[nm]
    sup = net == "vss"
    cb, ct = (0.45 if sup else 0.59), yt - 0.11
    paint("ndiffc", x - 0.115, cb, x + 0.115, ct, net)
    y1 = -0.30 if sup else max(0.53, cb - 0.06)
    m1col[nm] = [y1, ct + 0.06]
for nm, (net, (yb, yt)) in pcol.items():
    x = X[nm]
    sup = net == "vdd"
    if yt - yb < 0.45:
        cb, ct = yb + 0.065, yb + 0.065 + 0.23
    else:
        cb, ct = yb + 0.11, yt - 0.11 if sup else min(yt - 0.11, 3.33)
    paint("pdiffc", x - 0.115, cb, x + 0.115, ct, net)
    y1 = cb - 0.06
    y2 = 4.22 if sup else min(ct + 0.06, 3.385)
    if nm in m1col and ncol[nm][0] == net:
        m1col[nm][1] = y2
    elif yt - yb < 0.45 and not sup:
        # the column of a 0.3 um finger is short: drawn 0.30 x 0.50 um around its Via1 (Metal1 area 0.15 um2, M1.3)
        paint("metal1", x - 0.15, YP3 - 0.25, x + 0.15, YP3 + 0.25, net)
    else:
        paint("metal1", x - 0.115, y1, x + 0.115, y2, "VDD" if sup else net)
for nm, v in m1col.items():
    net = ncol[nm][0]
    paint("metal1", X[nm] - 0.115, v[0], X[nm] + 0.115, v[1], "VSS" if net == "vss" else net)

# ---------------------------------------------------------------- rails, wells, taps
paint("metal1", XL, -0.30, XR, 0.30, "VSS")
paint("metal1", XL, 3.62, XR, 4.22, "VDD")
paint("nwell", XL - 0.43, 1.77, XR + 0.43, 4.35)
paint("pwell", XL - 0.43, -0.43, XR + 0.43, 1.77)
P3L = "gf180mcu_as_sc_mcu7t3v3__"
T += [box(0, 0, 0, 0), f"getcell {P3L}tap_2 child 0 0"]
T += [box(XR, 0, XR, 0), f"getcell {P3L}tap_2 child 0 0"]

# ---------------------------------------------------------------- routing: Metal3 straps (option m3)
info = {"width": W, "nf": NF, "nets": {}}


def via1(px, py, net):
    paint("metal1", px - 0.13, py - 0.19, px + 0.13, py + 0.19, net)
    paint("via1", px - 0.13, py - 0.13, px + 0.13, py + 0.13, net)


def stack(px, py, yt, net):
    via1(px, py, net)
    lo, hi = min(py, yt) - 0.27, max(py, yt) + 0.27
    paint("metal2", px - 0.14, lo, px + 0.14, hi, net)
    paint("via2", px - 0.14, yt - 0.14, px + 0.14, yt + 0.14, net)


TRACK = {"xa": 0.0, "xb": 0.56, "out": 1.12, "qb": 2.80, "q": 3.36}
PORTS = ["q", "qb", "out"]
CVIA = {"xa": [(k, YN) for k in ncol if ncol[k][0] == "xa"] + [("b_xa", YP3)],
        "xb": [(k, YN) for k in ncol if ncol[k][0] == "xb"] + [("b_xb", YP3)],
        "out": [("c_out", 2.80)]}
lab = []
for net, yt in TRACK.items():
    pts = [(X[k], y) for k, y in CVIA.get(net, [])] + pads.get(net, [])
    for px, py in pts:
        stack(px, py, yt, net)
    xs_ = [p[0] for p in pts]
    x1, x2 = min(xs_) - 0.33, max(xs_) + 0.33
    if net in PORTS:
        x1 -= 0.4
    paint("metal3", x1, yt - 0.14, x2, yt + 0.14, net)
    info["nets"][net] = dict(track=yt, x1=r(x1), x2=r(x2), pins={f"{px:.3f},{py:.3f}": (px, py) for px, py in pts})
    lab.append((net, x2 - 0.25, yt))


# ---------------------------------------------------------------- the generator's own checks
def dist(a, b):
    dx = max(a[0] - b[2], b[0] - a[2], 0.0)
    dy = max(a[1] - b[3], b[1] - a[3], 0.0)
    return (dx * dx + dy * dy) ** 0.5


bad = []
for layer, sp in (("metal1", 0.23), ("metal2", 0.28), ("metal3", 0.28), ("polysilicon", 0.24), ("via1", 0.26), ("via2", 0.26)):
    L = RECTS.get(layer, [])
    for i, a in enumerate(L):
        for b in L[i + 1:]:
            if a[4] is not None and a[4] == b[4]:
                continue
            if layer == "metal1" and {a[4], b[4]} <= {"VSS", "vss"} | {"VDD", "vdd"} and a[4][-2:].lower() == b[4][-2:].lower():
                continue
            d = dist(a, b)
            if d < sp - 1e-6:
                bad.append(f"{layer}: {a[4]} {a[:4]} and {b[4]} {b[:4]} are {d:.3f} um apart (< {sp})")
if bad:
    print("\n".join(bad[:40]))
    raise SystemExit(f"{len(bad)} spacing conflicts")

# ---------------------------------------------------------------- labels, ports, properties
n = 1
for net in PORTS:
    d = info["nets"][net]
    T += [box(d["x1"], d["track"] - 0.14, d["x1"] + 0.28, d["track"] + 0.14), f"label {net} c metal3", f"port make {n}"]
    n += 1
T += [box(XL + 0.5, 3.70, XL + 0.9, 4.10), "label VDD c metal1", f"port make {n}"]; n += 1
T += [box(XL + 0.5, -0.20, XL + 0.9, 0.20), "label VSS c metal1", f"port make {n}"]
for net, lx, ly in lab:
    if net in PORTS:
        continue
    T += [box(lx - 0.1, ly - 0.1, lx + 0.1, ly + 0.1), f"label {net} c metal3"]
u = lambda v: int(round(v / G))
T += [f"property MASKHINTS_NPLUS \"{u(XL - 0.08)} {u(-0.23)} {u(XR + 0.08)} {u(1.77)}\"",
      f"property MASKHINTS_PPLUS \"{u(XL - 0.08)} {u(1.77)} {u(XR + 0.08)} {u(4.15)}\"",
      f"property FIXED_BBOX \"0 0 {u(W)} {u(3.92)}\""]
T += [f"save {name}"]
open(out, "w").write("\n".join(T) + "\n")
info["x"] = X
json.dump(info, open(out.replace(".tcl", "_info.json"), "w"), indent=1)
print(f"{name}: row {W:.2f} um x 3.92 um, NF = {NF}")
for net, d in info["nets"].items():
    print(f"  {net:4s} Metal3 y={d['track']:.2f} x {d['x1']:.2f}..{d['x2']:.2f}, landings {list(d['pins'].values())}")
