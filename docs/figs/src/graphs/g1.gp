load "common.gp"
set title "DUT2 (baseline NAND flip-flop): master latch leaving balance, extracted layout of 5 Dec 2026" font ",24"
set xlabel "time after release (ns)" font ",22"; set ylabel "latch nodes mq and mqb (V)" font ",22"
set xrange [0:3]; set yrange [-0.1:3.45]
set key right center font ",19" spacing 1.3
set arrow 1 from 1.03375,2.62 to 1.66083,2.62 heads size 0.035,25 lw 2.5 lc rgb "#000000"
set label 1 "the two copies cross 0.75 V_{DD} 0.627 ns apart" at 0.06,3.05 font ",20"
set label 3 "0.627 ns = {/Symbol t} ln 100,  so {/Symbol t} = 136.2 ps" at 0.06,2.85 font ",20"
set arrow 2 from 1.03375,2.475 to 1.03375,2.7 nohead dt 2 lw 1.5 lc rgb "#555555"
set arrow 3 from 1.66083,2.475 to 1.66083,2.7 nohead dt 2 lw 1.5 lc rgb "#555555"
set label 2 "0.75 V_{DD}" at 2.55,2.38 font ",17" tc rgb "#555555"
set arrow 4 from 0,2.475 to 3,2.475 nohead dt 3 lw 1 lc rgb "#888888"
set label 9 "ngspice 45, typical corner, 3.3 V, 27 °C; netlist extracted by Magic 8.3.703 from the layout of 5 Dec 2026 (GDS 23e4dbe5); bench layout/make_tb_tau.py" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "growth.dat" u 1:6 w l lw 4 lc rgb "#c0392b" t "copy tipped 100× harder: mq", \
     "" u 1:7 w l lw 4 lc rgb "#e59866" t "copy tipped 100× harder: mqb", \
     "" u 1:8 w l lw 4 lc rgb "#1f4e9c" t "copy with the small tip: mq", \
     "" u 1:9 w l lw 4 lc rgb "#7fb3d5" t "copy with the small tip: mqb"
