load "common.gp"
set title "The three NAND master latches: difference between the latch nodes (log scale)" font ",24"
set xlabel "time after release (ns)" font ",22"; set ylabel "|v(mq) − v(mqb)| (V)" font ",22"
set logscale y; set format y "10^{%L}"
set xrange [0:2.6]; set yrange [1e-5:5]
set key left top font ",20" spacing 1.3
set label 1 "straight line on this scale = exponential growth; its slope is 1/{/Symbol t}" at 1.0,2e-5 font ",19"
set label 9 "ngspice 45, typical corner, 3.3 V, 27 °C; extraction by Magic 8.3.703 of the layout of 5 Dec 2026 (GDS 23e4dbe5)" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "sep.dat" u 1:3 w l lw 4 lc rgb "#1e8449" t "DUT3, keeper doubled: {/Symbol t} = 113.9 ps", \
     "" u 1:2 w l lw 4 lc rgb "#1f4e9c" t "DUT2, baseline: {/Symbol t} = 136.2 ps", \
     "" u 1:4 w l lw 4 lc rgb "#c0392b" t "DUT4, forward doubled: {/Symbol t} = 163.2 ps"
