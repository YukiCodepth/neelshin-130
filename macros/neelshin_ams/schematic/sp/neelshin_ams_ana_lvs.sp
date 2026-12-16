* NEELSHIN V1 Custom Analog Macro (neelshin_ams_ana) - IHP SG13G2
* Blocks: Banba Sub-1V Bandgap (0.60V) + 1.5-1.8V->1.20V RF LDO + Dual-Mode Current-Starved ROSC

* ---------------------------------------------------------------------------
* 1.2V -> VDDA_1V8 Cross-Coupled HV Level Shifter
* ---------------------------------------------------------------------------
.subckt neelshin_lvlshift VDD VDDA VSS IN_LV OUT_HV OUT_HV_B
XM_ip IN_LV_B IN_LV VDD  VDD  sg13_lv_pmos w=0.8u l=0.13u ng=1
XM_in IN_LV_B IN_LV VSS  VSS  sg13_lv_nmos w=0.4u l=0.13u ng=1

XM_n1 N_B IN_LV   VSS  VSS  sg13_hv_nmos w=2.0u l=0.45u ng=1
XM_n2 N_P IN_LV_B VSS  VSS  sg13_hv_nmos w=2.0u l=0.45u ng=1
XM_p1 N_B N_P     VDDA VDDA sg13_hv_pmos w=0.5u l=1.00u ng=1
XM_p2 N_P N_B     VDDA VDDA sg13_hv_pmos w=0.5u l=1.00u ng=1

XM_b1p OUT_HV   N_B    VDDA VDDA sg13_hv_pmos w=2.0u l=0.45u ng=1
XM_b1n OUT_HV   N_B    VSS  VSS  sg13_hv_nmos w=1.0u l=0.45u ng=1
XM_b2p OUT_HV_B OUT_HV VDDA VDDA sg13_hv_pmos w=2.0u l=0.45u ng=1
XM_b2n OUT_HV_B OUT_HV VSS  VSS  sg13_hv_nmos w=1.0u l=0.45u ng=1
.ends neelshin_lvlshift

* ---------------------------------------------------------------------------
* HV PMOS-Input 5T OTA (INP raises VOUT, INN lowers VOUT; wide sub-Vt inputs)
* ---------------------------------------------------------------------------
.subckt neelshin_hv_ota VDDA VSS INP INN VOUT VBIAS_P EN_HV EN_HV_B
XM_en   TAIL_S EN_HV_B VDDA   VDDA sg13_hv_pmos w=16.0u l=0.45u ng=4
XM_tail TAIL   VBIAS_P TAIL_S VDDA sg13_hv_pmos w=8.0u  l=1.00u ng=2
XM_p1   N_M    INP     TAIL   VDDA sg13_hv_pmos w=24.0u l=0.80u ng=6
XM_p2   VOUT   INN     TAIL   VDDA sg13_hv_pmos w=24.0u l=0.80u ng=6
XM_n1   N_M    N_M     NS_COM VSS  sg13_hv_nmos w=4.0u  l=1.50u ng=2
XM_n2   VOUT   N_M     NS_COM VSS  sg13_hv_nmos w=4.0u  l=1.50u ng=2
XM_en_n NS_COM EN_HV   VSS    VSS  sg13_hv_nmos w=8.0u  l=0.45u ng=2
.ends neelshin_hv_ota

* ---------------------------------------------------------------------------
* Banba Sub-1V Bandgap Reference (VREF_OUT ~ 0.60V, VBE_OUT = Vbe1(T))
* OTA tapped at 3/7 * Vbe1 (R2A_4 / R2B_4 ~ 0.33V) for 1.50V headroom
* ---------------------------------------------------------------------------
.subckt neelshin_bandgap VDDA VSS EN_HV EN_HV_B VREF_OUT VBE_OUT VG_BG
* Self-biased PMOS-input OTA (INP=3/7*VB, INN=3/7*VA -> negative feedback)
X_ota VDDA VSS R2B_3 R2A_3 VG_BG VG_BG EN_HV EN_HV_B neelshin_hv_ota

* Enable pull-up when disabled
XM_off VG_BG EN_HV VDDA VDDA sg13_hv_pmos w=2.0u l=0.45u ng=1

* Startup circuit (zero DC leakage when EN_HV=0 via XM_su_off)
XM_su_off SU_N   EN_HV  VDDA  VDDA sg13_hv_pmos w=1.0u  l=0.45u ng=1
XM_su_p   SU_N   VG_BG  VDDA  VDDA sg13_hv_pmos w=12.0u l=1.00u ng=3
XR_su     SU_N   SU_B   VSS   rhigh w=0.5u l=40.0u
XM_su_en  SU_B   EN_HV  VSS   VSS  sg13_hv_nmos w=1.0u  l=0.45u ng=1
XM_su_ip  SU_DRV SU_N   VDDA  VDDA sg13_hv_pmos w=1.0u  l=1.00u ng=1
XM_su_in  SU_DRV SU_N   VSS   VSS  sg13_hv_nmos w=3.0u  l=0.45u ng=1
XM_su_inj VG_BG  SU_DRV VSS   VSS  sg13_hv_nmos w=1.0u  l=1.00u ng=1

* Loop compensation cap (VG_BG -> VDDA)
XC_bg VG_BG VDDA cap_cmim w=16.0u l=16.0u

* 3 matched current-mirror PMOS branches (Branch A: 1x PNP, Branch B: 8x PNP, Branch C: VREF)
XM_m1 VBE_OUT  VG_BG VDDA VDDA sg13_hv_pmos w=12.0u l=1.00u ng=3
XM_m2 VB       VG_BG VDDA VDDA sg13_hv_pmos w=12.0u l=1.00u ng=3
XM_m3 VREF_OUT VG_BG VDDA VDDA sg13_hv_pmos w=12.0u l=1.00u ng=3

* 1x PNP on VBE_OUT
XQ1 VSS VSS VBE_OUT pnpMPA

* R1 (1 unit) + 8x PNP on VB
XR1 VB E8 VSS rhigh w=1.0u l=7.35u
XQ2_0 VSS VSS E8 pnpMPA
XQ2_1 VSS VSS E8 pnpMPA
XQ2_2 VSS VSS E8 pnpMPA
XQ2_3 VSS VSS E8 pnpMPA
XQ2_4 VSS VSS E8 pnpMPA
XQ2_5 VSS VSS E8 pnpMPA
XQ2_6 VSS VSS E8 pnpMPA
XQ2_7 VSS VSS E8 pnpMPA

* R2a (7 units in series: 70k) on VBE_OUT; R2A_4 = 3/7 * Vbe1
XR2a_0 VBE_OUT R2A_1 VSS rhigh w=1.0u l=7.0u
XR2a_1 R2A_1   R2A_2 VSS rhigh w=1.0u l=7.0u
XR2a_2 R2A_2   R2A_3 VSS rhigh w=1.0u l=7.0u
XR2a_3 R2A_3   R2A_4 VSS rhigh w=1.0u l=7.0u
XR2a_4 R2A_4   R2A_5 VSS rhigh w=1.0u l=7.0u
XR2a_5 R2A_5   R2A_6 VSS rhigh w=1.0u l=7.0u
XR2a_6 R2A_6   VSS   VSS rhigh w=1.0u l=7.0u

* R2b (7 units in series: 70k) on VB; R2B_4 = 3/7 * VB
XR2b_0 VB    R2B_1 VSS rhigh w=1.0u l=7.0u
XR2b_1 R2B_1 R2B_2 VSS rhigh w=1.0u l=7.0u
XR2b_2 R2B_2 R2B_3 VSS rhigh w=1.0u l=7.0u
XR2b_3 R2B_3 R2B_4 VSS rhigh w=1.0u l=7.0u
XR2b_4 R2B_4 R2B_5 VSS rhigh w=1.0u l=7.0u
XR2b_5 R2B_5 R2B_6 VSS rhigh w=1.0u l=7.0u
XR2b_6 R2B_6 VSS   VSS rhigh w=1.0u l=7.0u

* R3 (3.55 units: 3x 7.0u + 1x 3.85u -> VREF ~ 0.600V)
XR3_0 VREF_OUT R3_1 VSS rhigh w=1.0u l=7.0u
XR3_1 R3_1     R3_2 VSS rhigh w=1.0u l=7.0u
XR3_2 R3_2     R3_3 VSS rhigh w=1.0u l=7.0u
XR3_3 R3_3     VSS  VSS rhigh w=1.0u l=3.95u
.ends neelshin_bandgap

* ---------------------------------------------------------------------------
* 1.5-1.8V -> 1.20V RF LDO (>= 15 mA load across PVT including SS 125C 1.5V)
* ---------------------------------------------------------------------------
.subckt neelshin_ldo_1v2 VDDA VSS VREF_IN VG_BG EN_HV EN_HV_B VREG_1V2
* Error amplifier (INP=VFB, INN=VREF_IN -> VREG up => VG_PASS up)
X_ota VDDA VSS VFB VREF_IN VG_PASS VG_BG EN_HV EN_HV_B neelshin_hv_ota

* Shutdown pull-up on pass gate
XM_off VG_PASS EN_HV VDDA VDDA sg13_hv_pmos w=2.0u l=0.45u ng=1

* Internal Miller compensation (VG_PASS <-> VREG_1V2 via nulling R)
XR_rz VG_PASS C_MID    VSS      rppd w=0.5u l=5.0u
XC_c  C_MID   VREG_1V2 cap_cmim w=22.0u l=22.0u

* HV PMOS Pass Transistor (16 x 90u = 1440u, L = 0.45u)
XM_pass_0  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_1  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_2  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_3  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_4  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_5  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_6  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_7  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_8  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_9  VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_10 VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_11 VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_12 VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_13 VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_14 VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18
XM_pass_15 VREG_1V2 VG_PASS VDDA VDDA sg13_hv_pmos w=90.0u l=0.45u ng=18

* Matched 1:1 Feedback Divider (4x 10k top, 4x 10k bottom -> 2.000x gain => 1.200V)
XR_ft0 VREG_1V2 FT1 VSS rhigh w=1.0u l=7.0u
XR_ft1 FT1      FT2 VSS rhigh w=1.0u l=7.0u
XR_ft2 FT2      FT3 VSS rhigh w=1.0u l=7.0u
XR_ft3 FT3      VFB VSS rhigh w=1.0u l=7.0u

XR_fb0 VFB FB1 VSS rhigh w=1.0u l=7.0u
XR_fb1 FB1 FB2 VSS rhigh w=1.0u l=7.0u
XR_fb2 FB2 FB3 VSS rhigh w=1.0u l=7.0u
XR_fb3 FB3 VSS VSS rhigh w=1.0u l=7.0u
.ends neelshin_ldo_1v2

* ---------------------------------------------------------------------------
* Current-Starved Delay Cell (1.2V LV, starved + MOS cap for ~20-45 MHz raw)
* ---------------------------------------------------------------------------
.subckt neelshin_cs_inv VDD VSS IN OUT VBP VBN
XM_hp PH  VBP VDD VDD sg13_lv_pmos w=1.0u l=0.50u ng=1
XM_p  OUT IN  PH  VDD sg13_lv_pmos w=1.0u l=0.25u ng=1
XM_n  OUT IN  NL  VSS sg13_lv_nmos w=0.5u l=0.25u ng=1
XM_hn NL  VBN VSS VSS sg13_lv_nmos w=0.5u l=0.50u ng=1
XM_cl VSS OUT VSS VSS sg13_lv_nmos w=2.0u l=0.60u ng=1
.ends neelshin_cs_inv

* ---------------------------------------------------------------------------
* Dual-Mode Current-Starved Ring Oscillator (1.2V LV, ~20-45 MHz raw -> /8 = ~2.5-5.6 MHz)
* SENS_MUX=0: Temp mode (Vbe1(T) -> monotonic CTAT frequency)
* SENS_MUX=1: External SENS_AIN (0.50..1.00V -> monotonic V-to-F)
* ---------------------------------------------------------------------------
.subckt neelshin_rosc_ana VDD VSS ROSC_EN SENS_MUX VBE_IN SENS_AIN ROSC_RAW
* Mux control inverter
XM_mp SENS_MUX_B SENS_MUX VDD VDD sg13_lv_pmos w=0.8u l=0.13u ng=1
XM_mn SENS_MUX_B SENS_MUX VSS VSS sg13_lv_nmos w=0.4u l=0.13u ng=1

* 2:1 Transmission-Gate Analog Voltage Mux (VBE_IN vs SENS_AIN -> V_CTRL)
XM_tg0p VBE_IN   SENS_MUX   V_CTRL VDD sg13_lv_pmos w=1.0u l=0.13u ng=1
XM_tg0n VBE_IN   SENS_MUX_B V_CTRL VSS sg13_lv_nmos w=0.5u l=0.13u ng=1
XM_tg1p SENS_AIN SENS_MUX_B V_CTRL VDD sg13_lv_pmos w=1.0u l=0.13u ng=1
XM_tg1n SENS_AIN SENS_MUX   V_CTRL VSS sg13_lv_nmos w=0.5u l=0.13u ng=1

* NMOS V-to-I Transconductor (rppd degeneration -> near-zero R TC)
XM_vi   VBP    V_CTRL  N_DEG  VSS sg13_lv_nmos w=2.0u l=0.50u ng=1
XR_deg  N_DEG  N_DEN   VSS    rppd w=0.5u l=30.0u
XM_vien N_DEN  ROSC_EN VSS    VSS sg13_lv_nmos w=2.0u l=0.13u ng=1

* Mirror VBP -> VBN (4:1 step-down to starved inverter headers/footers)
XM_mp0  VBP VBP VDD VDD sg13_lv_pmos w=4.0u l=0.50u ng=2
XM_mp1  VBN VBP VDD VDD sg13_lv_pmos w=2.0u l=0.50u ng=1
XM_mn1  VBN VBN VSS VSS sg13_lv_nmos w=1.0u l=0.50u ng=1

* Stage 0: Enable-gated NAND2 (stops ring cleanly when ROSC_EN=0)
XM_g_p1 N1  ROSC_EN VDD VDD sg13_lv_pmos w=1.0u l=0.25u ng=1
XM_g_p2 N1  N7      VDD VDD sg13_lv_pmos w=1.0u l=0.25u ng=1
XM_g_n1 N1  ROSC_EN NM0 VSS sg13_lv_nmos w=0.8u l=0.25u ng=1
XM_g_n2 NM0 N7      VSS VSS sg13_lv_nmos w=0.8u l=0.25u ng=1

* Stages 1..6: 6 current-starved inverters (7 inversions total)
X_s1 VDD VSS N1 N2 VBP VBN neelshin_cs_inv
X_s2 VDD VSS N2 N3 VBP VBN neelshin_cs_inv
X_s3 VDD VSS N3 N4 VBP VBN neelshin_cs_inv
X_s4 VDD VSS N4 N5 VBP VBN neelshin_cs_inv
X_s5 VDD VSS N5 N6 VBP VBN neelshin_cs_inv
X_s6 VDD VSS N6 N7 VBP VBN neelshin_cs_inv

* Output Rail-to-Rail Buffer (2-stage inverter)
XM_o1p OB       N7 VDD VDD sg13_lv_pmos w=1.2u l=0.13u ng=1
XM_o1n OB       N7 VSS VSS sg13_lv_nmos w=0.6u l=0.13u ng=1
XM_o2p ROSC_RAW OB VDD VDD sg13_lv_pmos w=2.4u l=0.13u ng=1
XM_o2n ROSC_RAW OB VSS VSS sg13_lv_nmos w=1.2u l=0.13u ng=1
.ends neelshin_rosc_ana

* ---------------------------------------------------------------------------
* Top Custom Analog Sub-Macro: neelshin_ams_ana
* ---------------------------------------------------------------------------
.subckt neelshin_ams_ana VDD VDDA_1V8 VSS AMS_LDO_EN AMS_ROSC_EN AMS_SENS_MUX SENS_AIN VREG_1V2 VREF_TEST ROSC_RAW
* BG_EN_LV = AMS_LDO_EN | AMS_ROSC_EN (1.2V NOR2 + INV)
XM_orp1 OR_M      AMS_LDO_EN  VDD  VDD sg13_lv_pmos w=1.0u l=0.13u ng=1
XM_orp2 BG_EN_B   AMS_ROSC_EN OR_M VDD sg13_lv_pmos w=1.0u l=0.13u ng=1
XM_orn1 BG_EN_B   AMS_LDO_EN  VSS  VSS sg13_lv_nmos w=0.5u l=0.13u ng=1
XM_orn2 BG_EN_B   AMS_ROSC_EN VSS  VSS sg13_lv_nmos w=0.5u l=0.13u ng=1
XM_oip  BG_EN_LV  BG_EN_B     VDD  VDD sg13_lv_pmos w=1.0u l=0.13u ng=1
XM_oin  BG_EN_LV  BG_EN_B     VSS  VSS sg13_lv_nmos w=0.5u l=0.13u ng=1

* Level shifters for Bandgap & LDO enables
X_ls_bg  VDD VDDA_1V8 VSS BG_EN_LV   BG_EN_HV  BG_EN_HV_B  neelshin_lvlshift
X_ls_ldo VDD VDDA_1V8 VSS AMS_LDO_EN LDO_EN_HV LDO_EN_HV_B neelshin_lvlshift

* Bandgap + LDO + ROSC
X_bg   VDDA_1V8 VSS BG_EN_HV BG_EN_HV_B VREF_TEST VBE_INT VG_BG neelshin_bandgap
X_ldo  VDDA_1V8 VSS VREF_TEST VG_BG LDO_EN_HV LDO_EN_HV_B VREG_1V2 neelshin_ldo_1v2
X_rosc VDD VSS AMS_ROSC_EN AMS_SENS_MUX VBE_INT SENS_AIN ROSC_RAW neelshin_rosc_ana
.ends neelshin_ams_ana
