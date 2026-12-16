* NEELSHIN V1 - LVS Reference Netlist for neelshin_dco_core (IHP SG13G2)
.SUBCKT neelshin_dco_core vdd_dco vss rf_dco_en tank_p tank_n vct
L_IND    tank_p vct tank_n vss inductor3 w=8u s=2.496u d=127.744u nr_r=4
M_n1     tank_p tank_n tail_n  vss     sg13_lv_nmos w=34u l=0.13u
M_n2     tank_n tank_p tail_n  vss     sg13_lv_nmos w=34u l=0.13u
M_p1     tank_p tank_n vdd_dco vdd_dco sg13_lv_pmos w=68u l=0.13u
M_p2     tank_n tank_p vdd_dco vdd_dco sg13_lv_pmos w=68u l=0.13u
M_tail   tail_n vbias_n vss    vss     sg13_lv_nmos w=64u l=0.26u
M_inv_p  dco_en_b rf_dco_en vdd_dco vdd_dco sg13_lv_pmos w=2u l=0.13u
M_inv_n  dco_en_b rf_dco_en vss     vss     sg13_lv_nmos w=1u l=0.13u
M_mir_e  vbias_n  dco_en_b  vss     vss     sg13_lv_nmos w=4u l=0.13u
M_mir_p  vbias_t  dco_en_b  vdd_dco vdd_dco sg13_lv_pmos w=8u l=0.13u
R_bias   vbias_t  vbias_n   vss     rppd w=1u l=7.5u ps=0u b=0 m=1
M_mir_n  vbias_n  vbias_n   vss     vss     sg13_lv_nmos w=4u l=0.26u
C_fix_a  tank_p tank_n cap_cmim w=13.4u l=13.4u m=1
C_fix_b  tank_n tank_p cap_cmim w=13.4u l=13.4u m=1
C_tail   tail_n vss    cap_cmim w=44u   l=44u   m=1
C_ct     vct    vss    cap_cmim w=36u   l=36u   m=1
.ENDS neelshin_dco_core
