load "common.gp"
set title "Predicted count of DUT2 against the delay d (count model, typical corner)" font ",24"
set xlabel "delay d (ns)" font ",22"; set ylabel "events per 65,535-trial block, per MHz of data rate" font ",21"
set logscale y; set format y "10^{%L}"
set xrange [2.2:5.6]; set yrange [1e-8:100]
set key left bottom font ",20" spacing 1.3
set arrow 1 from 3.059,1e-8 to 3.059,100 nohead dt 2 lw 2 lc rgb "#555555"
set label 1 "straight part begins at d = 3.06 ns" at 3.10,30 font ",19"
set label 2 "slope over 3.06 to 3.66 ns: 131.7 ps;  over 4.06 to 5.06 ns: 135.0 ps" at 3.10,8 font ",19"
set label 3 "(latch {/Symbol t} = 136.1 ps)" at 3.10,2.2 font ",19"
set label 9 "ngspice 45 on the Magic 8.3.703 extraction of the layout of 5 Dec 2026; verification/early_clock/sim/count_dut2.json. Floors: 1.58 ns (rising data), 2.16 ns (falling data)" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "count_dut2.dat" u 1:2 w lp lw 4 pt 7 ps 1.7 lc rgb "#1f4e9c" t "DUT2, rising and falling data together"
