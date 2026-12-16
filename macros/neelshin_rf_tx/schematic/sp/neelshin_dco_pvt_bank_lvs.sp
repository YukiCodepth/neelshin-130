* NEELSHIN V1 - LVS Reference Netlist for neelshin_dco_pvt_bank (IHP SG13G2)
.SUBCKT neelshin_swcap_bit tp tn ctrl vdd vss wsw=4.0u mcap=1
M_ip ctrl_b ctrl vdd vdd sg13_lv_pmos w=1.0u l=0.13u
M_in ctrl_b ctrl vss vss sg13_lv_nmos w=0.5u l=0.13u
C_p  tp mid_p cap_cmim w=3.6u l=3.6u m={mcap}
C_n  tn mid_n cap_cmim w=3.6u l=3.6u m={mcap}
M_sw mid_p ctrl_b mid_n vss sg13_lv_nmos w={wsw} l=0.13u
M_bp mid_p ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u
M_bn mid_n ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u
R_p  mid_p vss vss rppd w=0.5u l=30u ps=0u b=0 m=1
R_n  mid_n vss vss rppd w=0.5u l=30u ps=0u b=0 m=1
.ENDS neelshin_swcap_bit

.SUBCKT neelshin_swcap_bit_2seg tp tn ctrl vdd vss wsw=64.0u mcap=32
M_ip  ctrl_b ctrl vdd vdd sg13_lv_pmos w=1.0u l=0.13u
M_in  ctrl_b ctrl vss vss sg13_lv_nmos w=0.5u l=0.13u
C_p   tp mid_p cap_cmim w=3.6u l=3.6u m={mcap}
C_n   tn mid_n cap_cmim w=3.6u l=3.6u m={mcap}
M_sw0 mid_p ctrl_b mid_n vss sg13_lv_nmos w={wsw} l=0.13u
M_sw1 mid_p ctrl_b mid_n vss sg13_lv_nmos w={wsw} l=0.13u
M_bp  mid_p ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u
M_bn  mid_n ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u
R_p   mid_p vss vss rppd w=0.5u l=30u ps=0u b=0 m=1
R_n   mid_n vss vss rppd w=0.5u l=30u ps=0u b=0 m=1
.ENDS neelshin_swcap_bit_2seg

.SUBCKT neelshin_dco_pvt_bank TANK_P TANK_N VDD_DCO VSS PVT0 PVT1 PVT2 PVT3 PVT4 PVT5
X_PVT0 TANK_P TANK_N PVT0 VDD_DCO VSS neelshin_swcap_bit wsw=4.0u  mcap=1
X_PVT1 TANK_P TANK_N PVT1 VDD_DCO VSS neelshin_swcap_bit wsw=8.0u  mcap=2
X_PVT2 TANK_P TANK_N PVT2 VDD_DCO VSS neelshin_swcap_bit wsw=16.0u mcap=4
X_PVT3 TANK_P TANK_N PVT3 VDD_DCO VSS neelshin_swcap_bit wsw=32.0u mcap=8
X_PVT4 TANK_P TANK_N PVT4 VDD_DCO VSS neelshin_swcap_bit wsw=64.0u mcap=16
X_PVT5 TANK_P TANK_N PVT5 VDD_DCO VSS neelshin_swcap_bit_2seg wsw=64.0u mcap=32
.ENDS neelshin_dco_pvt_bank
