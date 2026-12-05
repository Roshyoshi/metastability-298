Delay *d* against *t*, the time of the `ui_in[5]` edge after the clock edge that makes the capture edge, typical corner, 3.3 V, 27 C (ns). *d* is from the capture edge at the flip-flops under test to the early-sample clock at the early observer; *M* is the delay between the monitor pins `uio[4]` and `uio[5]`.

| *t* | *d*, schematic | *d*, layout | *M* - *d*, schematic | *M* - *d*, layout |
| --- | --- | --- | --- | --- |
| 2.0 ns | 1.08 | 0.60 | 0.00 | -0.02 |
| 3.0 ns | 2.08 | 1.60 | 0.00 | -0.05 |
| 4.0 ns | 3.08 | 2.60 | 0.00 | -0.02 |
| 5.0 ns | 4.08 | 3.60 | 0.00 | -0.01 |
| 6.0 ns | 5.08 | 4.60 | 0.00 | 0.00 |
| 7.0 ns | 6.08 | 5.60 | 0.00 | 0.01 |
| 8.0 ns | 7.08 | 6.60 | 0.00 | 0.01 |

When the chosen flip-flop's new value reaches the early observer, after the same capture edge (ns). An early sample taken before this reads the old value, so *d* has to be longer.

| Flip-flop | rising, schematic | falling, schematic | rising, layout | falling, layout |
| --- | --- | --- | --- | --- |
| DUT1: library `dffq_1` | 1.17 | 1.16 | 2.05 | 2.15 |
| DUT2: NAND, baseline | 0.90 | 1.10 | 1.55 | 1.82 |
| DUT3: NAND, keeper doubled | 0.91 | 1.10 | 1.68 | 2.00 |
| DUT4: NAND, forward gate doubled | 0.90 | 1.11 | 1.63 | 1.95 |

Regeneration time constant tau of the master latch (ps). The schematic carries its wiring estimates: 0.25 fF on each latch node and 0.05 fF between them.

| Flip-flop | typical 3.3 V 27 C, schematic | typical 3.3 V 27 C, layout | slow 3.0 V -40 C, schematic | slow 3.0 V -40 C, layout | slow 3.0 V 125 C, schematic | slow 3.0 V 125 C, layout | fast 3.6 V -40 C, schematic | fast 3.6 V -40 C, layout |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DUT2: NAND, baseline | 88.8 | 136.2 | 114.7 | 176.1 | 170.8 | 258.5 | 53.4 | 82.4 |
| DUT3: NAND, keeper doubled | 80.6 | 113.9 | 104.0 | 147.5 | 155.2 | 216.5 | 48.3 | 69.0 |
| DUT4: NAND, forward gate doubled | 102.0 | 163.2 | 131.4 | 210.3 | 195.8 | 309.1 | 61.3 | 98.9 |

Wiring capacitance Magic extracted on the latch nodes `mq` and `mqb`: DUT2 2.61 and 2.45 fF; DUT3 2.49 and 2.41 fF; DUT4 2.71 and 2.50 fF.

Controller timing over eight count pulses, `ui_in[6]` toggling before every capture, *t* = 12 ns.

| Measured | typical 3.3 V 27 C, schematic | typical 3.3 V 27 C, layout | slow 3.0 V -40 C, schematic | slow 3.0 V -40 C, layout | slow 3.0 V 125 C, schematic | slow 3.0 V 125 C, layout | fast 3.6 V -40 C, schematic | fast 3.6 V -40 C, layout |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `run` edge, 10 % to 90 % (ns) | 3.32 | 9.53 | 3.82 | 11.56 | 5.86 | 17.42 | 2.14 | 5.87 |
| `allow_count` rises after `b` falls (ns) | 0.85 | 1.54 | 1.15 | 2.13 | 1.68 | 3.02 | 0.49 | 0.89 |
| lowest `tick_n` before the first count (V) | 3.23 | 3.26 | 2.94 | 2.96 | 2.93 | 2.96 | 3.53 | 3.55 |
| `b` rising to `tick_n` falling (ns) | 0.17 | 0.77 | 0.22 | 1.06 | 0.32 | 1.49 | 0.10 | 0.45 |
| count pulse width (ns) | 99.8 | 99.7 | 99.7 | 99.6 | 99.5 | 99.3 | 99.9 | 99.8 |
| `tick_n` to `n[0]` (ns) | 0.87 | 1.65 | 1.17 | 2.28 | 1.73 | 3.26 | 0.50 | 0.95 |
| `n[0]` to `n[1]`, through the inverter (ns) | 0.94 | 1.66 | 1.27 | 2.28 | 1.86 | 3.25 | 0.55 | 0.97 |
| counter stage, output rising, the slower of `n[2]` and `n[3]` (ns) | 0.87 | 1.77 | 1.17 | 2.41 | 1.72 | 3.44 | 0.51 | 1.03 |
| counter stage, output falling (ns) | 0.58 | 1.20 | 0.78 | 1.63 | 1.13 | 2.30 | 0.35 | 0.71 |
| last count settled after `b` rises: the steps above and 15 more stages (ns) | 15.1 | 30.6 | 20.2 | 41.8 | 29.7 | 59.7 | 8.8 | 17.8 |
| *d* at this *t* (ns) | 11.08 | 10.60 | 10.73 | 10.06 | 10.20 | 9.29 | 11.46 | 11.18 |
| new value at the early observer, rising (ns) | 0.90 | 1.55 | 1.18 | 2.10 | 1.78 | 3.02 | 0.53 | 0.90 |
| new value at the early observer, falling (ns) | 1.10 | 1.82 | 1.51 | 2.54 | 2.21 | 3.61 | 0.63 | 1.05 |
| events counted after 8 count pulses | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| average supply current while counting (uA) | 28.2 | 44.6 | 23.9 | 38.3 | 25.5 | 40.1 | 31.8 | 50.3 |
| busy, done, fault (V) | 3.3, 0.0, 0.0 | 3.3, 0.0, 0.0 | 3.0, 0.0, 0.0 | 3.0, 0.0, 0.0 | 3.0, 0.0, 0.0 | 3.0, 0.0, 0.0 | 3.6, 0.0, 0.0 | 3.6, 0.0, 0.0 |

Event path, four count pulses, `ui_in[6]` toggling before every capture. With *d* shorter than the arrival the early reading is the old value and every counted trial is an event; with *d* well beyond it no trial is.

| Netlist | Corner | *t* | *d* (ns) | arrival, rising (ns) | arrival, falling (ns) | events | busy, done, fault (V) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| schematic | slow 3.0 V 125 C | 14.0 ns | 12.20 | 1.78 | 2.21 | 0 | 3.0, 0.0, 0.0 |
| schematic | typical 3.3 V 27 C | 2.0 ns | 1.08 | 0.90 | 1.10 | 2 | 3.3, 0.0, 0.0 |
| layout | slow 3.0 V 125 C | 14.0 ns | 11.29 | 3.02 | 3.61 | 0 | 3.0, 0.0, 0.0 |
| layout | typical 3.3 V 27 C | 2.0 ns | 0.60 | 1.54 | 1.82 | 4 | 3.3, 0.0, 0.0 |

