v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {gf180mcu_as_sc_mcu7t3v3__fillcap_16_on_ua: decoupling capacitor between the rails (an NMOS and a PMOS capacitor, each gate held by the other)   (2 transistors, gf180mcu_as_sc_mcu7t3v3 fillcap_16, supplied from the port VUA (ua[0]); nfet_03v3 / pfet_03v3, W and L in um)} 0 -140 0 0 0.4 0.4 {}
T {PMOS hang from VDD at the top, NMOS stand on ground at the bottom; stages run left to right in signal order. Crossing wires are not connected; a join has a dot.} 0 -110 0 0 0.25 0.25 {}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/nfet_03v3.sym} 140 470 0 0 {name=M_M0 L=7.75u W=0.99u nf=1 m=1 ad=4.356e-13 as=4.851e-13 pd=2.86e-06 ps=2.96e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=nfet_03v3 spiceprefix=X}
C {/usr/local/share/pdk/gf180mcuD/libs.tech/xschem/symbols/pfet_03v3.sym} 500 60 0 0 {name=M_M1 L=7.75u W=1.09u nf=1 m=1 ad=4.796e-13 as=5.341e-13 pd=3.06e-06 ps=3.16e-06 nrd=0 nrs=0 sa=0 sb=0 sd=0 model=pfet_03v3 spiceprefix=X}
N 160 500 160 520 {lab=0}
C {devices/gnd.sym} 160 520 0 0 {name=s1 lab=0}
N 160 470 190 470 {lab=0}
C {devices/gnd.sym} 190 470 0 0 {name=s2 lab=0}
N 520 30 520 10 {lab=VUA}
C {devices/lab_pin.sym} 520 10 0 0 {name=l3 lab=VUA}
N 520 60 550 60 {lab=VUA}
C {devices/lab_pin.sym} 550 60 0 0 {name=l4 lab=VUA}
N 120 470 110 470 {lab=a_28_498#}
N 110 470 110 430 {lab=a_28_498#}
N 110 430 520 430 {lab=a_28_498#}
N 520 430 520 90 {lab=a_28_498#}
N 160 440 160 60 {lab=a_126_406#}
N 160 60 480 60 {lab=a_126_406#}
T {VUA: supply of this cell, from the analog pin ua[0]} -40 -190 0 0 0.25 0.25 {}
C {devices/ipin.sym} 0 -220 0 0 {name=p5 lab=VUA}
