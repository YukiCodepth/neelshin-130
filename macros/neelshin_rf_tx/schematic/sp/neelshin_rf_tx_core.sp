* SPDX-FileCopyrightText: 2026 Aman Kumar
* NEELSHIN V1 - Complete 2.4 GHz RF TX Core:
*   - Complementary LC-DCO with 6b PVT (switched MIM) + 6b ACQ (PMOS varactor) + 8b TRK + 1b DITH (attenuated PMOS varactor)
*   - High-speed 2.4 GHz /4 TSPC Prescaler (f_osc / 4 ~ 610 MHz)
*   - 2-Stage Tapered Isolation Buffer + 2-bit Programmable Gate-Gated Class-D PA (-10 .. 0 dBm)
* Process: IHP SG13G2 130 nm (PSP103 LV CMOS + cap_cmim + rppd)

.subckt neelshin_inv in out vdd vss wn=0.5u wp=1.0u
XM_p out in vdd vdd sg13_lv_pmos w={wp} l=0.13u ng=1 m=1
XM_n out in vss vss sg13_lv_nmos w={wn} l=0.13u ng=1 m=1
.ends neelshin_inv

.subckt neelshin_swcap_cell tp tn ctrl_b vdd vss wcap=3.6u lcap=3.6u wsw=4.0u ngsw=2 mcap=1
XC_p tp mid_p cap_cmim w={wcap} l={lcap} m={mcap}
XC_n tn mid_n cap_cmim w={wcap} l={lcap} m={mcap}
XM_sw mid_p ctrl_b mid_n vss sg13_lv_nmos w={wsw} l=0.13u ng={ngsw} m=1
XM_bp mid_p ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u ng=1 m=1
XM_bn mid_n ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u ng=1 m=1
XR_p mid_p vss vss rppd w=0.5u l=30u m=1
XR_n mid_n vss vss rppd w=0.5u l=30u m=1
.ends neelshin_swcap_cell

.subckt neelshin_var_cell tp tn ctrl vdd vss wv=0.45u lv=0.22u mv=1
* Inversion-mode PMOS varactor in isolated N-well (B=VDD -> zero forward-bias risk)
* Polarity: ctrl=1 -> ctrl_b=0 -> deep depletion (LOW C -> HIGHER f_osc)
X_I ctrl ctrl_b vdd vss neelshin_inv wn=0.4u wp=0.8u
XM_vp ctrl_b tp ctrl_b vdd sg13_lv_pmos w={wv} l={lv} ng=1 m={mv}
XM_vn ctrl_b tn ctrl_b vdd sg13_lv_pmos w={wv} l={lv} ng=1 m={mv}
.ends neelshin_var_cell

.subckt neelshin_tspc_div2 clk out vdd vss
* 9-Transistor Yuan-Svensson True Single-Phase Clock /2 Prescaler (>4 GHz capable in 130 nm CMOS)
* Stage 1: Dynamic inverter (X = ~Q when clk=0)
XM_p1 p1_m q    vdd vdd sg13_lv_pmos w=1.6u l=0.13u ng=1 m=1
XM_p2 x    clk  p1_m vdd sg13_lv_pmos w=1.6u l=0.13u ng=1 m=1
XM_n1 x    q    vss vss sg13_lv_nmos w=0.8u l=0.13u ng=1 m=1
* Stage 2: Precharge/evaluate (Y precharges high when clk=0, evaluates ~X when clk=1)
XM_p3 y    clk  vdd vdd sg13_lv_pmos w=1.6u l=0.13u ng=1 m=1
XM_n2 y    clk  n2_m vss sg13_lv_nmos w=1.2u l=0.13u ng=1 m=1
XM_n3 n2_m x    vss vss sg13_lv_nmos w=1.2u l=0.13u ng=1 m=1
* Stage 3: Output latch (Q_next = ~Q on rising edge of clk)
XM_p4 q    y    vdd vdd sg13_lv_pmos w=1.6u l=0.13u ng=1 m=1
XM_n4 q    clk  n3_m vss sg13_lv_nmos w=1.2u l=0.13u ng=1 m=1
XM_n5 n3_m y    vss vss sg13_lv_nmos w=1.2u l=0.13u ng=1 m=1
* Static isolation buffer
XM_bp out  q    vdd vdd sg13_lv_pmos w=2.4u l=0.13u ng=1 m=1
XM_bn out  q    vss vss sg13_lv_nmos w=1.2u l=0.13u ng=1 m=1
.ends neelshin_tspc_div2

.subckt neelshin_tristate_drv in out en en_b vdd vss wn=6.0u wp=12.0u ngn=3 ngp=6
XM_nap1 na_o in vdd vdd sg13_lv_pmos w=2.0u l=0.13u ng=1 m=1
XM_nap2 na_o en vdd vdd sg13_lv_pmos w=2.0u l=0.13u ng=1 m=1
XM_nan1 na_o in na_m vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1
XM_nan2 na_m en vss  vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1
XM_nip  gn na_o vdd vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_nin  gn na_o vss vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1

XM_nop1 no_m in   vdd vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_nop2 no_o en_b no_m vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_non1 no_o in   vss vss sg13_lv_nmos w=1.0u l=0.13u ng=1 m=1
XM_non2 no_o en_b vss vss sg13_lv_nmos w=1.0u l=0.13u ng=1 m=1
XM_pip  gp no_o vdd vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_pin  gp no_o vss vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1

XM_out_p out gp vdd vdd sg13_lv_pmos w={wp} l=0.13u ng={ngp} m=1
XM_out_n out gn vss vss sg13_lv_nmos w={wn} l=0.13u ng={ngn} m=1
.ends neelshin_tristate_drv

.subckt neelshin_pa_slice in_p in_n out_p out_n en en_b vdd vss wn=6.0u wp=12.0u ngn=3 ngp=6
X_DRVP in_p out_p en en_b vdd vss neelshin_tristate_drv wn={wn} wp={wp} ngn={ngn} ngp={ngp}
X_DRVN in_n out_n en en_b vdd vss neelshin_tristate_drv wn={wn} wp={wp} ngn={ngn} ngp={ngp}
.ends neelshin_pa_slice

.subckt neelshin_rf_tx_core
+ vdd_dco vdd_pa vss
+ rf_dco_en rf_pa_en pa_pwr0 pa_pwr1
+ pvt0 pvt1 pvt2 pvt3 pvt4 pvt5
+ acq0 acq1 acq2 acq3 acq4 acq5
+ trk0 trk1 trk2 trk3 trk4 trk5 trk6 trk7 dco_dith
+ tank_p tank_n clk_div4 pa_out_p pa_out_n

* 1. Center-Tapped Differential TopMetal2 Octagonal Inductor (L_diff = 3.30 nH, Q_diff = 14 @ 2.44 GHz)
L_p   tank_p ind_p_i 1.0447n
R_sp  ind_p_i vct    1.744
L_n   vct    ind_n_i 1.0447n
R_sn  ind_n_i tank_n 1.744
K_ind L_p L_n 0.65
C_sub_p tank_p vss 153.8f
C_sub_n tank_n vss 153.8f
C_ct    vct    vss 2.0p

* 2. Complementary Cross-Coupled -gm Core + Gated Tail Source
XM_n1 tank_p tank_n tail_n  vss     sg13_lv_nmos w=34u l=0.13u ng=17 m=1
XM_n2 tank_n tank_p tail_n  vss     sg13_lv_nmos w=34u l=0.13u ng=17 m=1
XM_p1 tank_p tank_n vdd_dco vdd_dco sg13_lv_pmos w=68u l=0.13u ng=34 m=1
XM_p2 tank_n tank_p vdd_dco vdd_dco sg13_lv_pmos w=68u l=0.13u ng=34 m=1
XM_tail tail_n vbias_n vss vss sg13_lv_nmos w=64u l=0.26u ng=32 m=1
C_tail  tail_n vss 3.0p

X_DENI rf_dco_en dco_en_b vdd_dco vss neelshin_inv wn=1u wp=2u
XM_mir_e vbias_n dco_en_b vss     vss     sg13_lv_nmos w=4u l=0.13u ng=2 m=1
XM_mir_p vbias_t dco_en_b vdd_dco vdd_dco sg13_lv_pmos w=8u l=0.13u ng=4 m=1
XR_bias  vbias_t vbias_n  vss     rppd    w=1.0u l=7.5u m=1
XM_mir_n vbias_n vbias_n  vss     vss     sg13_lv_nmos w=4u l=0.26u ng=2 m=1

* 3. Anti-Parallel Symmetric Fixed Base MIM Tank Cap
XC_fix_a tank_p tank_n cap_cmim w=13.4u l=13.4u m=1
XC_fix_b tank_n tank_p cap_cmim w=13.4u l=13.4u m=1

* 4. 6-Bit PVT Coarse Switched-MIM Bank (~8.5 MHz/LSB, >500 MHz total span)
X_IP0 pvt0 pvt0_b vdd_dco vss neelshin_inv
X_IP1 pvt1 pvt1_b vdd_dco vss neelshin_inv
X_IP2 pvt2 pvt2_b vdd_dco vss neelshin_inv
X_IP3 pvt3 pvt3_b vdd_dco vss neelshin_inv
X_IP4 pvt4 pvt4_b vdd_dco vss neelshin_inv
X_IP5 pvt5 pvt5_b vdd_dco vss neelshin_inv

X_PVT0 tank_p tank_n pvt0_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=4.0u   ngsw=2  mcap=1
X_PVT1 tank_p tank_n pvt1_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=8.0u   ngsw=4  mcap=2
X_PVT2 tank_p tank_n pvt2_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=16.0u  ngsw=8  mcap=4
X_PVT3 tank_p tank_n pvt3_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=32.0u  ngsw=16 mcap=8
X_PVT4 tank_p tank_n pvt4_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=64.0u  ngsw=32 mcap=16
X_PVT5 tank_p tank_n pvt5_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=128.0u ngsw=64 mcap=32

* 5. 6-Bit ACQ Acquisition Inversion-Mode PMOS Varactor Bank (~450-600 kHz/LSB, ~32 MHz span)
X_ACQ0 tank_p tank_n acq0 vdd_dco vss neelshin_var_cell wv=0.45u lv=0.22u mv=1
X_ACQ1 tank_p tank_n acq1 vdd_dco vss neelshin_var_cell wv=0.45u lv=0.22u mv=2
X_ACQ2 tank_p tank_n acq2 vdd_dco vss neelshin_var_cell wv=0.45u lv=0.22u mv=4
X_ACQ3 tank_p tank_n acq3 vdd_dco vss neelshin_var_cell wv=0.45u lv=0.22u mv=8
X_ACQ4 tank_p tank_n acq4 vdd_dco vss neelshin_var_cell wv=0.45u lv=0.22u mv=16
X_ACQ5 tank_p tank_n acq5 vdd_dco vss neelshin_var_cell wv=0.45u lv=0.22u mv=32

* 6. 8-Bit TRK Fine Tracking + 1-Bit Sigma-Delta Dither Bank (Series-MIM attenuated -> ~15 kHz/LSB, ~3.8 MHz span)
XC_trk_p tank_p trk_p cap_cmim w=6.5u l=6.5u m=1
XC_trk_n tank_n trk_n cap_cmim w=6.5u l=6.5u m=1
XR_trk_p trk_p vct vss rppd w=0.5u l=40u m=1
XR_trk_n trk_n vct vss rppd w=0.5u l=40u m=1

X_TRKD trk_p trk_n dco_dith vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=1
X_TRK0 trk_p trk_n trk0     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=1
X_TRK1 trk_p trk_n trk1     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=2
X_TRK2 trk_p trk_n trk2     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=4
X_TRK3 trk_p trk_n trk3     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=8
X_TRK4 trk_p trk_n trk4     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=16
X_TRK5 trk_p trk_n trk5     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=32
X_TRK6 trk_p trk_n trk6     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=64
X_TRK7 trk_p trk_n trk7     vdd_dco vss neelshin_var_cell wv=0.20u lv=0.13u mv=128

* 7. 2-Stage Tapered AC-Coupled RF Isolation Buffer & Pre-Driver
XC_ac_p tank_p b_in_p cap_cmim w=6u l=6u m=1
XC_ac_n tank_n b_in_n cap_cmim w=6u l=6u m=1
XR_fb_p b_in_p b_s1_p vss rppd w=0.5u l=40u m=1
XR_fb_n b_in_n b_s1_n vss rppd w=0.5u l=40u m=1
XM_bp1  b_s1_p b_in_p vdd_pa vdd_pa sg13_lv_pmos w=8u  l=0.13u ng=4 m=1
XM_bn1  b_s1_p b_in_p vss    vss    sg13_lv_nmos w=4u  l=0.13u ng=2 m=1
XM_bp2  b_s1_n b_in_n vdd_pa vdd_pa sg13_lv_pmos w=8u  l=0.13u ng=4 m=1
XM_bn2  b_s1_n b_in_n vss    vss    sg13_lv_nmos w=4u  l=0.13u ng=2 m=1

XM_bp3  b_out_p b_s1_p vdd_pa vdd_pa sg13_lv_pmos w=24u l=0.13u ng=12 m=1
XM_bn3  b_out_p b_s1_p vss    vss    sg13_lv_nmos w=12u l=0.13u ng=6  m=1
XM_bp4  b_out_n b_s1_n vdd_pa vdd_pa sg13_lv_pmos w=24u l=0.13u ng=12 m=1
XM_bn4  b_out_n b_s1_n vss    vss    sg13_lv_nmos w=12u l=0.13u ng=6  m=1

* 8. High-Speed 2.4 GHz /4 TSPC Prescaler (tapped off Stage-1 buffer -> zero tank load asymmetry)
X_DIV2A b_s1_p  clk_div2 vdd_dco vss neelshin_tspc_div2
X_DIV2B clk_div2 clk_div4 vdd_dco vss neelshin_tspc_div2

* 9. 2-Bit Programmable Gate-Gated Differential Class-D PA (-11 .. 0 dBm into 100-Ohm diff)
X_PE0 rf_pa_en en0_b vdd_pa vss neelshin_inv

XM_na1p1 en1_b rf_pa_en vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na1p2 en1_b pa_pwr0  vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na1n1 en1_b rf_pa_en n1_m   vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_na1n2 n1_m  pa_pwr0  vss    vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
X_IE1    en1_b en1      vdd_pa vss    neelshin_inv

XM_na2p1 en2_b rf_pa_en vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na2p2 en2_b pa_pwr1  vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na2n1 en2_b rf_pa_en n2_m   vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_na2n2 n2_m  pa_pwr1  vss    vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
X_IE2    en2_b en2      vdd_pa vss    neelshin_inv

X_PA_S0 b_out_p b_out_n pa_out_p pa_out_n rf_pa_en en0_b vdd_pa vss neelshin_pa_slice wn=3.5u wp=7.0u  ngn=2 ngp=4
X_PA_S1 b_out_p b_out_n pa_out_p pa_out_n en1      en1_b vdd_pa vss neelshin_pa_slice wn=4.5u wp=9.0u  ngn=3 ngp=6
X_PA_S2 b_out_p b_out_n pa_out_p pa_out_n en2      en2_b vdd_pa vss neelshin_pa_slice wn=9.0u wp=18.0u ngn=6 ngp=12
.ends neelshin_rf_tx_core
