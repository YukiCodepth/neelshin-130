* NEELSHIN V1 - LVS Reference Netlist for neelshin_dco_var_banks (IHP SG13G2)
.SUBCKT neelshin_var_cell tp tn ctrl vdd vss wv=0.45u lv=0.22u
M_ip ctrl_b ctrl vdd vdd sg13_lv_pmos w=0.8u l=0.13u
M_in ctrl_b ctrl vss vss sg13_lv_nmos w=0.4u l=0.13u
M_vp ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
.ENDS neelshin_var_cell

.SUBCKT neelshin_var_cell_2seg tp tn ctrl vdd vss wv=6.4u lv=0.13u
M_ip  ctrl_b ctrl vdd vdd sg13_lv_pmos w=0.8u l=0.13u
M_in  ctrl_b ctrl vss vss sg13_lv_nmos w=0.4u l=0.13u
M_vp0 ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn0 ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vp1 ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn1 ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
.ENDS neelshin_var_cell_2seg

.SUBCKT neelshin_var_cell_4seg tp tn ctrl vdd vss wv=6.4u lv=0.13u
M_ip  ctrl_b ctrl vdd vdd sg13_lv_pmos w=0.8u l=0.13u
M_in  ctrl_b ctrl vss vss sg13_lv_nmos w=0.4u l=0.13u
M_vp0 ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn0 ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vp1 ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn1 ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vp2 ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn2 ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vp3 ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
M_vn3 ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv}
.ENDS neelshin_var_cell_4seg

.SUBCKT neelshin_dco_var_banks TANK_P TANK_N VCT VDD_DCO VSS
+ ACQ0 ACQ1 ACQ2 ACQ3 ACQ4 ACQ5
+ TRK0 TRK1 TRK2 TRK3 TRK4 TRK5 TRK6 TRK7 DCO_DITH
* 6-Bit ACQ Bank (wv=0.45u * mv, lv=0.22u)
X_ACQ0 TANK_P TANK_N ACQ0 VDD_DCO VSS neelshin_var_cell wv=0.45u  lv=0.22u
X_ACQ1 TANK_P TANK_N ACQ1 VDD_DCO VSS neelshin_var_cell wv=0.90u  lv=0.22u
X_ACQ2 TANK_P TANK_N ACQ2 VDD_DCO VSS neelshin_var_cell wv=1.80u  lv=0.22u
X_ACQ3 TANK_P TANK_N ACQ3 VDD_DCO VSS neelshin_var_cell wv=3.60u  lv=0.22u
X_ACQ4 TANK_P TANK_N ACQ4 VDD_DCO VSS neelshin_var_cell wv=7.20u  lv=0.22u
X_ACQ5 TANK_P TANK_N ACQ5 VDD_DCO VSS neelshin_var_cell wv=14.40u lv=0.22u

* Series-MIM + RPPD Attenuation Network
C_trk_p TANK_P trk_p cap_cmim w=6.5u l=6.5u m=1
C_trk_n TANK_N trk_n cap_cmim w=6.5u l=6.5u m=1
R_trk_p trk_p VCT VSS rppd w=0.5u l=40u ps=0u b=0 m=1
R_trk_n trk_n VCT VSS rppd w=0.5u l=40u ps=0u b=0 m=1

* 1-Bit DITH + 8-Bit TRK Bank (wv=0.20u * mv, lv=0.13u)
X_TRKD trk_p trk_n DCO_DITH VDD_DCO VSS neelshin_var_cell wv=0.20u lv=0.13u
X_TRK0 trk_p trk_n TRK0     VDD_DCO VSS neelshin_var_cell wv=0.20u lv=0.13u
X_TRK1 trk_p trk_n TRK1     VDD_DCO VSS neelshin_var_cell wv=0.40u lv=0.13u
X_TRK2 trk_p trk_n TRK2     VDD_DCO VSS neelshin_var_cell wv=0.80u lv=0.13u
X_TRK3 trk_p trk_n TRK3     VDD_DCO VSS neelshin_var_cell wv=1.60u lv=0.13u
X_TRK4 trk_p trk_n TRK4     VDD_DCO VSS neelshin_var_cell wv=3.20u lv=0.13u
X_TRK5 trk_p trk_n TRK5     VDD_DCO VSS neelshin_var_cell wv=6.40u lv=0.13u
X_TRK6 trk_p trk_n TRK6     VDD_DCO VSS neelshin_var_cell_2seg wv=6.40u lv=0.13u
X_TRK7 trk_p trk_n TRK7     VDD_DCO VSS neelshin_var_cell_4seg wv=6.40u lv=0.13u
.ENDS neelshin_dco_var_banks
