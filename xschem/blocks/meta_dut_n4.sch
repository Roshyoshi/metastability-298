v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {meta_dut_n4: N4: the circuit of N1 and an inverter for qb, all supplied from VUA (the analog pin ua[0], 1.2 to 3.3 V)   (flow box: Bank)} 0 -170 0 0 0.4 0.4 {}
T {Press e on a cell to see its transistors; Ctrl+e returns here.} 0 -140 0 0 0.25 0.25 {}
T {master door} 270 -20 0 0 0.25 0.25 {}
T {master latch (measured)} 500 -20 0 0 0.25 0.25 {}
T {slave door} 730 -20 0 0 0.25 0.25 {}
T {slave latch} 960 -20 0 0 0.25 0.25 {}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__inv_2_on_ua.sym} 200 330 0 0 {name=xu_cki}
C {devices/lab_pin.sym} 150 320 0 0 {name=l1 lab=clk}
C {devices/lab_pin.sym} 150 340 0 0 {name=l2 lab=VUA}
C {devices/lab_pin.sym} 250 320 0 1 {name=l3 lab=clkn}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_2_on_ua.sym} 330 60 0 0 {name=xu_mg1}
C {devices/lab_pin.sym} 280 40 0 0 {name=l4 lab=d}
C {devices/lab_pin.sym} 280 60 0 0 {name=l5 lab=clkn}
C {devices/lab_pin.sym} 280 80 0 0 {name=l6 lab=VUA}
C {devices/lab_pin.sym} 380 40 0 1 {name=l7 lab=g1}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_2_on_ua.sym} 330 210 0 0 {name=xu_mg2}
C {devices/lab_pin.sym} 280 190 0 0 {name=l8 lab=g1}
C {devices/lab_pin.sym} 280 210 0 0 {name=l9 lab=clkn}
C {devices/lab_pin.sym} 280 230 0 0 {name=l10 lab=VUA}
C {devices/lab_pin.sym} 380 190 0 1 {name=l11 lab=g2}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_4_on_ua.sym} 560 60 0 0 {name=xu_mfw}
C {devices/lab_pin.sym} 510 40 0 0 {name=l12 lab=g1}
C {devices/lab_pin.sym} 510 60 0 0 {name=l13 lab=mqb}
C {devices/lab_pin.sym} 510 80 0 0 {name=l14 lab=VUA}
C {devices/lab_pin.sym} 610 40 0 1 {name=l15 lab=mq}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_4_on_ua.sym} 560 210 0 0 {name=xu_mkp}
C {devices/lab_pin.sym} 510 190 0 0 {name=l16 lab=g2}
C {devices/lab_pin.sym} 510 210 0 0 {name=l17 lab=mq}
C {devices/lab_pin.sym} 510 230 0 0 {name=l18 lab=VUA}
C {devices/lab_pin.sym} 610 190 0 1 {name=l19 lab=mqb}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_2_on_ua.sym} 790 60 0 0 {name=xu_sg1}
C {devices/lab_pin.sym} 740 40 0 0 {name=l20 lab=mq}
C {devices/lab_pin.sym} 740 60 0 0 {name=l21 lab=clk}
C {devices/lab_pin.sym} 740 80 0 0 {name=l22 lab=VUA}
C {devices/lab_pin.sym} 840 40 0 1 {name=l23 lab=s1}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_2_on_ua.sym} 790 210 0 0 {name=xu_sg2}
C {devices/lab_pin.sym} 740 190 0 0 {name=l24 lab=s1}
C {devices/lab_pin.sym} 740 210 0 0 {name=l25 lab=clk}
C {devices/lab_pin.sym} 740 230 0 0 {name=l26 lab=VUA}
C {devices/lab_pin.sym} 840 190 0 1 {name=l27 lab=s2}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_2_on_ua.sym} 1020 60 0 0 {name=xu_sfw}
C {devices/lab_pin.sym} 970 40 0 0 {name=l28 lab=sqb}
C {devices/lab_pin.sym} 970 60 0 0 {name=l29 lab=s1}
C {devices/lab_pin.sym} 970 80 0 0 {name=l30 lab=VUA}
C {devices/lab_pin.sym} 1070 40 0 1 {name=l31 lab=q}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__nand2_2_on_ua.sym} 1020 210 0 0 {name=xu_skp}
C {devices/lab_pin.sym} 970 190 0 0 {name=l32 lab=q}
C {devices/lab_pin.sym} 970 210 0 0 {name=l33 lab=s2}
C {devices/lab_pin.sym} 970 230 0 0 {name=l34 lab=VUA}
C {devices/lab_pin.sym} 1070 190 0 1 {name=l35 lab=sqb}
C {@@ROOT@@/cells_tx/gf180mcu_as_sc_mcu7t3v3__inv_2_on_ua.sym} 1250 60 0 0 {name=xu_qbi}
C {devices/lab_pin.sym} 1200 50 0 0 {name=l36 lab=q}
C {devices/lab_pin.sym} 1200 70 0 0 {name=l37 lab=VUA}
C {devices/lab_pin.sym} 1300 50 0 1 {name=l38 lab=qb}
T {pre-layout wiring estimate (removed for LVS; extraction replaces it)} 500 330 0 0 0.22 0.22 {}
C {devices/capa.sym} 540 420 0 0 {name=Cmq value=0.25f m=1}
C {devices/lab_pin.sym} 540 390 0 0 {name=l39 lab=mq}
C {devices/lab_pin.sym} 540 450 0 0 {name=l40 lab=0}
C {devices/capa.sym} 650 420 0 0 {name=Cmqb value=0.25f m=1}
C {devices/lab_pin.sym} 650 390 0 0 {name=l41 lab=mqb}
C {devices/lab_pin.sym} 650 450 0 0 {name=l42 lab=0}
C {devices/capa.sym} 760 420 0 0 {name=Cmut value=0.05f m=1}
C {devices/lab_pin.sym} 760 390 0 0 {name=l43 lab=mq}
C {devices/lab_pin.sym} 760 450 0 0 {name=l44 lab=mqb}
C {devices/ipin.sym} 60 0 0 0 {name=p45 lab=d}
C {devices/ipin.sym} 60 40 0 0 {name=p46 lab=clk}
C {devices/ipin.sym} 60 80 0 0 {name=p47 lab=VUA}
C {devices/opin.sym} 1510 0 0 0 {name=p48 lab=q}
C {devices/opin.sym} 1510 40 0 0 {name=p49 lab=qb}
