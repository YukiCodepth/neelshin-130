# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Full transistor-level NEELSHIN V1 RF TX verification (3-bank LC-DCO + /4 TSPC Prescaler + 0 dBm PA).

import math
import os
import subprocess
import numpy as np

PDK_ROOT = os.environ.get("PDK_ROOT", "/foss/pdks")
PDK = os.environ.get("PDK", "ihp-sg13g2")
MODEL_DIR = os.path.join(PDK_ROOT, PDK, "libs.tech", "ngspice", "models")

CORE_SP = "schematic/sp/neelshin_rf_tx_core.sp"

SUBCKT_NETLIST = """* SPDX-FileCopyrightText: 2026 Aman Kumar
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
"""

with open(CORE_SP, "w") as f:
    f.write(SUBCKT_NETLIST)
print(f"[PASS] Wrote full 3-bank + /4 prescaler RF TX core to {CORE_SP}")

def run_case(tag, pvt, acq, trk, pa_pwr, vdd=1.2, mos="mos_tt", cap="cap_typ", res="res_typ", temp=27):
    pbits = [(pvt >> i) & 1 for i in range(6)]
    abits = [(acq >> i) & 1 for i in range(6)]
    tbits = [(trk >> i) & 1 for i in range(8)]
    p0, p1 = pa_pwr & 1, (pa_pwr >> 1) & 1
    out_dat = f"verification/rf/{tag}.dat"
    tb_sp = f"verification/rf/{tag}.sp"

    v_lines = []
    for i, b in enumerate(pbits): v_lines.append(f"V_p{i} pvt{i} 0 {vdd*b:.3f}")
    for i, b in enumerate(abits): v_lines.append(f"V_a{i} acq{i} 0 {vdd*b:.3f}")
    for i, b in enumerate(tbits): v_lines.append(f"V_t{i} trk{i} 0 {vdd*b:.3f}")
    v_str = "\n".join(v_lines)

    tb = f"""* NEELSHIN V1 Full RF TX Verification ({tag})
.lib "{MODEL_DIR}/cornerMOSlv.lib" {mos}
.lib "{MODEL_DIR}/cornerCAP.lib" {cap}
.lib "{MODEL_DIR}/cornerRES.lib" {res}
.include "{os.path.abspath(CORE_SP)}"
.temp {temp}

V_dco vdd_dco 0 {vdd}
V_pa  vdd_pa  0 {vdd}
V_den rf_dco_en 0 {vdd}
V_pen rf_pa_en  0 {vdd}
V_pp0 pa_pwr0   0 {vdd*p0:.3f}
V_pp1 pa_pwr1   0 {vdd*p1:.3f}
V_dth dco_dith  0 0
{v_str}

X_DUT vdd_dco vdd_pa 0 rf_dco_en rf_pa_en pa_pwr0 pa_pwr1
+ pvt0 pvt1 pvt2 pvt3 pvt4 pvt5
+ acq0 acq1 acq2 acq3 acq4 acq5
+ trk0 trk1 trk2 trk3 trk4 trk5 trk6 trk7 dco_dith
+ tank_p tank_n clk_div4 pa_out_p pa_out_n neelshin_rf_tx_core

* Realistic load on /4 prescaler output (15 fF Gray counter input)
C_div_ld clk_div4 0 15f

* QFN-32 pad cap + 4th-order differential 2.52 GHz Butterworth matching/harmonic filter (HD3 < -40 dBc)
C_pad_p pa_out_p 0 120f
C_pad_n pa_out_n 0 120f
L_f1_p pa_out_p f1_ip 5.0n
R_f1_p f1_ip    n1_p  3.0
L_f1_n pa_out_n f1_in 5.0n
R_f1_n f1_in    n1_n  3.0
C_f2   n1_p     n1_n  1.05p
L_f3_p n1_p     f3_ip 3.5n
R_f3_p f3_ip    rf_out_p 2.0
L_f3_n n1_n     f3_in 3.5n
R_f3_n f3_in    rf_out_n 2.0
C_f4   rf_out_p rf_out_n 0.25p
R_load rf_out_p rf_out_n 100

I_kick tank_p tank_n PULSE(0 400u 0.2n 10p 10p 50p 1u)
.options method=trap reltol=1e-4 abstol=1e-12 vntol=1e-6

.control
set filetype=ascii
set wr_singlescale
set wr_vecnames
tran 10p 50n 0 10p
wrdata {out_dat} v(tank_p) v(tank_n) v(rf_out_p) v(rf_out_n) v(clk_div4) i(V_dco) i(V_pa)
quit
.endc
.end
"""
    with open(tb_sp, "w") as f:
        f.write(tb)
    res_p = subprocess.run(["ngspice", "-b", tb_sp], capture_output=True, text=True)
    if res_p.returncode != 0 or not os.path.exists(out_dat):
        print(res_p.stderr[-1500:])
        raise RuntimeError(f"ngspice failed for {tag}")

    d = np.loadtxt(out_dat, skiprows=1)
    t = d[:, 0]
    vtank = d[:, 1] - d[:, 2]
    vout  = d[:, 3] - d[:, 4]
    vdiv4 = d[:, 5]
    idco  = -d[:, 6]
    ipa   = -d[:, 7]

    mask = t >= 20e-9
    ts, vt, vo, vd4 = t[mask], vtank[mask], vout[mask], vdiv4[mask]

    def measure_freq(sig, thresh=0.0):
        zc = []
        for i in range(len(sig) - 1):
            if sig[i] <= thresh and sig[i + 1] > thresh:
                frac = (thresh - sig[i]) / (sig[i + 1] - sig[i])
                zc.append(ts[i] + frac * (ts[i + 1] - ts[i]))
        return (1.0 / np.mean(np.diff(zc))) / 1e6 if len(zc) >= 4 else 0.0

    f_osc = measure_freq(vt, 0.0)
    f_div4 = measure_freq(vd4, 0.5 * vdd)
    if f_osc == 0.0:
        raise RuntimeError(f"DCO did not oscillate for {tag}")

    dt = 10e-12
    tu = np.arange(ts[0], ts[-1], dt)
    vu = np.interp(tu, ts, vo)
    vu -= np.mean(vu)
    win = np.hanning(len(vu))
    spec = np.fft.rfft(vu * win)
    freqs = np.fft.rfftfreq(len(vu), d=dt)
    vpeak = (2.0 / np.sum(win)) * np.abs(spec)

    def tone(ft, bw=120e6):
        idx = np.where((freqs >= ft - bw) & (freqs <= ft + bw))[0]
        return float(np.max(vpeak[idx])) if len(idx) else 1e-12

    v1, v2, v3 = tone(f_osc*1e6), tone(2*f_osc*1e6), tone(3*f_osc*1e6)
    pout_dbm = 10.0 * math.log10(max((v1**2)/200.0, 1e-15) / 1e-3)
    hd2 = 20.0 * math.log10(max(v2, 1e-12) / max(v1, 1e-12))
    hd3 = 20.0 * math.log10(max(v3, 1e-12) / max(v1, 1e-12))

    return {
        "tag": tag, "f_osc": f_osc, "f_div4": f_div4, "ratio": f_osc / f_div4 if f_div4 > 0 else 0.0,
        "p_dco": float(np.mean(idco[mask])*vdd*1e3), "p_pa": float(np.mean(ipa[mask])*vdd*1e3),
        "pout": pout_dbm, "hd2": hd2, "hd3": hd3,
    }

cases = [
    ("TT_pvt00_mid",  0, 32, 128, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt32_mid", 32, 32, 128, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt63_mid", 63, 32, 128, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_acq00",     32,  0, 128, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_acq63",     32, 63, 128, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_trk000",    32, 32,   0, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_trk255",    32, 32, 255, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pa0",       32, 32, 128, 0, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("SS_125C_hi",   63, 63, 255, 3, 1.08, "mos_ss", "cap_wcs", "res_wcs", 125),
    ("FF_m40C_lo",    0,  0,   0, 3, 1.32, "mos_ff", "cap_bcs", "res_bcs", -40),
]

res = {}
print("\n=== NEELSHIN V1 COMPLETE 3-BANK LC-DCO + /4 PRESCALER + PA SIGNOFF (IHP SG13G2) ===")
print(f"{'Case':14s} | {'f_osc(MHz)':>10s} | {'f_div4(MHz)':>11s} | {'Ratio':>5s} | {'P_DCO':>6s} | {'P_PA':>6s} | {'Pout(dBm)':>9s} | {'HD2(dBc)':>8s} | {'HD3(dBc)':>8s}")
print("-" * 100)
for c in cases:
    r = run_case(*c)
    res[r["tag"]] = r
    print(f"{r['tag']:14s} | {r['f_osc']:10.3f} | {r['f_div4']:11.3f} | {r['ratio']:5.2f} | {r['p_dco']:4.2f}mW | {r['p_pa']:4.2f}mW | {r['pout']:9.2f} | {r['hd2']:8.1f} | {r['hd3']:8.1f}")

pvt_span = res["TT_pvt63_mid"]["f_osc"] - res["TT_pvt00_mid"]["f_osc"]
acq_span = res["TT_acq63"]["f_osc"]     - res["TT_acq00"]["f_osc"]
trk_span = res["TT_trk255"]["f_osc"]    - res["TT_trk000"]["f_osc"]
print("-" * 100)
print(f"[BANK 1 - PVT 6b] Span = {pvt_span:6.2f} MHz | Step = {pvt_span/63.0:6.2f} MHz/LSB  ({res['TT_pvt00_mid']['f_osc']:.1f} .. {res['TT_pvt63_mid']['f_osc']:.1f} MHz)")
print(f"[BANK 2 - ACQ 6b] Span = {acq_span:6.2f} MHz | Step = {acq_span/63.0*1e3:6.1f} kHz/LSB  (Overlap vs PVT = {acq_span/(pvt_span/63.0):.1f}x)")
print(f"[BANK 3 - TRK 8b] Span = {trk_span:6.2f} MHz | Step = {trk_span/255.0*1e3:6.1f} kHz/LSB  (Overlap vs ACQ = {trk_span/(acq_span/63.0):.1f}x)")
print(f"[PA POWER RANGE ] PA=0 -> PA=3 : {res['TT_pa0']['pout']:.2f} dBm .. {res['TT_pvt32_mid']['pout']:.2f} dBm")
print(f"[CORNER COVERAGE] FF_min = {res['FF_m40C_lo']['f_osc']:.1f} MHz (<2400) | SS_max = {res['SS_125C_hi']['f_osc']:.1f} MHz (>2483.5)")
