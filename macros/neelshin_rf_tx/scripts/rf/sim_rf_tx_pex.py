# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Post-layout KPEX 2.5D CC ngspice verification of neelshin_rf_tx_top (IHP SG13G2).

import math
import os
import subprocess
import numpy as np

PDK_ROOT = os.environ.get("PDK_ROOT", "/foss/pdks")
PDK = os.environ.get("PDK", "ihp-sg13g2")
MODEL_DIR = os.path.join(PDK_ROOT, PDK, "libs.tech", "ngspice", "models")
PEX_SP = os.path.abspath("netlist/pex/neelshin_rf_tx_top_kpex_cc.spice")
OUT_DIR = "verification/rf_pex"
os.makedirs(OUT_DIR, exist_ok=True)

# EM-verified 3.30 nH (Q_diff = 14 @ 2.44 GHz) inductor3 model matching neelshin_rf_tx_core.sp
INDUCTOR3_MODEL = """
.subckt inductor3 la lc lb sub w=8u s=2.496u d=127.744u nr_r=4
L_p   la ind_p_i 1.0447n
R_sp  ind_p_i lc 1.744
L_n   lc ind_n_i 1.0447n
R_sn  ind_n_i lb 1.744
K_ind L_p L_n 0.65
.ends inductor3
"""


def run_case(tag, pvt, acq, trk, pa_pwr, vdd=1.2, mos="mos_tt", cap="cap_typ", res="res_typ", temp=27):
    pbits = [(pvt >> i) & 1 for i in range(6)]
    abits = [(acq >> i) & 1 for i in range(6)]
    tbits = [(trk >> i) & 1 for i in range(8)]
    p0, p1 = pa_pwr & 1, (pa_pwr >> 1) & 1
    out_dat = os.path.join(OUT_DIR, f"{tag}.dat")
    tb_sp = os.path.join(OUT_DIR, f"{tag}.sp")

    v_lines = []
    for i, b in enumerate(pbits):
        v_lines.append(f"V_p{i} pvt{i} 0 {vdd*b:.3f}")
    for i, b in enumerate(abits):
        v_lines.append(f"V_a{i} acq{i} 0 {vdd*b:.3f}")
    for i, b in enumerate(tbits):
        v_lines.append(f"V_t{i} trk{i} 0 {vdd*b:.3f}")
    v_str = "\n".join(v_lines)

    tb = f"""* NEELSHIN V1 Post-Layout PEX Verification ({tag})
.lib "{MODEL_DIR}/cornerMOSlv.lib" {mos}
.lib "{MODEL_DIR}/cornerCAP.lib" {cap}
.lib "{MODEL_DIR}/cornerRES.lib" {res}
{INDUCTOR3_MODEL}
.include "{PEX_SP}"
.temp {temp}

V_dco vdd_dco 0 {vdd}
V_pa  vdd_pa  0 {vdd}
V_den rf_dco_en 0 {vdd}
V_pen rf_pa_en  0 {vdd}
V_pp0 pa_pwr0   0 {vdd*p0:.3f}
V_pp1 pa_pwr1   0 {vdd*p1:.3f}
V_dth dco_dith  0 0
{v_str}

* Exact 34-port order from netlist/pex/neelshin_rf_tx_top_kpex_cc.spice (sub! = 0)
X_DUT acq0 acq1 acq2 acq3 acq4 acq5 clk_div4 dco_dith
+ pa_out_n pa_out_p pa_pwr0 pa_pwr1 pvt0 pvt1 pvt2 pvt3 pvt4 pvt5 rf_dco_en
+ rf_pa_en 0 tank_n tank_p trk0 trk1 trk2 trk3 trk4 trk5 trk6 trk7 vdd_dco
+ vdd_pa 0 neelshin_rf_tx_top

* Realistic load on /4 prescaler output (15 fF Gray counter input)
C_div_ld clk_div4 0 15f

* QFN-32 pad cap + 4th-order differential 2.52 GHz Butterworth matching/harmonic filter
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
        print(res_p.stdout[-1000:])
        print(res_p.stderr[-1500:])
        raise RuntimeError(f"ngspice failed for {tag}")

    d = np.loadtxt(out_dat, skiprows=1)
    t = d[:, 0]
    vtank = d[:, 1] - d[:, 2]
    vout = d[:, 3] - d[:, 4]
    vdiv4 = d[:, 5]
    idco = -d[:, 6]
    ipa = -d[:, 7]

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

    v1, v2, v3 = tone(f_osc * 1e6), tone(2 * f_osc * 1e6), tone(3 * f_osc * 1e6)
    pout_dbm = 10.0 * math.log10(max((v1 ** 2) / 200.0, 1e-15) / 1e-3)
    hd2 = 20.0 * math.log10(max(v2, 1e-12) / max(v1, 1e-12))
    hd3 = 20.0 * math.log10(max(v3, 1e-12) / max(v1, 1e-12))

    return {
        "tag": tag, "f_osc": f_osc, "f_div4": f_div4, "ratio": f_osc / f_div4 if f_div4 > 0 else 0.0,
        "p_dco": float(np.mean(idco[mask]) * vdd * 1e3), "p_pa": float(np.mean(ipa[mask]) * vdd * 1e3),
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
print("\n=== NEELSHIN V1 POST-LAYOUT PEX (KPEX 2.5D CC) SIGNOFF (IHP SG13G2) ===")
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
