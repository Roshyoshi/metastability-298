v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {early_observer: dffq_1 clocked from the pin ui_in[5]} 0 -230 0 0 0.45 0.45 {}
T {obs0, obs1 buffer the bench's early edge on ui_in[5] into early_clk; the flip-flop samples selected_q at that edge, a time d after capture.} 0 -190 0 0 0.26 0.26 {}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 140 770 0 0 {name=Mobs0_i_0 L=0.6u W=0.82u nf=1 m=1 ad=4.1e-13 as=4.1e-13 pd=2.64e-06 ps=2.64e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 140 60 0 0 {name=Mobs0_i_1 L=0.5u W=1.22u nf=1 m=1 ad=6.1e-13 as=6.1e-13 pd=3.44e-06 ps=3.44e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 500 770 0 0 {name=Mobs1_i_0_0 L=0.6u W=0.82u nf=1 m=1 ad=4.1e-13 as=4.1e-13 pd=2.64e-06 ps=2.64e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 700 770 0 0 {name=Mobs1_i_0_1 L=0.6u W=0.82u nf=1 m=1 ad=4.1e-13 as=4.1e-13 pd=2.64e-06 ps=2.64e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 500 60 0 0 {name=Mobs1_i_1_0 L=0.5u W=1.22u nf=1 m=1 ad=6.1e-13 as=6.1e-13 pd=3.44e-06 ps=3.44e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 700 60 0 0 {name=Mobs1_i_1_1 L=0.5u W=1.22u nf=1 m=1 ad=6.1e-13 as=6.1e-13 pd=3.44e-06 ps=3.44e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 1060 770 0 0 {name=Mearly_observer_tn3 L=0.6u W=0.405u nf=1 m=1 ad=2.025e-13 as=2.025e-13 pd=1.81e-06 ps=1.81e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 1420 770 0 0 {name=Mearly_observer_tn4 L=0.6u W=0.405u nf=1 m=1 ad=2.025e-13 as=2.025e-13 pd=1.81e-06 ps=1.81e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 1780 770 0 0 {name=Mearly_observer_tn5 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 1780 620 0 0 {name=Mearly_observer_tn8 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 1980 620 0 0 {name=Mearly_observer_tn6 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 1980 770 0 0 {name=Mearly_observer_tn7 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 2340 770 0 0 {name=Mearly_observer_tn0 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 2340 620 0 0 {name=Mearly_observer_tn9 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 2540 620 0 0 {name=Mearly_observer_tn11 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 2540 770 0 0 {name=Mearly_observer_tn12 L=0.6u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 2900 770 0 0 {name=Mearly_observer_tn10 L=0.6u W=0.4u nf=1 m=1 ad=2e-13 as=2e-13 pd=1.8e-06 ps=1.8e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_06v0.sym} 3260 770 0 0 {name=Mearly_observer_tn1 L=0.6u W=0.82u nf=1 m=1 ad=4.1e-13 as=4.1e-13 pd=2.64e-06 ps=2.64e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 1060 60 0 0 {name=Mearly_observer_tp3 L=0.5u W=0.865u nf=1 m=1 ad=4.325e-13 as=4.325e-13 pd=2.73e-06 ps=2.73e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 1420 60 0 0 {name=Mearly_observer_tp4 L=0.5u W=0.865u nf=1 m=1 ad=4.325e-13 as=4.325e-13 pd=2.73e-06 ps=2.73e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 1780 60 0 0 {name=Mearly_observer_tp12 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 1780 210 0 0 {name=Mearly_observer_tp11 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 1980 210 0 0 {name=Mearly_observer_tp6 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 1980 60 0 0 {name=Mearly_observer_tp5 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 2340 60 0 0 {name=Mearly_observer_tp0 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 2340 210 0 0 {name=Mearly_observer_tp7 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 2540 210 0 0 {name=Mearly_observer_tp9 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 2540 60 0 0 {name=Mearly_observer_tp10 L=0.5u W=0.36u nf=1 m=1 ad=1.8e-13 as=1.8e-13 pd=1.72e-06 ps=1.72e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 2900 60 0 0 {name=Mearly_observer_tp8 L=0.5u W=0.8u nf=1 m=1 ad=4e-13 as=4e-13 pd=2.6e-06 ps=2.6e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_06v0.sym} 3260 60 0 0 {name=Mearly_observer_tp1 L=0.5u W=1.22u nf=1 m=1 ad=6.1e-13 as=6.1e-13 pd=3.44e-06 ps=3.44e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_05v0 spiceprefix=X}
T {obs0} 110 -35 0 0 0.3 0.3 {}
T {obs1} 470 -35 0 0 0.3 0.3 {}
T {early_observer} 1030 -35 0 0 0.3 0.3 {}
N 160 800 160 820 {lab=0}
C {devices/gnd.sym} 160 820 0 0 {name=s1 lab=0}
N 160 770 190 770 {lab=0}
C {devices/gnd.sym} 190 770 0 0 {name=s2 lab=0}
N 160 30 160 10 {lab=VDD}
C {devices/vdd.sym} 160 10 0 0 {name=s3 lab=VDD}
N 160 60 190 60 {lab=VDD}
C {devices/vdd.sym} 190 60 0 0 {name=s4 lab=VDD}
N 520 800 520 820 {lab=0}
C {devices/gnd.sym} 520 820 0 0 {name=s5 lab=0}
N 520 770 550 770 {lab=0}
C {devices/gnd.sym} 550 770 0 0 {name=s6 lab=0}
N 720 800 720 820 {lab=0}
C {devices/gnd.sym} 720 820 0 0 {name=s7 lab=0}
N 720 770 750 770 {lab=0}
C {devices/gnd.sym} 750 770 0 0 {name=s8 lab=0}
N 520 30 520 10 {lab=VDD}
C {devices/vdd.sym} 520 10 0 0 {name=s9 lab=VDD}
N 520 60 550 60 {lab=VDD}
C {devices/vdd.sym} 550 60 0 0 {name=s10 lab=VDD}
N 720 30 720 10 {lab=VDD}
C {devices/vdd.sym} 720 10 0 0 {name=s11 lab=VDD}
N 720 60 750 60 {lab=VDD}
C {devices/vdd.sym} 750 60 0 0 {name=s12 lab=VDD}
N 1080 800 1080 820 {lab=0}
C {devices/gnd.sym} 1080 820 0 0 {name=s13 lab=0}
N 1080 770 1110 770 {lab=0}
C {devices/gnd.sym} 1110 770 0 0 {name=s14 lab=0}
N 1440 800 1440 820 {lab=0}
C {devices/gnd.sym} 1440 820 0 0 {name=s15 lab=0}
N 1440 770 1470 770 {lab=0}
C {devices/gnd.sym} 1470 770 0 0 {name=s16 lab=0}
N 1800 800 1800 820 {lab=0}
C {devices/gnd.sym} 1800 820 0 0 {name=s17 lab=0}
N 1800 770 1830 770 {lab=0}
C {devices/gnd.sym} 1830 770 0 0 {name=s18 lab=0}
N 1800 620 1830 620 {lab=0}
C {devices/gnd.sym} 1830 620 0 0 {name=s19 lab=0}
N 2000 620 2030 620 {lab=0}
C {devices/gnd.sym} 2030 620 0 0 {name=s20 lab=0}
N 2000 800 2000 820 {lab=0}
C {devices/gnd.sym} 2000 820 0 0 {name=s21 lab=0}
N 2000 770 2030 770 {lab=0}
C {devices/gnd.sym} 2030 770 0 0 {name=s22 lab=0}
N 2360 800 2360 820 {lab=0}
C {devices/gnd.sym} 2360 820 0 0 {name=s23 lab=0}
N 2360 770 2390 770 {lab=0}
C {devices/gnd.sym} 2390 770 0 0 {name=s24 lab=0}
N 2360 620 2390 620 {lab=0}
C {devices/gnd.sym} 2390 620 0 0 {name=s25 lab=0}
N 2560 620 2590 620 {lab=0}
C {devices/gnd.sym} 2590 620 0 0 {name=s26 lab=0}
N 2560 800 2560 820 {lab=0}
C {devices/gnd.sym} 2560 820 0 0 {name=s27 lab=0}
N 2560 770 2590 770 {lab=0}
C {devices/gnd.sym} 2590 770 0 0 {name=s28 lab=0}
N 2920 800 2920 820 {lab=0}
C {devices/gnd.sym} 2920 820 0 0 {name=s29 lab=0}
N 2920 770 2950 770 {lab=0}
C {devices/gnd.sym} 2950 770 0 0 {name=s30 lab=0}
N 3280 800 3280 820 {lab=0}
C {devices/gnd.sym} 3280 820 0 0 {name=s31 lab=0}
N 3280 770 3310 770 {lab=0}
C {devices/gnd.sym} 3310 770 0 0 {name=s32 lab=0}
N 1080 30 1080 10 {lab=VDD}
C {devices/vdd.sym} 1080 10 0 0 {name=s33 lab=VDD}
N 1080 60 1110 60 {lab=VDD}
C {devices/vdd.sym} 1110 60 0 0 {name=s34 lab=VDD}
N 1440 30 1440 10 {lab=VDD}
C {devices/vdd.sym} 1440 10 0 0 {name=s35 lab=VDD}
N 1440 60 1470 60 {lab=VDD}
C {devices/vdd.sym} 1470 60 0 0 {name=s36 lab=VDD}
N 1800 30 1800 10 {lab=VDD}
C {devices/vdd.sym} 1800 10 0 0 {name=s37 lab=VDD}
N 1800 60 1830 60 {lab=VDD}
C {devices/vdd.sym} 1830 60 0 0 {name=s38 lab=VDD}
N 1800 210 1830 210 {lab=VDD}
C {devices/vdd.sym} 1830 210 0 0 {name=s39 lab=VDD}
N 2000 210 2030 210 {lab=VDD}
C {devices/vdd.sym} 2030 210 0 0 {name=s40 lab=VDD}
N 2000 30 2000 10 {lab=VDD}
C {devices/vdd.sym} 2000 10 0 0 {name=s41 lab=VDD}
N 2000 60 2030 60 {lab=VDD}
C {devices/vdd.sym} 2030 60 0 0 {name=s42 lab=VDD}
N 2360 30 2360 10 {lab=VDD}
C {devices/vdd.sym} 2360 10 0 0 {name=s43 lab=VDD}
N 2360 60 2390 60 {lab=VDD}
C {devices/vdd.sym} 2390 60 0 0 {name=s44 lab=VDD}
N 2360 210 2390 210 {lab=VDD}
C {devices/vdd.sym} 2390 210 0 0 {name=s45 lab=VDD}
N 2560 210 2590 210 {lab=VDD}
C {devices/vdd.sym} 2590 210 0 0 {name=s46 lab=VDD}
N 2560 30 2560 10 {lab=VDD}
C {devices/vdd.sym} 2560 10 0 0 {name=s47 lab=VDD}
N 2560 60 2590 60 {lab=VDD}
C {devices/vdd.sym} 2590 60 0 0 {name=s48 lab=VDD}
N 2920 30 2920 10 {lab=VDD}
C {devices/vdd.sym} 2920 10 0 0 {name=s49 lab=VDD}
N 2920 60 2950 60 {lab=VDD}
C {devices/vdd.sym} 2950 60 0 0 {name=s50 lab=VDD}
N 3280 30 3280 10 {lab=VDD}
C {devices/vdd.sym} 3280 10 0 0 {name=s51 lab=VDD}
N 3280 60 3310 60 {lab=VDD}
C {devices/vdd.sym} 3310 60 0 0 {name=s52 lab=VDD}
N 1080 740 1120 740 {lab=early_observer.ncki}
N 1080 740 1080 90 {lab=early_observer.ncki}
N 1120 740 1120 770 {lab=early_observer.ncki}
N 1120 770 1390 770 {lab=early_observer.ncki}
N 1390 770 1400 770 {lab=early_observer.ncki}
N 1390 770 1390 730 {lab=early_observer.ncki}
N 1080 90 1120 90 {lab=early_observer.ncki}
N 1390 730 1480 730 {lab=early_observer.ncki}
N 1480 730 1480 770 {lab=early_observer.ncki}
N 1480 770 1750 770 {lab=early_observer.ncki}
N 1750 770 1760 770 {lab=early_observer.ncki}
N 1750 770 1750 730 {lab=early_observer.ncki}
N 1120 90 1120 60 {lab=early_observer.ncki}
N 1120 60 1390 60 {lab=early_observer.ncki}
N 1390 60 1400 60 {lab=early_observer.ncki}
N 1390 60 1390 100 {lab=early_observer.ncki}
N 1390 100 1840 100 {lab=early_observer.ncki}
N 1840 100 1840 210 {lab=early_observer.ncki}
N 1840 210 1960 210 {lab=early_observer.ncki}
N 1750 730 2310 730 {lab=early_observer.ncki}
N 2310 730 2400 730 {lab=early_observer.ncki}
N 2310 730 2310 210 {lab=early_observer.ncki}
N 2400 730 2400 620 {lab=early_observer.ncki}
N 2400 620 2520 620 {lab=early_observer.ncki}
N 2310 210 2320 210 {lab=early_observer.ncki}
N 520 740 520 730 {lab=early_clk}
N 520 730 720 730 {lab=early_clk}
N 520 730 520 100 {lab=early_clk}
N 720 730 720 740 {lab=early_clk}
N 720 740 760 740 {lab=early_clk}
N 760 740 760 770 {lab=early_clk}
N 760 770 1030 770 {lab=early_clk}
N 1030 770 1030 490 {lab=early_clk}
N 1030 770 1040 770 {lab=early_clk}
N 520 100 720 100 {lab=early_clk}
N 520 100 520 90 {lab=early_clk}
N 720 100 720 90 {lab=early_clk}
N 720 90 760 90 {lab=early_clk}
N 760 90 760 60 {lab=early_clk}
N 760 60 1040 60 {lab=early_clk}
N 1030 490 3660 490 {lab=early_clk}
N 1440 740 1440 710 {lab=early_observer.cki}
N 1440 710 1440 120 {lab=early_observer.cki}
N 1440 710 1840 710 {lab=early_observer.cki}
N 1840 710 1840 620 {lab=early_observer.cki}
N 1840 620 1950 620 {lab=early_observer.cki}
N 1950 620 1960 620 {lab=early_observer.cki}
N 1950 620 1950 660 {lab=early_observer.cki}
N 1440 120 1480 120 {lab=early_observer.cki}
N 1440 120 1440 90 {lab=early_observer.cki}
N 1950 660 2040 660 {lab=early_observer.cki}
N 2040 660 2040 620 {lab=early_observer.cki}
N 2040 620 2290 620 {lab=early_observer.cki}
N 2290 620 2290 580 {lab=early_observer.cki}
N 2290 620 2320 620 {lab=early_observer.cki}
N 1480 120 1480 60 {lab=early_observer.cki}
N 1480 60 1760 60 {lab=early_observer.cki}
N 2290 580 2400 580 {lab=early_observer.cki}
N 2400 580 2400 210 {lab=early_observer.cki}
N 2400 210 2520 210 {lab=early_observer.cki}
N 2520 770 2510 770 {lab=early_observer.net3}
N 2510 770 2510 730 {lab=early_observer.net3}
N 2510 730 2510 100 {lab=early_observer.net3}
N 2510 730 2920 730 {lab=early_observer.net3}
N 2920 730 2920 740 {lab=early_observer.net3}
N 2920 740 2960 740 {lab=early_observer.net3}
N 2510 100 2920 100 {lab=early_observer.net3}
N 2510 100 2510 60 {lab=early_observer.net3}
N 2510 60 2520 60 {lab=early_observer.net3}
N 2960 740 2960 770 {lab=early_observer.net3}
N 2960 770 3240 770 {lab=early_observer.net3}
N 2920 100 2920 90 {lab=early_observer.net3}
N 2920 90 2960 90 {lab=early_observer.net3}
N 2960 90 2960 60 {lab=early_observer.net3}
N 2960 60 3240 60 {lab=early_observer.net3}
N 160 740 200 740 {lab=early_clk_b}
N 160 740 160 90 {lab=early_clk_b}
N 200 740 200 770 {lab=early_clk_b}
N 200 770 470 770 {lab=early_clk_b}
N 470 770 470 830 {lab=early_clk_b}
N 470 770 480 770 {lab=early_clk_b}
N 470 830 560 830 {lab=early_clk_b}
N 560 830 560 770 {lab=early_clk_b}
N 560 770 680 770 {lab=early_clk_b}
N 160 90 200 90 {lab=early_clk_b}
N 200 90 200 60 {lab=early_clk_b}
N 200 60 470 60 {lab=early_clk_b}
N 470 60 470 0 {lab=early_clk_b}
N 470 60 480 60 {lab=early_clk_b}
N 470 0 560 0 {lab=early_clk_b}
N 560 0 560 60 {lab=early_clk_b}
N 560 60 680 60 {lab=early_clk_b}
N 1800 590 1800 580 {lab=early_observer.net4}
N 1800 580 1800 250 {lab=early_observer.net4}
N 1800 580 2000 580 {lab=early_observer.net4}
N 2000 580 2000 590 {lab=early_observer.net4}
N 2000 590 2060 590 {lab=early_observer.net4}
N 1800 250 2000 250 {lab=early_observer.net4}
N 1800 250 1800 240 {lab=early_observer.net4}
N 2000 250 2000 240 {lab=early_observer.net4}
N 2000 240 2040 240 {lab=early_observer.net4}
N 2060 590 2060 770 {lab=early_observer.net4}
N 2060 770 2320 770 {lab=early_observer.net4}
N 2040 240 2040 60 {lab=early_observer.net4}
N 2040 60 2320 60 {lab=early_observer.net4}
N 2360 590 2360 560 {lab=early_observer.net2}
N 2360 560 2560 560 {lab=early_observer.net2}
N 2360 560 2360 250 {lab=early_observer.net2}
N 2560 560 2560 590 {lab=early_observer.net2}
N 2560 590 2600 590 {lab=early_observer.net2}
N 2360 250 2560 250 {lab=early_observer.net2}
N 2360 250 2360 240 {lab=early_observer.net2}
N 2560 250 2560 240 {lab=early_observer.net2}
N 2560 240 2600 240 {lab=early_observer.net2}
N 2600 590 2600 770 {lab=early_observer.net2}
N 2600 770 2880 770 {lab=early_observer.net2}
N 2600 240 2600 60 {lab=early_observer.net2}
N 2600 60 2880 60 {lab=early_observer.net2}
N 1960 770 1950 770 {lab=early_observer.net0}
N 1950 770 1950 710 {lab=early_observer.net0}
N 1950 710 2360 710 {lab=early_observer.net0}
N 1950 710 1930 710 {lab=early_observer.net0}
N 2360 710 2360 650 {lab=early_observer.net0}
N 2360 710 2360 740 {lab=early_observer.net0}
N 1930 710 1930 170 {lab=early_observer.net0}
N 1930 170 2360 170 {lab=early_observer.net0}
N 1930 170 1930 60 {lab=early_observer.net0}
N 1930 60 1960 60 {lab=early_observer.net0}
N 2360 170 2360 90 {lab=early_observer.net0}
N 2360 170 2360 180 {lab=early_observer.net0}
N 1760 620 1750 620 {lab=selected_q}
N 1750 620 1750 450 {lab=selected_q}
N 1750 450 1750 210 {lab=selected_q}
N 1750 450 -60 450 {lab=selected_q}
N 1750 210 1760 210 {lab=selected_q}
N 3280 740 3280 450 {lab=early_q}
N 3280 450 3660 450 {lab=early_q}
N 3280 450 3280 90 {lab=early_q}
N 120 770 -60 770 {lab=ui_in_5}
N -60 770 -60 490 {lab=ui_in_5}
N -60 490 -70 490 {lab=ui_in_5}
N -70 490 -70 60 {lab=ui_in_5}
N -70 60 120 60 {lab=ui_in_5}
N 1800 740 1800 650 {lab=early_observer.net5}
N 2000 650 2000 740 {lab=early_observer.net6}
N 2560 650 2560 740 {lab=early_observer.net1}
N 1800 90 1800 180 {lab=early_observer.net7}
N 2000 180 2000 90 {lab=early_observer.net8}
N 2560 180 2560 90 {lab=early_observer.net1x}
C {devices/ipin.sym} -60 450 0 0 {name=p53 lab=selected_q}
C {devices/ipin.sym} -60 490 0 0 {name=p54 lab=ui_in_5}
C {devices/opin.sym} 3660 450 0 0 {name=p55 lab=early_q}
C {devices/opin.sym} 3660 490 0 0 {name=p56 lab=early_clk}
C {devices/lab_pin.sym} 480 770 0 0 {name=l57 lab=early_clk_b}
