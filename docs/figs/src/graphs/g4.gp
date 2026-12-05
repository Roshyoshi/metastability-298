load "common.gp"
set title "Simulated time constant {/Symbol t} of each flip-flop's master latch (extracted layout)" font ",24"
set ylabel "{/Symbol t} (ps)" font ",22"
set style data histograms; set style histogram clustered gap 1.4; set style fill solid 0.9 border rgb "#333333"; set boxwidth 0.95
set yrange [0:350]; set key right top font ",20" spacing 1.3
set xtics font ",21" nomirror
set label 9 "growth method, ngspice 45 on the Magic 8.3.703 extraction of the layout of 5 Dec 2026; verification/early_clock/sim/tau_*.json. DUT1 (library cell) has no accessible latch nodes" at screen 0.012,0.022 font ",14" tc rgb "#555555" noenhanced
plot "tau.dat" u 2:xtic(1) lc rgb "#c0392b" t "slow (ss), 3.0 V, 125 °C", \
     "" u 3 lc rgb "#1f4e9c" t "typical, 3.3 V, 27 °C", \
     "" u 4 lc rgb "#1e8449" t "fast (ff), 3.6 V, −40 °C", \
     "" u ($0-0.0):($3+12):(sprintf("%.1f",$3)) w labels font ",17" notitle
