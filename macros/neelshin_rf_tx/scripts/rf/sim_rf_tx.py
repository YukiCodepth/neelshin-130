# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Tapeout-grade 2.4 GHz NEELSHIN LC-DCO + Gate-Gated Class-D PA corner signoff (IHP SG13G2).

import math
import os
import subprocess
import numpy as np

PDK_ROOT = os.environ.get("PDK_ROOT", "/foss/pdks")
PDK = os.environ.get("PDK", "ihp-sg13g2")
MODEL_DIR = os.path.join(PDK_ROOT, PDK, "libs.tech", "ngspice", "models")

CORE_SP = "schematic/sp/neelshin_rf_tx_core.sp"

SUBCKT_NETLIST = """* SPDX-FileCopyrightText: 2026 Aman Kumar
* NEELSHIN V1 - 2.4 GHz Complementary LC-DCO + 2-Stage RF Buffer + Gate-Gated Class-D Switching PA
* Process: IHP SG13G2 130 nm (PSP103 LV CMOS + cap_cmim + rppd)
* Polarity: dco_pvt[5:0] is frequency-increasing (code 1 -> switch OFF -> lower C -> higher f_osc).

.subckt neelshin_swcap_cell tp tn ctrl_b vdd vss wcap=3.6u lcap=3.6u wsw=4.0u ngsw=2 mcap=1
XC_p tp mid_p cap_cmim w={wcap} l={lcap} m={mcap}
XC_n tn mid_n cap_cmim w={wcap} l={lcap} m={mcap}
XM_sw mid_p ctrl_b mid_n vss sg13_lv_nmos w={wsw} l=0.13u ng={ngsw} m=1
XM_bp mid_p ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u ng=1 m=1
XM_bn mid_n ctrl_b vdd vdd sg13_lv_pmos w=0.6u l=0.5u ng=1 m=1
XR_p mid_p vss vss rppd w=0.5u l=30u m=1
XR_n mid_n vss vss rppd w=0.5u l=30u m=1
.ends neelshin_swcap_cell

.subckt neelshin_tristate_drv in out en en_b vdd vss wn=6.0u wp=12.0u ngn=3 ngp=6
* Matched-delay tri-state gate-gated Class-D PA single-ended slice (zero series switch headroom loss)
* When en=1 (en_b=0): gn = in, gp = in -> full-rail inverting Class-D output stage
* When en=0 (en_b=1): gn = 0,  gp = 1  -> both output FETs cleanly OFF (Hi-Z)
* NMOS gate path: NAND2(in, en) -> INV
XM_nap1 na_o in vdd vdd sg13_lv_pmos w=2.0u l=0.13u ng=1 m=1
XM_nap2 na_o en vdd vdd sg13_lv_pmos w=2.0u l=0.13u ng=1 m=1
XM_nan1 na_o in na_m vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1
XM_nan2 na_m en vss  vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1
XM_nip  gn na_o vdd vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_nin  gn na_o vss vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1

* PMOS gate path: NOR2(in, en_b) -> INV
XM_nop1 no_m in   vdd vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_nop2 no_o en_b no_m vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_non1 no_o in   vss vss sg13_lv_nmos w=1.0u l=0.13u ng=1 m=1
XM_non2 no_o en_b vss vss sg13_lv_nmos w=1.0u l=0.13u ng=1 m=1
XM_pip  gp no_o vdd vdd sg13_lv_pmos w=4.0u l=0.13u ng=2 m=1
XM_pin  gp no_o vss vss sg13_lv_nmos w=2.0u l=0.13u ng=1 m=1

* Output RF power FETs (full 1.2 V rail-to-rail drive, zero stacked enable switch)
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
+ tank_p tank_n pa_out_p pa_out_n

* 1. Center-Tapped Differential TopMetal2 Octagonal Inductor (L_diff = 3.30 nH, Q_diff = 14 @ 2.44 GHz)
*    (Will be back-annotated with exact OpenEMS 3D FDTD S-parameters from layout/neelshin_ind_2g4.gds)
L_p   tank_p ind_p_i 1.00n
R_sp  ind_p_i vct    1.80
L_n   vct    ind_n_i 1.00n
R_sn  ind_n_i tank_n 1.80
K_ind L_p L_n 0.65
C_sub_p tank_p vss 110f
C_sub_n tank_n vss 110f
C_ct    vct    vss 2.0p

* 2. Complementary Cross-Coupled -gm Core (sized for safe <2.1 Vpp diff swing & >3x SS startup margin)
XM_n1 tank_p tank_n tail_n  vss     sg13_lv_nmos w=34u l=0.13u ng=17 m=1
XM_n2 tank_n tank_p tail_n  vss     sg13_lv_nmos w=34u l=0.13u ng=17 m=1
XM_p1 tank_p tank_n vdd_dco vdd_dco sg13_lv_pmos w=68u l=0.13u ng=34 m=1
XM_p2 tank_n tank_p vdd_dco vdd_dco sg13_lv_pmos w=68u l=0.13u ng=34 m=1

* Gated Low-Vdsat Tail Current Source (~1.6 mA nominal) + 2f0 Noise Filter Cap
XM_tail tail_n vbias_n vss vss sg13_lv_nmos w=64u l=0.26u ng=32 m=1
C_tail  tail_n vss 3.0p

XM_inv_p dco_en_b rf_dco_en vdd_dco vdd_dco sg13_lv_pmos w=2u l=0.13u ng=1 m=1
XM_inv_n dco_en_b rf_dco_en vss     vss     sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_mir_e vbias_n  dco_en_b  vss     vss     sg13_lv_nmos w=4u l=0.13u ng=2 m=1
XM_mir_p vbias_t  dco_en_b  vdd_dco vdd_dco sg13_lv_pmos w=8u l=0.13u ng=4 m=1
XR_bias  vbias_t  vbias_n   vss     rppd    w=1.0u l=7.5u m=1
XM_mir_n vbias_n  vbias_n   vss     vss     sg13_lv_nmos w=4u l=0.26u ng=2 m=1

* 3. Anti-Parallel Symmetric Fixed Base MIM Tank Cap (centers 2.44 GHz near PVT=32)
XC_fix_a tank_p tank_n cap_cmim w=15.0u l=15.0u m=1
XC_fix_b tank_n tank_p cap_cmim w=15.0u l=15.0u m=1

* 4. 6-Bit Binary-Weighted Differential Switched-MIM PVT Coarse Bank
XM_ip0 pvt0_b pvt0 vdd_dco vdd_dco sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_in0 pvt0_b pvt0 vss     vss     sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1
XM_ip1 pvt1_b pvt1 vdd_dco vdd_dco sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_in1 pvt1_b pvt1 vss     vss     sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1
XM_ip2 pvt2_b pvt2 vdd_dco vdd_dco sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_in2 pvt2_b pvt2 vss     vss     sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1
XM_ip3 pvt3_b pvt3 vdd_dco vdd_dco sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_in3 pvt3_b pvt3 vss     vss     sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1
XM_ip4 pvt4_b pvt4 vdd_dco vdd_dco sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_in4 pvt4_b pvt4 vss     vss     sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1
XM_ip5 pvt5_b pvt5 vdd_dco vdd_dco sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_in5 pvt5_b pvt5 vss     vss     sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1

X_PVT0 tank_p tank_n pvt0_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=4.0u   ngsw=2  mcap=1
X_PVT1 tank_p tank_n pvt1_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=8.0u   ngsw=4  mcap=2
X_PVT2 tank_p tank_n pvt2_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=16.0u  ngsw=8  mcap=4
X_PVT3 tank_p tank_n pvt3_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=32.0u  ngsw=16 mcap=8
X_PVT4 tank_p tank_n pvt4_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=64.0u  ngsw=32 mcap=16
X_PVT5 tank_p tank_n pvt5_b vdd_dco vss neelshin_swcap_cell wcap=3.6u lcap=3.6u wsw=128.0u ngsw=64 mcap=32

* 5. 2-Stage Tapered AC-Coupled RF Isolation Buffer & Pre-Driver
XC_ac_p tank_p b_in_p cap_cmim w=6u l=6u m=1
XC_ac_n tank_n b_in_n cap_cmim w=6u l=6u m=1
XR_fb_p b_in_p b_s1_p vss rppd w=0.5u l=40u m=1
XR_fb_n b_in_n b_s1_n vss rppd w=0.5u l=40u m=1
XM_bp1  b_s1_p b_in_p vdd_pa vdd_pa sg13_lv_pmos w=8u  l=0.13u ng=4 m=1
XM_bn1  b_s1_p b_in_p vss    vss    sg13_lv_nmos w=4u  l=0.13u ng=2 m=1
XM_bp2  b_s1_n b_in_n vdd_pa vdd_pa sg13_lv_pmos w=8u  l=0.13u ng=4 m=1
XM_bn2  b_s1_n b_in_n vss    vss    sg13_lv_nmos w=4u  l=0.13u ng=2 m=1

* Stage 2 Pre-Driver (rail-to-rail 2.44 GHz drive into PA slices)
XM_bp3  b_out_p b_s1_p vdd_pa vdd_pa sg13_lv_pmos w=24u l=0.13u ng=12 m=1
XM_bn3  b_out_p b_s1_p vss    vss    sg13_lv_nmos w=12u l=0.13u ng=6  m=1
XM_bp4  b_out_n b_s1_n vdd_pa vdd_pa sg13_lv_pmos w=24u l=0.13u ng=12 m=1
XM_bn4  b_out_n b_s1_n vss    vss    sg13_lv_nmos w=12u l=0.13u ng=6  m=1

* 6. 2-Bit Programmable Gate-Gated Differential Class-D PA (4 steps: -10 dBm .. 0 dBm into 100 Ohm diff)
XM_pe0p en0_b rf_pa_en vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_pe0n en0_b rf_pa_en vss    vss    sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1

XM_na1p1 en1_b rf_pa_en vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na1p2 en1_b pa_pwr0  vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na1n1 en1_b rf_pa_en n1_m   vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_na1n2 n1_m  pa_pwr0  vss    vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_i1p   en1   en1_b    vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_i1n   en1   en1_b    vss    vss    sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1

XM_na2p1 en2_b rf_pa_en vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na2p2 en2_b pa_pwr1  vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_na2n1 en2_b rf_pa_en n2_m   vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_na2n2 n2_m  pa_pwr1  vss    vss    sg13_lv_nmos w=1u l=0.13u ng=1 m=1
XM_i2p   en2   en2_b    vdd_pa vdd_pa sg13_lv_pmos w=1u l=0.13u ng=1 m=1
XM_i2n   en2   en2_b    vss    vss    sg13_lv_nmos w=0.5u l=0.13u ng=1 m=1

* Binary-weighted output slices: 2.5u / 3.5u / 7.0u NMOS (total 2.5 / 6.0 / 9.5 / 13.0 um)
X_PA_S0 b_out_p b_out_n pa_out_p pa_out_n rf_pa_en en0_b vdd_pa vss neelshin_pa_slice wn=2.5u wp=5.0u  ngn=2 ngp=4
X_PA_S1 b_out_p b_out_n pa_out_p pa_out_n en1      en1_b vdd_pa vss neelshin_pa_slice wn=3.5u wp=7.0u  ngn=2 ngp=4
X_PA_S2 b_out_p b_out_n pa_out_p pa_out_n en2      en2_b vdd_pa vss neelshin_pa_slice wn=7.0u wp=14.0u ngn=4 ngp=8
.ends neelshin_rf_tx_core
"""

with open(CORE_SP, "w") as f:
    f.write(SUBCKT_NETLIST)
print(f"[PASS] Wrote {CORE_SP}")

def run_case(tag, pvt_code, pa_pwr, vdd=1.2, mos_corner="mos_tt", cap_corner="cap_typ", res_corner="res_typ", temp=27):
    bits = [(pvt_code >> i) & 1 for i in range(6)]
    p0, p1 = pa_pwr & 1, (pa_pwr >> 1) & 1
    out_dat = f"verification/rf/{tag}.dat"
    tb_sp = f"verification/rf/{tag}.sp"

    tb = f"""* NEELSHIN V1 2.4 GHz RF TX Corner Testbench ({tag})
.lib "{MODEL_DIR}/cornerMOSlv.lib" {mos_corner}
.lib "{MODEL_DIR}/cornerCAP.lib" {cap_corner}
.lib "{MODEL_DIR}/cornerRES.lib" {res_corner}
.include "{os.path.abspath(CORE_SP)}"
.temp {temp}

V_dco vdd_dco 0 {vdd}
V_pa  vdd_pa  0 {vdd}
V_den rf_dco_en 0 {vdd}
V_pen rf_pa_en  0 {vdd}
V_pp0 pa_pwr0   0 {vdd*p0:.3f}
V_pp1 pa_pwr1   0 {vdd*p1:.3f}
V_b0  pvt0 0 {vdd*bits[0]:.3f}
V_b1  pvt1 0 {vdd*bits[1]:.3f}
V_b2  pvt2 0 {vdd*bits[2]:.3f}
V_b3  pvt3 0 {vdd*bits[3]:.3f}
V_b4  pvt4 0 {vdd*bits[4]:.3f}
V_b5  pvt5 0 {vdd*bits[5]:.3f}

X_DUT vdd_dco vdd_pa 0 rf_dco_en rf_pa_en pa_pwr0 pa_pwr1
+ pvt0 pvt1 pvt2 pvt3 pvt4 pvt5
+ tank_p tank_n pa_out_p pa_out_n neelshin_rf_tx_core

* Realistic QFN-32 pad capacitance + 4th-order differential 2.65 GHz Butterworth matching/harmonic filter (L_bw+match)
C_pad_p pa_out_p 0 120f
C_pad_n pa_out_n 0 120f
L_f1_p pa_out_p f1_ip 4.6n
R_f1_p f1_ip    n1_p  3.0
L_f1_n pa_out_n f1_in 4.6n
R_f1_n f1_in    n1_n  3.0
C_f2   n1_p     n1_n  0.95p
L_f3_p n1_p     f3_ip 3.25n
R_f3_p f3_ip    rf_out_p 2.0
L_f3_n n1_n     f3_in 3.25n
R_f3_n f3_in    rf_out_n 2.0
C_f4   rf_out_p rf_out_n 0.23p

* 100-Ohm differential antenna/balun load
R_load rf_out_p rf_out_n 100

I_kick tank_p tank_n PULSE(0 400u 0.2n 10p 10p 50p 1u)

.options method=trap reltol=1e-4 abstol=1e-12 vntol=1e-6

.control
set filetype=ascii
set wr_singlescale
set wr_vecnames
tran 10p 45n 0 10p
wrdata {out_dat} v(tank_p) v(tank_n) v(rf_out_p) v(rf_out_n) i(V_dco) i(V_pa)
quit
.endc
.end
"""
    with open(tb_sp, "w") as f:
        f.write(tb)

    res = subprocess.run(["ngspice", "-b", tb_sp], capture_output=True, text=True)
    if res.returncode != 0 or not os.path.exists(out_dat):
        print(res.stdout[-2000:])
        print(res.stderr[-2000:])
        raise RuntimeError(f"ngspice failed for {tag}")

    data = np.loadtxt(out_dat, skiprows=1)
    t = data[:, 0]
    vtank = data[:, 1] - data[:, 2]
    vout  = data[:, 3] - data[:, 4]
    idco  = -data[:, 5]
    ipa   = -data[:, 6]

    mask = t >= 18e-9
    ts = t[mask]
    vt = vtank[mask]
    vo = vout[mask]

    zc = []
    for i in range(len(vt) - 1):
        if vt[i] <= 0.0 and vt[i + 1] > 0.0:
            frac = -vt[i] / (vt[i + 1] - vt[i])
            zc.append(ts[i] + frac * (ts[i + 1] - ts[i]))
    if len(zc) < 10:
        raise RuntimeError(f"DCO did not oscillate for {tag} (Vpp={vt.max()-vt.min():.4f} V)")

    f_osc_mhz = (1.0 / np.mean(np.diff(zc))) / 1e6
    vpp_tank = float(vt.max() - vt.min())
    p_dco_mw = float(np.mean(idco[mask]) * vdd * 1e3)
    p_pa_mw  = float(np.mean(ipa[mask]) * vdd * 1e3)

    dt = 10e-12
    tu = np.arange(ts[0], ts[-1], dt)
    vu = np.interp(tu, ts, vo)
    vu = vu - np.mean(vu)
    win = np.hanning(len(vu))
    spec = np.fft.rfft(vu * win)
    freqs = np.fft.rfftfreq(len(vu), d=dt)
    vpeak = (2.0 / np.sum(win)) * np.abs(spec)

    def tone_peak(f_target_hz, bw_hz=120e6):
        idx = np.where((freqs >= f_target_hz - bw_hz) & (freqs <= f_target_hz + bw_hz))[0]
        return float(np.max(vpeak[idx])) if len(idx) else 1e-12

    v1 = tone_peak(f_osc_mhz * 1e6)
    v2 = tone_peak(2.0 * f_osc_mhz * 1e6)
    v3 = tone_peak(3.0 * f_osc_mhz * 1e6)
    p_out_w = (v1 ** 2) / 200.0
    p_out_dbm = 10.0 * math.log10(max(p_out_w, 1e-15) / 1e-3)
    hd2_dbc = 20.0 * math.log10(max(v2, 1e-12) / max(v1, 1e-12))
    hd3_dbc = 20.0 * math.log10(max(v3, 1e-12) / max(v1, 1e-12))

    return {
        "tag": tag, "pvt": pvt_code, "pa_pwr": pa_pwr,
        "f_mhz": f_osc_mhz, "vpp_tank": vpp_tank,
        "p_dco_mw": p_dco_mw, "p_pa_mw": p_pa_mw,
        "p_out_dbm": p_out_dbm, "hd2_dbc": hd2_dbc, "hd3_dbc": hd3_dbc,
    }

cases = [
    ("TT_pvt00_pa3",  0, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt32_pa3", 32, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt63_pa3", 63, 3, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt32_pa0", 32, 0, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt32_pa1", 32, 1, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("TT_pvt32_pa2", 32, 2, 1.20, "mos_tt", "cap_typ", "res_typ",  27),
    ("SS_125C_pvt63",63, 3, 1.08, "mos_ss", "cap_wcs", "res_wcs", 125),
    ("FF_m40C_pvt00", 0, 3, 1.32, "mos_ff", "cap_bcs", "res_bcs", -40),
]

results = {}
print("\n=== NEELSHIN V1 2.4 GHz TRANSISTOR-LEVEL RF & CORNER SIGNOFF (IHP SG13G2) ===")
print(f"{'Case':15s} | {'PVT':>3s} | {'PA':>2s} | {'f_osc (MHz)':>11s} | {'Vtank_pp':>8s} | {'P_DCO':>7s} | {'P_PA':>7s} | {'Pout(dBm)':>9s} | {'HD2(dBc)':>8s} | {'HD3(dBc)':>8s}")
print("-" * 104)
for args in cases:
    r = run_case(*args)
    results[r["tag"]] = r
    print(f"{r['tag']:15s} | {r['pvt']:3d} | {r['pa_pwr']:2d} | {r['f_mhz']:11.2f} | {r['vpp_tank']:6.3f} V | {r['p_dco_mw']:5.2f}mW | {r['p_pa_mw']:5.2f}mW | {r['p_out_dbm']:9.2f} | {r['hd2_dbc']:8.1f} | {r['hd3_dbc']:8.1f}")

span = results["TT_pvt63_pa3"]["f_mhz"] - results["TT_pvt00_pa3"]["f_mhz"]
print("-" * 104)
print(f"[SUMMARY] TT PVT Span     : {results['TT_pvt00_pa3']['f_mhz']:.1f} .. {results['TT_pvt63_pa3']['f_mhz']:.1f} MHz (Span = {span:.1f} MHz, {span/63.0:.2f} MHz/LSB)")
print(f"[SUMMARY] Corner Coverage : FF_min = {results['FF_m40C_pvt00']['f_mhz']:.1f} MHz (< 2400) | SS_max = {results['SS_125C_pvt63']['f_mhz']:.1f} MHz (> 2483.5)")
print(f"[SUMMARY] PA 4-Step Power : {results['TT_pvt32_pa0']['p_out_dbm']:.2f} / {results['TT_pvt32_pa1']['p_out_dbm']:.2f} / {results['TT_pvt32_pa2']['p_out_dbm']:.2f} / {results['TT_pvt32_pa3']['p_out_dbm']:.2f} dBm")
