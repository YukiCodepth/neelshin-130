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
