#!/usr/bin/env python3
"""Turn the UART log of the FPGA harness (fpga/rtl/tt_harness_top.v) into survey.csv for fit_tau.py.

The harness prints, for each block of a sweep, a line "PPPP KKKK F": the phase position (signed
16-bit, hex), K (hex) and the fault flag. A line "# D n" before a sweep names the flip-flop:
n = {sw_bank, sw_dut}, 0 to 3 for DUT1 to DUT4 and 4 to 7 for N1 to N4. The delay of the early
edge is t = position x step; the step is 14.88 ps with the 1200 MHz VCO (29.76 ps in the harness of
25 Nov 2026). Blocks with fault set are counted as faults and left out, as metachar_host does.
Rows of equal (flip-flop, position) are summed, so several sweeps may share one log.

usage:
  harness_log.py uart.log -o survey.csv [--step 14.88] [--trials 65535] [--v-ua 1.5]
  (--v-ua records the voltage the bench held on ua[0] for N4 rows)
"""
import argparse, re, sys

NAMES = ["DUT1", "DUT2", "DUT3", "DUT4", "N1", "N2", "N3", "N4"]
LINE = re.compile(r"^([0-9A-Fa-f]{4}) ([0-9A-Fa-f]{4}) ([01])$")


def parse(lines, step_ps=14.88, trials=65_535):
    rows, ff = {}, None
    for raw in lines:
        s = raw.strip()
        if s.startswith("# D "):
            ff = NAMES[int(s[4:], 16) & 7]
            continue
        m = LINE.match(s)
        if not m:
            continue
        if ff is None:
            raise ValueError("data line before any '# D' line: " + s)
        pos = int(m.group(1), 16)
        pos = pos - 0x10000 if pos & 0x8000 else pos
        k, fault = int(m.group(2), 16), int(m.group(3))
        r = rows.setdefault((ff, pos), {"dut": ff, "t_ps": pos * step_ps, "events": 0, "trials": 0,
                                        "blocks": 0, "faults": 0})
        if fault:
            r["faults"] += 1
        else:
            r["events"] += k
            r["trials"] += trials
            r["blocks"] += 1
    return [rows[k] for k in sorted(rows, key=lambda k: (k[0], k[1]))]


def write(rows, path, v_ua=None):
    with open(path, "w") as f:
        f.write("t_ps,dut,v_ua,events,trials,blocks,faults,source\n")
        for r in rows:
            v = "%.3f" % v_ua if (v_ua is not None and r["dut"] == "N4") else ""
            f.write("%.2f,%s,%s,%d,%d,%d,%d,async\n" % (r["t_ps"], r["dut"], v, r["events"], r["trials"],
                                                      r["blocks"], r["faults"]))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("log")
    ap.add_argument("-o", "--out", default="survey.csv")
    ap.add_argument("--step", type=float, default=14.88, help="ps per phase step")
    ap.add_argument("--trials", type=int, default=65_535, help="trials per block")
    ap.add_argument("--v-ua", type=float, default=None)
    a = ap.parse_args()
    rows = parse(open(a.log, errors="replace"), a.step, a.trials)
    write(rows, a.out, a.v_ua)
    print("%d settings written to %s" % (len(rows), a.out), file=sys.stderr)


if __name__ == "__main__":
    main()
