v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {bank_duts: Bank: flip-flops under test N1 (3.3 V NAND), N2 (3.3 V jamb latch j3a), N3 (copy of DUT3), N4 (N1 supplied from ua[0]) and its level shifter   (flow box: Bank)} 0 -170 0 0 0.4 0.4 {}
T {Press e on a cell to see its transistors; Ctrl+e returns here.} 0 -140 0 0 0.25 0.25 {}
C {@@ROOT@@/blocks/meta_dut_n3ffb.sym} 300 0 0 0 {name=xbank_n1}
C {devices/lab_pin.sym} 250 -10 0 0 {name=l1 lab=bank_data}
C {devices/lab_pin.sym} 250 10 0 0 {name=l2 lab=bank_cap}
C {devices/lab_pin.sym} 350 -10 0 1 {name=l3 lab=bank_q_0}
C {@@ROOT@@/blocks/meta_dut_j3a.sym} 300 130 0 0 {name=xbank_n2}
C {devices/lab_pin.sym} 250 120 0 0 {name=l4 lab=bank_data}
C {devices/lab_pin.sym} 250 140 0 0 {name=l5 lab=bank_cap}
C {devices/lab_pin.sym} 350 120 0 1 {name=l6 lab=bank_q_1}
C {@@ROOT@@/blocks/meta_dut_keeper.sym} 300 260 0 0 {name=xbank_n3}
C {devices/lab_pin.sym} 250 250 0 0 {name=l7 lab=bank_data}
C {devices/lab_pin.sym} 250 270 0 0 {name=l8 lab=bank_cap}
C {devices/lab_pin.sym} 350 250 0 1 {name=l9 lab=bank_q_2}
C {@@ROOT@@/blocks/meta_dut_n4.sym} 300 400 0 0 {name=xbank_n4}
C {devices/lab_pin.sym} 250 380 0 0 {name=l10 lab=bank_data}
C {devices/lab_pin.sym} 250 400 0 0 {name=l11 lab=bank_cap}
C {devices/lab_pin.sym} 250 420 0 0 {name=l12 lab=ua_0}
C {devices/lab_pin.sym} 350 380 0 1 {name=l13 lab=bank_n4_q}
C {devices/lab_pin.sym} 350 400 0 1 {name=l14 lab=bank_n4_qb}
C {@@ROOT@@/blocks/meta_ls.sym} 700 400 0 0 {name=xbank_ls}
C {devices/lab_pin.sym} 650 390 0 0 {name=l15 lab=bank_n4_q}
C {devices/lab_pin.sym} 650 410 0 0 {name=l16 lab=bank_n4_qb}
C {devices/lab_pin.sym} 750 390 0 1 {name=l17 lab=bank_q_3}
C {devices/ipin.sym} 60 0 0 0 {name=p18 lab=bank_cap}
C {devices/ipin.sym} 60 40 0 0 {name=p19 lab=bank_data}
C {devices/ipin.sym} 60 80 0 0 {name=p20 lab=ua_0}
C {devices/opin.sym} 960 0 0 0 {name=p21 lab=bank_q_0}
C {devices/opin.sym} 960 40 0 0 {name=p22 lab=bank_q_1}
C {devices/opin.sym} 960 80 0 0 {name=p23 lab=bank_q_2}
C {devices/opin.sym} 960 120 0 0 {name=p24 lab=bank_q_3}
