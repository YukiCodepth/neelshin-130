* NEELSHIN V1 - Complete Top-Level LVS Reference Netlist for neelshin_rf_tx_top (IHP SG13G2)

* --- Included from schematic/sp/neelshin_dco_core_lvs.sp ---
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

* --- Included from schematic/sp/neelshin_prescaler_div4_lvs.sp ---
* NEELSHIN V1 - LVS Reference Netlist for neelshin_prescaler_div4 (IHP SG13G2)
.SUBCKT neelshin_tspc_div2_2x clk out vdd vss
M_p1 p1_m q    vdd  vdd sg13_lv_pmos w=3.2u l=0.13u
M_p2 x    clk  p1_m vdd sg13_lv_pmos w=3.2u l=0.13u
M_n1 x    q    vss  vss sg13_lv_nmos w=1.6u l=0.13u
M_p3 y    clk  vdd  vdd sg13_lv_pmos w=3.2u l=0.13u
M_n2 y    clk  n2_m vss sg13_lv_nmos w=2.4u l=0.13u
M_n3 n2_m x    vss  vss sg13_lv_nmos w=2.4u l=0.13u
M_p4 q    y    vdd  vdd sg13_lv_pmos w=3.2u l=0.13u
M_n4 q    clk  n3_m vss sg13_lv_nmos w=2.4u l=0.13u
M_n5 n3_m y    vss  vss sg13_lv_nmos w=2.4u l=0.13u
M_bp out  q    vdd  vdd sg13_lv_pmos w=4.8u l=0.13u
M_bn out  q    vss  vss sg13_lv_nmos w=2.4u l=0.13u
.ENDS neelshin_tspc_div2_2x

.SUBCKT neelshin_tspc_div2 clk out vdd vss
M_p1 p1_m q    vdd  vdd sg13_lv_pmos w=1.6u l=0.13u
M_p2 x    clk  p1_m vdd sg13_lv_pmos w=1.6u l=0.13u
M_n1 x    q    vss  vss sg13_lv_nmos w=0.8u l=0.13u
M_p3 y    clk  vdd  vdd sg13_lv_pmos w=1.6u l=0.13u
M_n2 y    clk  n2_m vss sg13_lv_nmos w=1.2u l=0.13u
M_n3 n2_m x    vss  vss sg13_lv_nmos w=1.2u l=0.13u
M_p4 q    y    vdd  vdd sg13_lv_pmos w=1.6u l=0.13u
M_n4 q    clk  n3_m vss sg13_lv_nmos w=1.2u l=0.13u
M_n5 n3_m y    vss  vss sg13_lv_nmos w=1.2u l=0.13u
M_bp out  q    vdd  vdd sg13_lv_pmos w=2.4u l=0.13u
M_bn out  q    vss  vss sg13_lv_nmos w=1.2u l=0.13u
.ENDS neelshin_tspc_div2

.SUBCKT neelshin_prescaler_div4 CLK_IN CLK_DIV4 VDD_DCO VSS
X_DIV2A CLK_IN   clk_div2 VDD_DCO VSS neelshin_tspc_div2_2x
X_DIV2B clk_div2 CLK_DIV4 VDD_DCO VSS neelshin_tspc_div2
.ENDS neelshin_prescaler_div4

* --- Included from schematic/sp/neelshin_classd_pa_lvs.sp ---
* NEELSHIN V1 - LVS Reference Netlist for neelshin_classd_pa (IHP SG13G2)
.SUBCKT neelshin_inv in out vdd vss wn=0.5u wp=1.0u
M_p out in vdd vdd sg13_lv_pmos w={wp} l=0.13u
M_n out in vss vss sg13_lv_nmos w={wn} l=0.13u
.ENDS neelshin_inv

.SUBCKT neelshin_tristate_drv in out en en_b vdd vss wn=6.0u wp=12.0u
M_nap1 na_o in   vdd  vdd sg13_lv_pmos w=2.0u l=0.13u
M_nap2 na_o en   vdd  vdd sg13_lv_pmos w=2.0u l=0.13u
M_nan1 na_o in   na_m vss sg13_lv_nmos w=2.0u l=0.13u
M_nan2 na_m en   vss  vss sg13_lv_nmos w=2.0u l=0.13u
M_nip  gn   na_o vdd  vdd sg13_lv_pmos w=4.0u l=0.13u
M_nin  gn   na_o vss  vss sg13_lv_nmos w=2.0u l=0.13u
M_nop1 no_m in   vdd  vdd sg13_lv_pmos w=4.0u l=0.13u
M_nop2 no_o en_b no_m vdd sg13_lv_pmos w=4.0u l=0.13u
M_non1 no_o in   vss  vss sg13_lv_nmos w=1.0u l=0.13u
M_non2 no_o en_b vss  vss sg13_lv_nmos w=1.0u l=0.13u
M_pip  gp   no_o vdd  vdd sg13_lv_pmos w=4.0u l=0.13u
M_pin  gp   no_o vss  vss sg13_lv_nmos w=2.0u l=0.13u
M_outp out  gp   vdd  vdd sg13_lv_pmos w={wp} l=0.13u
M_outn out  gn   vss  vss sg13_lv_nmos w={wn} l=0.13u
.ENDS neelshin_tristate_drv

.SUBCKT neelshin_classd_pa TANK_P TANK_N B_OUT_P RF_PA_EN PA_PWR0 PA_PWR1 PA_OUT_P PA_OUT_N VDD_PA VSS
* 2-Stage AC-Coupled Isolation Buffer
C_ac_p TANK_P b_in_p cap_cmim w=9u l=9u m=1
C_ac_n TANK_N b_in_n cap_cmim w=9u l=9u m=1
R_fb_p b_in_p b_s1_p VSS rppd w=0.5u l=40u ps=0u b=0 m=1
R_fb_n b_in_n b_s1_n VSS rppd w=0.5u l=40u ps=0u b=0 m=1
M_bp1  b_s1_p  b_in_p VDD_PA VDD_PA sg13_lv_pmos w=16u l=0.13u
M_bn1  b_s1_p  b_in_p VSS    VSS    sg13_lv_nmos w=8u  l=0.13u
M_bp2  b_s1_n  b_in_n VDD_PA VDD_PA sg13_lv_pmos w=16u l=0.13u
M_bn2  b_s1_n  b_in_n VSS    VSS    sg13_lv_nmos w=8u  l=0.13u
M_bp3  B_OUT_P b_s1_p VDD_PA VDD_PA sg13_lv_pmos w=24u l=0.13u
M_bn3  B_OUT_P b_s1_p VSS    VSS    sg13_lv_nmos w=12u l=0.13u
M_bp4  b_out_n b_s1_n VDD_PA VDD_PA sg13_lv_pmos w=24u l=0.13u
M_bn4  b_out_n b_s1_n VSS    VSS    sg13_lv_nmos w=12u l=0.13u

* 2-Bit Enable Decode
X_PE0  RF_PA_EN en0_b VDD_PA VSS neelshin_inv wn=0.5u wp=1.0u
M_na1p1 en1_b RF_PA_EN VDD_PA VDD_PA sg13_lv_pmos w=1u l=0.13u
M_na1p2 en1_b PA_PWR0  VDD_PA VDD_PA sg13_lv_pmos w=1u l=0.13u
M_na1n1 en1_b RF_PA_EN n1_m   VSS    sg13_lv_nmos w=1u l=0.13u
M_na1n2 n1_m  PA_PWR0  VSS    VSS    sg13_lv_nmos w=1u l=0.13u
X_IE1   en1_b en1      VDD_PA VSS    neelshin_inv wn=0.5u wp=1.0u
M_na2p1 en2_b RF_PA_EN VDD_PA VDD_PA sg13_lv_pmos w=1u l=0.13u
M_na2p2 en2_b PA_PWR1  VDD_PA VDD_PA sg13_lv_pmos w=1u l=0.13u
M_na2n1 en2_b RF_PA_EN n2_m   VSS    sg13_lv_nmos w=1u l=0.13u
M_na2n2 n2_m  PA_PWR1  VSS    VSS    sg13_lv_nmos w=1u l=0.13u
X_IE2   en2_b en2      VDD_PA VSS    neelshin_inv wn=0.5u wp=1.0u

* 3-Slice Differential Class-D PA
X_S0_P B_OUT_P PA_OUT_P RF_PA_EN en0_b VDD_PA VSS neelshin_tristate_drv wn=3.5u wp=7.0u
X_S0_N b_out_n PA_OUT_N RF_PA_EN en0_b VDD_PA VSS neelshin_tristate_drv wn=3.5u wp=7.0u
X_S1_P B_OUT_P PA_OUT_P en1      en1_b VDD_PA VSS neelshin_tristate_drv wn=4.5u wp=9.0u
X_S1_N b_out_n PA_OUT_N en1      en1_b VDD_PA VSS neelshin_tristate_drv wn=4.5u wp=9.0u
X_S2_P B_OUT_P PA_OUT_P en2      en2_b VDD_PA VSS neelshin_tristate_drv wn=9.0u wp=18.0u
X_S2_N b_out_n PA_OUT_N en2      en2_b VDD_PA VSS neelshin_tristate_drv wn=9.0u wp=18.0u
.ENDS neelshin_classd_pa

* --- Included from schematic/sp/neelshin_dco_var_banks_lvs.sp ---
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

* --- Included from schematic/sp/neelshin_dco_pvt_bank_lvs.sp ---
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

.SUBCKT neelshin_rf_tx_top
+ VDD_DCO VDD_PA VSS
+ RF_DCO_EN RF_PA_EN PA_PWR0 PA_PWR1
+ PVT0 PVT1 PVT2 PVT3 PVT4 PVT5
+ ACQ0 ACQ1 ACQ2 ACQ3 ACQ4 ACQ5
+ TRK0 TRK1 TRK2 TRK3 TRK4 TRK5 TRK6 TRK7 DCO_DITH
+ TANK_P TANK_N CLK_DIV4 PA_OUT_P PA_OUT_N

X_DCO  VDD_DCO VSS RF_DCO_EN TANK_P TANK_N vct neelshin_dco_core
X_PVT  TANK_P TANK_N VDD_DCO VSS PVT0 PVT1 PVT2 PVT3 PVT4 PVT5 neelshin_dco_pvt_bank
X_VAR  TANK_P TANK_N vct VDD_DCO VSS ACQ0 ACQ1 ACQ2 ACQ3 ACQ4 ACQ5 TRK0 TRK1 TRK2 TRK3 TRK4 TRK5 TRK6 TRK7 DCO_DITH neelshin_dco_var_banks
X_PA   TANK_P TANK_N b_out_p RF_PA_EN PA_PWR0 PA_PWR1 PA_OUT_P PA_OUT_N VDD_PA VSS neelshin_classd_pa
X_DIV4 b_out_p CLK_DIV4 VDD_DCO VSS neelshin_prescaler_div4
.ENDS neelshin_rf_tx_top
