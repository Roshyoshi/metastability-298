v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {meta_ls: Level shifter of N4: q and qb (swing 0 to ua[0]) to out (0 to 3.3 V); input NMOS 2 x 1 um, cross-coupled PMOS 0.3 um, output inverter; 3.3 V transistors, L = 0.28 um   (flow box: Bank)} 0 -170 0 0 0.4 0.4 {}
T {Press e on a cell to see its transistors; Ctrl+e returns here.} 0 -140 0 0 0.25 0.25 {}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_03v3.sym} 240 160 0 0 {name=mn1_0 L=0.28u W=1u nf=1 m=1 ad=5e-13 as=5e-13 pd=3e-06 ps=3e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 260 130 0 1 {name=l1 lab=xa}
C {devices/lab_pin.sym} 220 160 0 0 {name=l2 lab=q}
C {devices/lab_pin.sym} 260 190 0 1 {name=l3 lab=0}
C {devices/lab_pin.sym} 260 160 0 1 {name=l4 lab=0}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_03v3.sym} 400 160 0 0 {name=mn1_1 L=0.28u W=1u nf=1 m=1 ad=5e-13 as=5e-13 pd=3e-06 ps=3e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 420 130 0 1 {name=l5 lab=xa}
C {devices/lab_pin.sym} 380 160 0 0 {name=l6 lab=q}
C {devices/lab_pin.sym} 420 190 0 1 {name=l7 lab=0}
C {devices/lab_pin.sym} 420 160 0 1 {name=l8 lab=0}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_03v3.sym} 720 160 0 0 {name=mn2_0 L=0.28u W=1u nf=1 m=1 ad=5e-13 as=5e-13 pd=3e-06 ps=3e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 740 130 0 1 {name=l9 lab=xb}
C {devices/lab_pin.sym} 700 160 0 0 {name=l10 lab=qb}
C {devices/lab_pin.sym} 740 190 0 1 {name=l11 lab=0}
C {devices/lab_pin.sym} 740 160 0 1 {name=l12 lab=0}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_03v3.sym} 880 160 0 0 {name=mn2_1 L=0.28u W=1u nf=1 m=1 ad=5e-13 as=5e-13 pd=3e-06 ps=3e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 900 130 0 1 {name=l13 lab=xb}
C {devices/lab_pin.sym} 860 160 0 0 {name=l14 lab=qb}
C {devices/lab_pin.sym} 900 190 0 1 {name=l15 lab=0}
C {devices/lab_pin.sym} 900 160 0 1 {name=l16 lab=0}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_03v3.sym} 320 -20 0 0 {name=mp1_0 L=0.28u W=0.3u nf=1 m=1 ad=1.5e-13 as=1.5e-13 pd=1.6e-06 ps=1.6e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 340 -50 0 1 {name=l17 lab=VDD}
C {devices/lab_pin.sym} 300 -20 0 0 {name=l18 lab=xb}
C {devices/lab_pin.sym} 340 10 0 1 {name=l19 lab=xa}
C {devices/lab_pin.sym} 340 -20 0 1 {name=l20 lab=VDD}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_03v3.sym} 800 -20 0 0 {name=mp2_0 L=0.28u W=0.3u nf=1 m=1 ad=1.5e-13 as=1.5e-13 pd=1.6e-06 ps=1.6e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 820 -50 0 1 {name=l21 lab=VDD}
C {devices/lab_pin.sym} 780 -20 0 0 {name=l22 lab=xa}
C {devices/lab_pin.sym} 820 10 0 1 {name=l23 lab=xb}
C {devices/lab_pin.sym} 820 -20 0 1 {name=l24 lab=VDD}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_03v3.sym} 1160 160 0 0 {name=mno_0 L=0.28u W=1u nf=1 m=1 ad=5e-13 as=5e-13 pd=3e-06 ps=3e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 1180 130 0 1 {name=l25 lab=out}
C {devices/lab_pin.sym} 1140 160 0 0 {name=l26 lab=xa}
C {devices/lab_pin.sym} 1180 190 0 1 {name=l27 lab=0}
C {devices/lab_pin.sym} 1180 160 0 1 {name=l28 lab=0}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_03v3.sym} 1160 -20 0 0 {name=mpo_0 L=0.28u W=1.38u nf=1 m=1 ad=6.9e-13 as=6.9e-13 pd=3.76e-06 ps=3.76e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_03v3 spiceprefix=X}
C {devices/lab_pin.sym} 1180 -50 0 1 {name=l29 lab=VDD}
C {devices/lab_pin.sym} 1140 -20 0 0 {name=l30 lab=xa}
C {devices/lab_pin.sym} 1180 10 0 1 {name=l31 lab=out}
C {devices/lab_pin.sym} 1180 -20 0 1 {name=l32 lab=VDD}
C {devices/ipin.sym} 60 0 0 0 {name=p33 lab=q}
C {devices/ipin.sym} 60 40 0 0 {name=p34 lab=qb}
C {devices/opin.sym} 1420 0 0 0 {name=p35 lab=out}
