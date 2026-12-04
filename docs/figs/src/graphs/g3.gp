load "common.gp"
set title "Delay d set by the analog pin ua[0], at three process corners (extracted layout)" font ",24"
set xlabel "control voltage on ua[0] (V)" font ",22"; set ylabel "d, capture edge to early-sample clock (ns)" font ",22"
set xrange [0.85:3.65]; set yrange [0:12]
set key right top font ",20" spacing 1.3
set label 9 "ngspice 42 on the Magic 8.3.573 extraction; verification/physical/sim/dly_post573_*.json (delay line unchanged in 02c3891 to 0.01 ps)" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "d_ss.dat" u 1:2 w lp lw 4 pt 7 ps 1.6 lc rgb "#c0392b" t "slow (ss), 3.0 V, 125 °C", \
     "d_typ.dat" u 1:2 w lp lw 4 pt 5 ps 1.6 lc rgb "#1f4e9c" t "typical, 3.3 V, 27 °C", \
     "d_ff.dat" u 1:2 w lp lw 4 pt 9 ps 1.8 lc rgb "#1e8449" t "fast (ff), 3.6 V, −40 °C"
