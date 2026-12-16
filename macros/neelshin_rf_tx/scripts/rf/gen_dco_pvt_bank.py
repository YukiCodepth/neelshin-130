# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: 6-bit PVT coarse switched-MIM bank (PVT0..PVT5) on IHP SG13G2.

import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rf_layout_lib import SG13Builder, L_NWELL, L_PRBOUND


def place_cmim_subarray(b, x_cap_l, y_rows, n_cols, pitch=6.0):
    """Place a 1-row or 2-row grid of 3.6u x 3.6u cap_cmim units and strap TOP (TM1) and BOT (M5)."""
    top_pts_l, top_pts_r, bot_pts_l = [], [], []
    x_max_r = x_cap_l
    for yr in y_rows:
        row_caps = []
        for c in range(n_cols):
            cm = b.place_cmim(3.6, 3.6, x_cap_l + c * pitch, yr)
            row_caps.append(cm)
            x_max_r = max(x_max_r, cm["bbox"][2])
        if len(row_caps) >= 2:
            b.wire("TopMetal1", [row_caps[0]["TOP"], row_caps[-1]["TOP"]], 2.0)
            b.wire("Metal5", [row_caps[0]["BOT_W"], row_caps[-1]["BOT_E"]], 0.8)
        top_pts_l.append(row_caps[0]["TOP"])
        top_pts_r.append(row_caps[-1]["TOP"])
        bot_pts_l.append(row_caps[0]["BOT_W"])
    return top_pts_l, top_pts_r, bot_pts_l, x_max_r


def build_pvt_row(b, bit_idx, y0, mcap, sw_segs, x_vdd_tr, x_vss_tr, x_tank_n, x_cap_l, x_tank_p):
    """Build one PVT bit row: X_IP + XM_bp/bn + XM_sw + XR_p/n + XC_p/n."""
    yp = y0 + 12.0
    yn = y0 - 8.0
    y_ctrlb = y0 + 3.6
    y_midn = y0 + 1.4
    y_midp = y0 - 0.8
    y_pin = y0 + 6.0

    # Left-side RPPD bias resistors (0.5u x 30u)
    rp = b.place_rppd(0.5, 30.0, -14.0, y0 - 11.0)
    rn = b.place_rppd(0.5, 30.0, -20.0, y0 - 11.0)

    # Control inverter X_IP (wp=1.0u, wn=0.5u, l=0.13u, ng=1)
    mp_i = b.place_mos("pmos", 1.0, 0.13, 1, 0.0, yp, gate_side="bot")
    mn_i = b.place_mos("nmos", 0.5, 0.13, 1, 0.0, yn, gate_side="top")

    # Pull-up bias PMOS XM_bp and XM_bn (w=0.6u, l=0.5u, ng=1)
    mp_bp = b.place_mos("pmos", 0.6, 0.50, 1, 5.5, yp, gate_side="bot")
    mp_bn = b.place_mos("pmos", 0.6, 0.50, 1, 11.0, yp, gate_side="bot")

    # RF NMOS switch XM_sw (1 segment for PVT0..4, 2 parallel ng=32 segments for PVT5)
    sw_mos = []
    ptaps = [
        b.place_tap("ptap1", -6.0, yn + 0.2),
        b.place_tap("ptap1", 11.5, yn + 0.2),
    ]
    cur_sw_x = 17.5
    for idx_s, (w_seg, ng_seg) in enumerate(sw_segs):
        ms = b.place_mos("nmos", w_seg, 0.13, ng_seg, cur_sw_x, yn, gate_side="top")
        sw_mos.append(ms)
        cur_sw_x = ms["bbox"][2] + 3.5
        if idx_s < len(sw_segs) - 1:
            ptaps.append(b.place_tap("ptap1", cur_sw_x, yn + 0.2))
            cur_sw_x += 5.0

    nt_l = b.place_tap("ntap1", -6.0, yp + 0.5)
    nt_m = b.place_tap("ntap1", 17.5, yp + 0.5)
    nt_r = b.place_tap("ntap1", max(mp_bn["bbox"][2], cur_sw_x), yp + 0.5)
    ptaps.append(b.place_tap("ptap1", max(mp_bn["bbox"][2], cur_sw_x), yn + 0.2))

    # Continuous NWell with generous NBL.a margin
    nwells = [m["nwell"] for m in (mp_i, mp_bp, mp_bn, nt_l, nt_m, nt_r)]
    b.box(L_NWELL,
          min(w[0] for w in nwells) - 0.5, min(w[1] for w in nwells) - 0.3,
          max(w[2] for w in nwells) + 0.5, max(w[3] for w in nwells) + 0.3)

    # Row Metal4 VDD_DCO / VSS rails extending to vertical Metal5 trunks
    y_vdd = mp_i["S"][1]
    y_vss = mn_i["S"][1]
    x_rail_l = -23.0
    b.wire("Metal4", [(x_rail_l, y_vdd), (x_vdd_tr, y_vdd)], 1.6)
    b.wire("Metal4", [(x_rail_l, y_vss), (x_vss_tr, y_vss)], 1.6)

    for pt in (mp_i["S"], mp_bp["S"], mp_bn["S"], nt_l["M1"], nt_m["M1"], nt_r["M1"]):
        b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal4", [pt, (pt[0], y_vdd)], 0.8)
    for pt in [mn_i["S"], rp["A"], rn["A"]] + [t["M1"] for t in ptaps]:
        b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal4", [pt, (pt[0], y_vss)], 0.8)

    # PVTk input pin on Metal3 bridging mp_i["G"] and mn_i["G"]
    gx = mp_i["G"][0]
    b.via("Metal1", "Metal3", mp_i["G"][0], mp_i["G"][1], cols=2, rows=2)
    b.via("Metal1", "Metal3", mn_i["G"][0], mn_i["G"][1], cols=2, rows=2)
    b.wire("Metal3", [mp_i["G"], (gx, mn_i["G"][1]), mn_i["G"]], 0.44)
    pin_pt = (gx, y_pin)

    # ctrl_b net (Metal2 at y_ctrlb): X_IP out -> mp_bp["G"], mp_bn["G"], sw_mos[]["G"]
    x_inv_d = max(mp_i["bbox"][2], mn_i["bbox"][2]) + 1.4
    cb_xs = [x_inv_d, mp_bp["G"][0], mp_bn["G"][0]]
    for pt in (mp_i["D"], mn_i["D"]):
        b.via("Metal1", "Metal3", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal3", [pt, (x_inv_d, pt[1]), (x_inv_d, y_ctrlb)], 0.44)
    b.via("Metal2", "Metal3", x_inv_d, y_ctrlb, cols=2, rows=2)

    for pt in (mp_bp["G"], mp_bn["G"]):
        b.via("Metal1", "Metal3", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal3", [pt, (pt[0], y_ctrlb)], 0.44)
        b.via("Metal2", "Metal3", pt[0], y_ctrlb, cols=2, rows=2)

    for ms in sw_mos:
        b.via("Metal1", "Metal3", ms["G"][0], ms["G"][1], cols=2, rows=2)
        b.wire("Metal3", [ms["G"], (ms["G"][0], y_ctrlb)], 0.44)
        b.via("Metal2", "Metal3", ms["G"][0], y_ctrlb, cols=2, rows=2)
        cb_xs.append(ms["G"][0])
    b.wire("Metal2", [(min(cb_xs), y_ctrlb), (max(cb_xs), y_ctrlb)], 0.44)

    # mid_p net (Metal2 at y_midp): XR_p["B"] <-> mp_bp["D"] <-> sw_mos[]["S"] <-> XC_p BOT (x=x_cap_l-3.5)
    x_midp_v = x_cap_l - 3.5
    x_bp_d = mp_bp["bbox"][2] + 1.4
    b.via("Metal1", "Metal3", rp["B"][0], rp["B"][1], cols=2, rows=2)
    b.wire("Metal3", [rp["B"], (rp["B"][0], y_midp)], 0.44)
    b.via("Metal2", "Metal3", rp["B"][0], y_midp, cols=2, rows=2)

    b.via("Metal1", "Metal3", mp_bp["D"][0], mp_bp["D"][1], cols=2, rows=2)
    b.wire("Metal3", [mp_bp["D"], (x_bp_d, mp_bp["D"][1]), (x_bp_d, y_midp)], 0.44)
    b.via("Metal2", "Metal3", x_bp_d, y_midp, cols=2, rows=2)

    for ms in sw_mos:
        x_sw_s = ms["bbox"][0] - 1.4
        b.via("Metal1", "Metal3", ms["S"][0], ms["S"][1], cols=2, rows=2)
        b.wire("Metal3", [ms["S"], (x_sw_s, ms["S"][1]), (x_sw_s, y_midp)], 0.6)
        b.via("Metal2", "Metal3", x_sw_s, y_midp, cols=2, rows=2)

    b.wire("Metal2", [(rp["B"][0], y_midp), (x_midp_v, y_midp)], 0.6)
    b.via("Metal2", "Metal5", x_midp_v, y_midp, cols=2, rows=2)

    # mid_n net (Metal2 at y_midn): XR_n["B"] <-> mp_bn["D"] <-> sw_mos[]["D"] <-> XC_n BOT (x=x_cap_l-1.5)
    x_midn_v = x_cap_l - 1.5
    x_bn_d = mp_bn["bbox"][2] + 1.4
    b.via("Metal1", "Metal3", rn["B"][0], rn["B"][1], cols=2, rows=2)
    b.wire("Metal3", [rn["B"], (rn["B"][0], y_midn)], 0.44)
    b.via("Metal2", "Metal3", rn["B"][0], y_midn, cols=2, rows=2)

    b.via("Metal1", "Metal3", mp_bn["D"][0], mp_bn["D"][1], cols=2, rows=2)
    b.wire("Metal3", [mp_bn["D"], (x_bn_d, mp_bn["D"][1]), (x_bn_d, y_midn)], 0.44)
    b.via("Metal2", "Metal3", x_bn_d, y_midn, cols=2, rows=2)

    for ms in sw_mos:
        x_sw_d = ms["bbox"][2] + 1.4
        b.via("Metal1", "Metal3", ms["D"][0], ms["D"][1], cols=2, rows=2)
        b.wire("Metal3", [ms["D"], (x_sw_d, ms["D"][1]), (x_sw_d, y_midn)], 0.6)
        b.via("Metal2", "Metal3", x_sw_d, y_midn, cols=2, rows=2)

    b.wire("Metal2", [(rn["B"][0], y_midn), (x_midn_v, y_midn)], 0.6)
    b.via("Metal2", "Metal5", x_midn_v, y_midn, cols=2, rows=2)

    # Unit MIM sub-arrays for XC_p (upper) and XC_n (lower)
    if mcap <= 4:
        p_yrows, n_yrows, n_cols = [y0 + 14.0], [y0 - 4.0], mcap
    else:
        p_yrows, n_yrows, n_cols = [y0 + 14.0, y0 + 21.5], [y0 - 4.0, y0 + 3.5], mcap // 2

    _, p_top_r, p_bot_l, _ = place_cmim_subarray(b, x_cap_l, p_yrows, n_cols)
    n_top_l, _, n_bot_l, _ = place_cmim_subarray(b, x_cap_l, n_yrows, n_cols)

    # Connect XC_p TOP right to TANK_P vertical TopMetal1 trunk (x_tank_p)
    for pt in p_top_r:
        b.wire("TopMetal1", [pt, (x_tank_p, pt[1])], 2.0)
    # Connect XC_n TOP left to TANK_N vertical TopMetal1 trunk (x_tank_n)
    for pt in n_top_l:
        b.wire("TopMetal1", [(x_tank_n, pt[1]), pt], 2.0)

    # Connect XC_p BOT left to x_midp_v (outer M5 lane, down to y_midp)
    for pt in p_bot_l:
        b.wire("Metal5", [(x_midp_v, pt[1]), pt], 0.8)
    b.wire("Metal5", [(x_midp_v, y_midp), (x_midp_v, max(p[1] for p in p_bot_l))], 0.8)

    # Connect XC_n BOT left to x_midn_v (inner M5 lane, to y_midn)
    for pt in n_bot_l:
        b.wire("Metal5", [(x_midn_v, pt[1]), pt], 0.8)
    ys_n = [y_midn] + [p[1] for p in n_bot_l]
    b.wire("Metal5", [(x_midn_v, min(ys_n)), (x_midn_v, max(ys_n))], 0.8)

    return {
        "y_vdd": y_vdd,
        "y_vss": y_vss,
        "pin_name": f"PVT{bit_idx}",
        "pin_pt": pin_pt,
        "tp_ys": [p[1] for p in p_top_r],
        "tn_ys": [p[1] for p in n_top_l],
    }


b = SG13Builder("neelshin_dco_pvt_bank")

ROW_PITCH = 38.5
X_VDD_TR = 66.0
X_VSS_TR = 71.0
X_TANK_N = 78.0
X_CAP_L = 85.0
X_TANK_P = X_CAP_L + 16 * 6.0 + 4.0  # clear of 16-col PVT5 array

bit_cfg = [
    (0, 1,  [(4.0, 2)]),
    (1, 2,  [(8.0, 4)]),
    (2, 4,  [(16.0, 8)]),
    (3, 8,  [(32.0, 16)]),
    (4, 16, [(64.0, 32)]),
    (5, 32, [(64.0, 32), (64.0, 32)]),
]

rows = []
for bit_idx, mcap, sw_segs in bit_cfg:
    rows.append(build_pvt_row(
        b, bit_idx, bit_idx * ROW_PITCH, mcap, sw_segs,
        X_VDD_TR, X_VSS_TR, X_TANK_N, X_CAP_L, X_TANK_P
    ))

# Vertical Metal5 VDD_DCO and VSS trunks
vdd_ys = [r["y_vdd"] for r in rows]
vss_ys = [r["y_vss"] for r in rows]
for y in vdd_ys:
    b.via("Metal4", "Metal5", X_VDD_TR, y, cols=3, rows=3)
b.wire("Metal5", [(X_VDD_TR, min(vdd_ys)), (X_VDD_TR, max(vdd_ys))], 2.4)

for y in vss_ys:
    b.via("Metal4", "Metal5", X_VSS_TR, y, cols=3, rows=3)
b.wire("Metal5", [(X_VSS_TR, min(vss_ys)), (X_VSS_TR, max(vss_ys))], 2.4)

# Vertical TopMetal1 TANK_P (right) and TANK_N (left) trunks
all_tp_ys = [y for r in rows for y in r["tp_ys"]]
all_tn_ys = [y for r in rows for y in r["tn_ys"]]
b.wire("TopMetal1", [(X_TANK_P, min(all_tp_ys)), (X_TANK_P, max(all_tp_ys))], 2.4)
b.wire("TopMetal1", [(X_TANK_N, min(all_tn_ys)), (X_TANK_N, max(all_tn_ys))], 2.4)

# Top-level Pins (uppercase to match SPICE strict LVS)
b.pin("TopMetal1", "TANK_P",  X_TANK_P, 0.5 * (min(all_tp_ys) + max(all_tp_ys)), size_um=2.4)
b.pin("TopMetal1", "TANK_N",  X_TANK_N, 0.5 * (min(all_tn_ys) + max(all_tn_ys)), size_um=2.4)
b.pin("Metal5",    "VDD_DCO", X_VDD_TR, 0.5 * (min(vdd_ys) + max(vdd_ys)),       size_um=2.4)
b.pin("Metal5",    "VSS",     X_VSS_TR, 0.5 * (min(vss_ys) + max(vss_ys)),       size_um=2.4)
for r in rows:
    b.pin("Metal3", r["pin_name"], r["pin_pt"][0], r["pin_pt"][1], size_um=0.6)

bb = b.top.dbbox()
b.box(L_PRBOUND, bb.left - 1.5, bb.bottom - 1.5, bb.right + 1.5, bb.top + 1.5)

out_gds = "layout/neelshin_dco_pvt_bank.gds"
b.ly.write(out_gds)
print(f"[PASS] Wrote {out_gds} ({bb.width():.1f} um x {bb.height():.1f} um)")
