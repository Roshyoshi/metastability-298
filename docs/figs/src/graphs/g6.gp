load "common.gp"
set title "N2 (jamb latch): time constant of the predicted count, before and after the driver change of 26 Nov" font ",23"
set xlabel "early-clock delay after the bank's capture edge (ns)" font ",22"; set ylabel "local time constant of the count (ps)" font ",22"
set xrange [2.6:6.2]; set yrange [0:40]
set key right center font ",20" spacing 1.4
set arrow 1 from 2.6,29.57 to 6.2,29.57 nohead dt 2 lw 2.5 lc rgb "#333333"
set label 1 "latch time constant of N2: 29.6 ps" at 4.6,31.3 font ",19"
set label 2 "02c3891 (submitted): 28.7 ps, 0.97 of the latch's" at 3.3,25.8 font ",19" tc rgb "#1e8449"
set label 3 "e449093: 11.7 ps, the slow capture edge hid the latch" at 3.3,8.6 font ",19" tc rgb "#c0392b"
set label 9 "ngspice 42 on the Magic 8.3.573 extraction, typical corner; verification/physical/sim/count_n2.json (e449093) and verification/bank_driver/sim/count_n2_divider_edge.json (02c3891)" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
set label 8 "The bank is the same in the layout of 5 Dec 2026, so these results stand for it." at screen 0.012,0.058 font ",14" tc rgb "#555555" noenhanced
plot "count_n2_new.dat" u 1:3 w lp lw 4 pt 5 ps 1.6 lc rgb "#1e8449" t "02c3891: capture edge from inv_4 and inv_12 (rise 0.29 ns)" noenhanced, \
     "count_n2_old.dat" u 1:3 w lp lw 4 pt 7 ps 1.6 lc rgb "#c0392b" t "e449093: capture edge from two inv_2 (rise 1.05 ns)" noenhanced
