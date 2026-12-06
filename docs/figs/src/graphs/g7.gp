load "common.gp"
set title "N4: simulated time constant {/Symbol t} of its master latch against its supply V_{UA} on ua[0]" font ",24"
set xlabel "V_{UA} (V)" font ",22"; set ylabel "{/Symbol t} (ps)" font ",22"
set logscale y; set yrange [20:20000]; set xrange [0.95:3.7]
set key right top font ",20" spacing 1.3
set label 9 "growth method, ngspice 42 on the Magic 8.3.703 extraction of the layout of 6 Dec 2026; verification/analog_pin/sim/tau_*.json. With V_UA at the supply, N4 is N1" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "tau_n4_ss.dat" w lp lw 3 pt 7 ps 1.6 lc rgb "#c0392b" t "slow (ss), 125 °C", \
     "tau_n4_typical.dat" w lp lw 3 pt 7 ps 1.6 lc rgb "#1f4e9c" t "typical, 27 °C", \
     "tau_n4_ff.dat" w lp lw 3 pt 7 ps 1.6 lc rgb "#1e8449" t "fast (ff), −40 °C"
