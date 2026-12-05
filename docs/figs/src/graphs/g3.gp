load "common.gp"
set title "Delay d set by the time t of the edge on ui[5] (typical corner)" font ",24"
set xlabel "t, edge on ui[5] after the clock edge that makes the capture edge (ns)" font ",22"; set ylabel "d, capture edge to early-sample clock (ns)" font ",22"
set xrange [1.5:8.5]; set yrange [0:8]
set key left top font ",20" spacing 1.3
set label 1 "layout: d = t − 1.40 ns" at 5.6,3.2 font ",20" tc rgb "#1f4e9c"
set label 2 "schematic: d = t − 0.92 ns" at 3.0,5.6 font ",20" tc rgb "#888888"
set label 9 "ngspice 45, whole tile, 3.3 V, 27 °C; layout: Magic 8.3.703 extraction of the layout of 5 Dec 2026; verification/early_clock/results_postlayout.txt (captures 2 and 3)" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "d_t.dat" u 1:3 w lp lw 4 pt 7 ps 1.7 lc rgb "#1f4e9c" t "extracted layout", \
     "" u 1:2 w lp lw 3 pt 5 ps 1.4 dt 2 lc rgb "#888888" t "schematic netlist"
