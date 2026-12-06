#!/usr/bin/env python3
"""KLayout pictures of the tile in the PDK's layer colours (docs/figs/klayout_*.png).
usage: python3 docs/figs/src/klayout_views.py <gds> <PDK_ROOT>/gf180mcuD/libs.tech/klayout/tech/gf180mcu.lyp <out folder>
Needs the KLayout Python module (pip install klayout; 0.30.14 was used). The views are rendered by KLayout's own
LayoutView, as the KLayout window shows them; the tile boundary layer (0/0) is hidden. Close-ups are in um."""
import sys, json, os
import klayout.db as db, klayout.lay as lay
gds, lyp, out = sys.argv[1:4]
plan = json.load(open(os.path.join(os.path.dirname(os.path.abspath(gds)), "..", "layout", "layout_plan.json")))
rows = {r["name"]: r for r in plan["rows"]}
xo = next(x for x, cell, inst in rows["F1"]["cells"] if inst == "obs0")      # obs0, obs1, then the early observer
xe = next(x for x, cell, inst in rows["F1"]["cells"] if inst == "early_observer")
rows_bn = next(r for r in plan["bank"]["rows"] if r["name"] == "BN")     # row of N4 and its level shifter
VIEWS = {
    "tile": (0, 0, 346.64, 325.36),
    "cells": (146, 36, 338, 327),
    "frontend_and_duts": (184, 197, 312, 233),
    "three_nand_flipflops": (272, 208.5, 310, 232),
    "dut2_baseline": (278, 209.6, 308.5, 216.4),
    "early_observer_buffers": (xo - 1.5, rows["F1"]["y"] - 1.5, xe + 17.5, rows["F1"]["y"] + 5.5),
    # since 6 Dec 2026 ua[0] supplies N4: the pin and the foot of its Metal4 column, the row of N4 and its level
    # shifter, the two blocks, and the decoupling rows below the bank
    "ua0_column": (319.3, 0, 335.3, 12),
    "bank": (230, 157, 332, 199.5),
    "n4_row": (rows_bn["x0"] - 1.5, rows_bn["y"] - 1.0, 330.5, rows_bn["y"] + 5.0),
    "level_shifter": (rows_bn["x0"] - 0.3, rows_bn["y"] - 0.4, rows_bn["x0"] + 11.3, rows_bn["y"] + 4.4),
    "n4": (rows_bn["x0"] + 14.6, rows_bn["y"] - 0.4, rows_bn["x0"] + 63.5, rows_bn["y"] + 4.4),
    "ua0_decoupling": (150, 36, 332, 160),
    "n2_jamb_latch": (232.5, 167.3, 265.5, 173.6),
    "n1_nand_3v3": (263.3, 167.3, 293.5, 173.6),
    "controller": (152, 232, 308, 307),
    "pins_and_drivers": (146, 303, 346.64, 325.36),
}
def view(only=None, bg="#000000"):
    v = lay.LayoutView(); v.load_layout(gds, True); v.load_layer_props(lyp)
    v.set_config("background-color", bg); v.set_config("text-visible", "false"); v.set_config("grid-visible", "false")
    it = v.begin_layers()
    while not it.at_end():
        lp = it.current(); key = (lp.source_layer, lp.source_datatype)
        vis = key != (0, 0) if only is None else key in only
        if lp.visible != vis:
            n = lp.dup(); n.visible = vis; v.set_layer_properties(it, n)
        it.next()
    v.max_hier(); return v
os.makedirs(out, exist_ok=True)
v = view()
for name, (x1, y1, x2, y2) in VIEWS.items():
    w = 3200; h = max(500, min(int(w * (y2 - y1) / (x2 - x1)), 3200))
    v.save_image_with_options(os.path.join(out, f"klayout_{name}.png"), w, h, 0, 2, 0, db.DBox(x1, y1, x2, y2), False)
p = view(only={(42, 0), (40, 0), (46, 0)})          # Metal3, Via3, Metal4: the supply stripes and straps
p.save_image_with_options(os.path.join(out, "klayout_power_metal3_metal4.png"), 3200, 3003, 0, 2, 0, db.DBox(0, 0, 346.64, 325.36), False)
print("saved", len(VIEWS) + 1, "pictures in", out)
