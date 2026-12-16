# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: 6-bit ACQ + 8-bit TRK + 1-bit DITH PMOS varactor banks with MIM/RPPD attenuator on IHP SG13G2.

import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rf_layout_lib import SG13Builder, L_NWELL, L_PRBOUND


def build_var_row(b, x0, y0, bit_specs, x_bus_l):
    """Build a row of neelshin_var_cell instances.
    bit_specs: list of (pin_name, wv_um, lv_um, seg_ngs) where seg_ngs is a list of ng per segment.
    """
    yp = y0 + 10.0
    yn = y0 - 8.0
    y_tp = y0 + 2.4
    y_tn = y0 + 0.6
    y_ctrl_pin = y0 - 2.0
    y_ctrlb = yp + 3.2
    y_vdd = yp + 5.6
    y_vss = yn - 0.63

    cur_x = x0
    all_pmos = []
    ntaps, ptaps = [], []
    tp_xs, tn_xs = [], []
    ctrl_pins = {}

    ntaps.append(b.place_tap("ntap1", x0 - 5.5, yp + 0.2))
    ptaps.append(b.place_tap("ptap1", x0 - 5.5, yn + 0.2))
    last_ntap_x = x0 - 5.5

    for pin_name, wv, lv, seg_ngs in bit_specs:
        # Control inverter X_I (wp=0.8u, wn=0.4u, l=0.13u, ng=1)
        mp_i = b.place_mos("pmos", 0.8, 0.13, 1, cur_x, yp, gate_side="bot")
        mn_i = b.place_mos("nmos", 0.4, 0.13, 1, cur_x, yn, gate_side="top")
        all_pmos.append(mp_i)

        # Tie inverter power/ground to Metal4 rails
        b.via("Metal1", "Metal4", mp_i["S"][0], mp_i["S"][1], cols=2, rows=2)
        b.wire("Metal4", [mp_i["S"], (mp_i["S"][0], y_vdd)], 0.8)
        b.via("Metal1", "Metal4", mn_i["S"][0], mn_i["S"][1], cols=2, rows=2)
        b.wire("Metal4", [mn_i["S"], (mn_i["S"][0], y_vss)], 0.8)

        # Gate input CTRL: single vertical Metal3 line connecting mp_i["G"] and mn_i["G"]
        gx = mp_i["G"][0]
        b.via("Metal1", "Metal3", mp_i["G"][0], mp_i["G"][1], cols=2, rows=2)
        b.via("Metal1", "Metal3", mn_i["G"][0], mn_i["G"][1], cols=2, rows=2)
        b.wire("Metal3", [mp_i["G"], (gx, mn_i["G"][1]), mn_i["G"]], 0.44)
        ctrl_pins[pin_name] = (gx, y_ctrl_pin)

        # Drain output CTRL_B: vertical Metal3 lane to the right of inverter up to local y_ctrlb
        inv_xr = max(mp_i["bbox"][2], mn_i["bbox"][2])
        x_cb_inv = inv_xr + 1.35
        b.via("Metal1", "Metal3", mp_i["D"][0], mp_i["D"][1], cols=2, rows=2)
        b.wire("Metal3", [mp_i["D"], (x_cb_inv, mp_i["D"][1]), (x_cb_inv, y_ctrlb)], 0.44)
        b.via("Metal1", "Metal3", mn_i["D"][0], mn_i["D"][1], cols=2, rows=2)
        b.wire("Metal3", [mn_i["D"], (x_cb_inv, mn_i["D"][1]), (x_cb_inv, y_ctrlb)], 0.44)
        b.via("Metal2", "Metal3", x_cb_inv, y_ctrlb, cols=2, rows=2)
        cb_xs = [x_cb_inv]

        cur_x = x_cb_inv + 2.4

        # Place paired XM_vp and XM_vn PMOS varactor segments (S=D=ctrl_b, G=tp/tn, B=VDD_DCO)
        for seg_ng in seg_ngs:
            for y_tank, tank_list in ((y_tp, tp_xs), (y_tn, tn_xs)):
                if cur_x - last_ntap_x > 16.0:
                    ntaps.append(b.place_tap("ntap1", cur_x + 1.2, yp + 0.2))
                    ptaps.append(b.place_tap("ptap1", cur_x + 1.2, yn + 0.2))
                    last_ntap_x = cur_x + 1.2
                    cur_x += 5.2

                mv_p = b.place_mos("pmos", wv * seg_ng, lv, seg_ng, cur_x, yp, gate_side="bot")
                all_pmos.append(mv_p)

                # Gate drops DOWN on Metal3 to horizontal Metal2 tank bus
                b.via("Metal1", "Metal3", mv_p["G"][0], mv_p["G"][1], cols=2, rows=2)
                b.wire("Metal3", [mv_p["G"], (mv_p["G"][0], y_tank)], 0.44)
                b.via("Metal2", "Metal3", mv_p["G"][0], y_tank, cols=2, rows=2)
                tank_list.append(mv_p["G"][0])

                # S and D go UP on Metal3 to local ctrl_b Metal2 bar at y_ctrlb (zero crossing with G)
                xs_d = mv_p["D"][0]
                b.via("Metal1", "Metal3", mv_p["S"][0], mv_p["S"][1], cols=2, rows=2)
                b.via("Metal1", "Metal3", mv_p["D"][0], mv_p["D"][1], cols=2, rows=2)
                if abs(mv_p["S"][0] - xs_d) > 1e-3:
                    b.wire("Metal3", [mv_p["S"], (mv_p["S"][0], mv_p["D"][1]), mv_p["D"], (xs_d, y_ctrlb)], 0.62)
                else:
                    b.wire("Metal3", [mv_p["S"], mv_p["D"], (xs_d, y_ctrlb)], 0.44)
                b.via("Metal2", "Metal3", xs_d, y_ctrlb, cols=2, rows=2)
                cb_xs.append(xs_d)

                cur_x = mv_p["bbox"][2] + 1.6

        # Connect this bit's local ctrl_b segment on Metal2
        b.wire("Metal2", [(min(cb_xs), y_ctrlb), (max(cb_xs), y_ctrlb)], 0.44)
        cur_x += 1.2

    ntaps.append(b.place_tap("ntap1", cur_x + 1.8, yp + 0.2))
    ptaps.append(b.place_tap("ptap1", cur_x + 1.8, yn + 0.2))

    # Continuous NWell across the row with generous NBL.a margin
    nwells = [m["nwell"] for m in all_pmos + ntaps]
    b.box(L_NWELL,
          min(w[0] for w in nwells) - 0.5, min(w[1] for w in nwells) - 0.3,
          max(w[2] for w in nwells) + 0.5, max(w[3] for w in nwells) + 0.3)

    # Row-wide Metal2 tank buses extending to x_bus_l
    b.wire("Metal2", [(x_bus_l, y_tp), (max(tp_xs), y_tp)], 0.6)
    b.wire("Metal2", [(x_bus_l, y_tn), (max(tn_xs), y_tn)], 0.6)

    # Tie all row taps to Metal4 VDD_DCO / VSS rails
    x_rail_l = x0 - 6.5
    x_rail_r = cur_x + 3.8
    for t in ntaps:
        b.via("Metal1", "Metal4", t["M1"][0], t["M1"][1], cols=2, rows=2)
        b.wire("Metal4", [t["M1"], (t["M1"][0], y_vdd)], 0.8)
    for t in ptaps:
        b.via("Metal1", "Metal4", t["M1"][0], t["M1"][1], cols=2, rows=2)
        b.wire("Metal4", [t["M1"], (t["M1"][0], y_vss)], 0.8)

    return {
        "y_tp": y_tp, "y_tn": y_tn,
        "y_vdd": y_vdd, "y_vss": y_vss,
        "x_rail_l": x_rail_l, "x_rail_r": x_rail_r,
        "ctrl_pins": ctrl_pins,
    }


b = SG13Builder("neelshin_dco_var_banks")

X_BUS_L = -10.0

# Row 0: 6-bit ACQ bank (wv=0.45u, lv=0.22u, mv=1..32)
acq_specs = [
    ("ACQ0", 0.45, 0.22, [1]),
    ("ACQ1", 0.45, 0.22, [2]),
    ("ACQ2", 0.45, 0.22, [4]),
    ("ACQ3", 0.45, 0.22, [8]),
    ("ACQ4", 0.45, 0.22, [16]),
    ("ACQ5", 0.45, 0.22, [32]),
]
r0 = build_var_row(b, 0.0, 0.0, acq_specs, x_bus_l=X_BUS_L)

# Row 1: DCO_DITH + TRK0..TRK5 (wv=0.20u, lv=0.13u, mv=1, 1..32)
trk_lo_specs = [
    ("DCO_DITH", 0.20, 0.13, [1]),
    ("TRK0",     0.20, 0.13, [1]),
    ("TRK1",     0.20, 0.13, [2]),
    ("TRK2",     0.20, 0.13, [4]),
    ("TRK3",     0.20, 0.13, [8]),
    ("TRK4",     0.20, 0.13, [16]),
    ("TRK5",     0.20, 0.13, [32]),
]
r1 = build_var_row(b, 0.0, 27.0, trk_lo_specs, x_bus_l=X_BUS_L)

# Row 2: TRK6 (2x32)
r2 = build_var_row(b, 0.0, 54.0, [("TRK6", 0.20, 0.13, [32, 32])], x_bus_l=X_BUS_L)

# Row 3: TRK7 (4x32)
r3 = build_var_row(b, 0.0, 81.0, [("TRK7", 0.20, 0.13, [32, 32, 32, 32])], x_bus_l=X_BUS_L)

all_rows = [r0, r1, r2, r3]
x_rail_l = min(r["x_rail_l"] for r in all_rows)
x_rail_r = max(r["x_rail_r"] for r in all_rows)

# Continuous horizontal Metal4 rails + right-side vertical Metal5 VDD_DCO / VSS trunks
x_vdd_trunk = x_rail_r + 4.0
x_vss_trunk = x_rail_r + 9.0
for r in all_rows:
    b.wire("Metal4", [(x_rail_l, r["y_vdd"]), (x_vdd_trunk, r["y_vdd"])], 1.6)
    b.via("Metal4", "Metal5", x_vdd_trunk, r["y_vdd"], cols=3, rows=3)
    b.wire("Metal4", [(x_rail_l, r["y_vss"]), (x_vss_trunk, r["y_vss"])], 1.6)
    b.via("Metal4", "Metal5", x_vss_trunk, r["y_vss"], cols=3, rows=3)

vdd_ys = [r["y_vdd"] for r in all_rows]
vss_ys = [r["y_vss"] for r in all_rows]
b.wire("Metal5", [(x_vdd_trunk, min(vdd_ys)), (x_vdd_trunk, max(vdd_ys))], 2.4)
b.wire("Metal5", [(x_vss_trunk, min(vss_ys)), (x_vss_trunk, max(vss_ys))], 2.4)

# TRK attenuation network placed cleanly to the left (x <= -18)
r_trk_p = b.place_rppd(0.5, 40.0, -20.0, 20.0)
r_trk_n = b.place_rppd(0.5, 40.0, -26.0, 20.0)
c_trk_p = b.place_cmim(6.5, 6.5, -42.0, 46.0)
c_trk_n = b.place_cmim(6.5, 6.5, -42.0, 30.0)

# Vertical Metal5 trunks for trk_p (x=-10.0) and trk_n (x=-12.5) connecting Row 1 and Row 2
b.via("Metal2", "Metal5", -10.0, r1["y_tp"], cols=2, rows=2)
b.via("Metal2", "Metal5", -10.0, r2["y_tp"], cols=2, rows=2)
b.wire("Metal5", [(-10.0, r1["y_tp"]), (-10.0, r2["y_tp"])], 0.8)

b.wire("Metal2", [(-12.5, r1["y_tn"]), (-10.0, r1["y_tn"])], 0.6)
b.wire("Metal2", [(-12.5, r2["y_tn"]), (-10.0, r2["y_tn"])], 0.6)
b.via("Metal2", "Metal5", -12.5, r1["y_tn"], cols=2, rows=2)
b.via("Metal2", "Metal5", -12.5, r2["y_tn"], cols=2, rows=2)
b.wire("Metal5", [(-12.5, r1["y_tn"]), (-12.5, r2["y_tn"])], 0.8)

# Connect C_trk_p BOT_E + R_trk_p["B"] -> trk_p trunk (x=-10.0) via Metal2-H / Metal3-V
x_cp = c_trk_p["BOT_E"][0] + 2.0
b.wire("Metal5", [c_trk_p["BOT_E"], (x_cp, c_trk_p["BOT_E"][1])], 0.8)
b.via("Metal3", "Metal5", x_cp, c_trk_p["BOT_E"][1], cols=2, rows=2)
b.wire("Metal3", [(x_cp, c_trk_p["BOT_E"][1]), (x_cp, r1["y_tp"] + 14.0)], 0.5)
b.via("Metal2", "Metal3", x_cp, r1["y_tp"] + 14.0, cols=2, rows=2)
b.via("Metal1", "Metal3", r_trk_p["B"][0], r_trk_p["B"][1], cols=2, rows=2)
b.wire("Metal3", [r_trk_p["B"], (r_trk_p["B"][0], r1["y_tp"] + 14.0)], 0.5)
b.via("Metal2", "Metal3", r_trk_p["B"][0], r1["y_tp"] + 14.0, cols=2, rows=2)
b.wire("Metal2", [(x_cp, r1["y_tp"] + 14.0), (-10.0, r1["y_tp"] + 14.0)], 0.5)
b.via("Metal2", "Metal5", -10.0, r1["y_tp"] + 14.0, cols=2, rows=2)

# Connect C_trk_n BOT_E + R_trk_n["B"] -> trk_n trunk (x=-12.5) via Metal2-H / Metal3-V
x_cn = c_trk_n["BOT_E"][0] + 2.0
b.wire("Metal5", [c_trk_n["BOT_E"], (x_cn, c_trk_n["BOT_E"][1])], 0.8)
b.via("Metal3", "Metal5", x_cn, c_trk_n["BOT_E"][1], cols=2, rows=2)
b.wire("Metal3", [(x_cn, c_trk_n["BOT_E"][1]), (x_cn, r1["y_tn"] + 2.0)], 0.5)
b.via("Metal2", "Metal3", x_cn, r1["y_tn"] + 2.0, cols=2, rows=2)
b.via("Metal1", "Metal3", r_trk_n["B"][0], r_trk_n["B"][1], cols=2, rows=2)
b.wire("Metal3", [r_trk_n["B"], (r_trk_n["B"][0], r1["y_tn"] + 2.0)], 0.5)
b.via("Metal2", "Metal3", r_trk_n["B"][0], r1["y_tn"] + 2.0, cols=2, rows=2)
b.wire("Metal2", [(x_cn, r1["y_tn"] + 2.0), (-12.5, r1["y_tn"] + 2.0)], 0.5)
b.via("Metal2", "Metal5", -12.5, r1["y_tn"] + 2.0, cols=2, rows=2)

# Connect R_trk_p["A"] + R_trk_n["A"] -> VCT pin on Metal2
y_vct = r_trk_p["A"][1] - 2.0
for rp in (r_trk_p, r_trk_n):
    b.via("Metal1", "Metal2", rp["A"][0], rp["A"][1], cols=2, rows=2)
    b.wire("Metal2", [rp["A"], (rp["A"][0], y_vct)], 0.6)
b.wire("Metal2", [(r_trk_n["A"][0], y_vct), (r_trk_p["A"][0], y_vct)], 0.6)
b.pin("Metal2", "VCT", 0.5 * (r_trk_n["A"][0] + r_trk_p["A"][0]), y_vct, size_um=1.0)

# Connect C_trk_p["TOP"] -> Row 0 TANK_P and C_trk_n["TOP"] -> Row 0 TANK_N on TopMetal1 (clear of MIM plates)
x_tp_drop = -55.0
x_tn_drop = -50.0
b.wire("TopMetal1", [c_trk_p["TOP"], (x_tp_drop, c_trk_p["TOP"][1]), (x_tp_drop, r0["y_tp"])], 2.0)
b.via("Metal2", "TopMetal1", x_tp_drop, r0["y_tp"], cols=2, rows=2)
b.wire("Metal2", [(x_tp_drop, r0["y_tp"]), (X_BUS_L, r0["y_tp"])], 0.8)

b.wire("TopMetal1", [c_trk_n["TOP"], (x_tn_drop, c_trk_n["TOP"][1]), (x_tn_drop, r0["y_tn"])], 2.0)
b.via("Metal2", "TopMetal1", x_tn_drop, r0["y_tn"], cols=2, rows=2)
b.wire("Metal2", [(x_tn_drop, r0["y_tn"]), (X_BUS_L, r0["y_tn"])], 0.8)

# Extend trk_p (-10.0) and trk_n (-12.5) Metal5 trunks to Row 3
b.via("Metal2", "Metal5", -10.0, r3["y_tp"], cols=2, rows=2)
b.wire("Metal5", [(-10.0, r2["y_tp"]), (-10.0, r3["y_tp"])], 0.8)
b.wire("Metal2", [(-12.5, r3["y_tn"]), (X_BUS_L, r3["y_tn"])], 0.6)
b.via("Metal2", "Metal5", -12.5, r3["y_tn"], cols=2, rows=2)
b.wire("Metal5", [(-12.5, r2["y_tn"]), (-12.5, r3["y_tn"])], 0.8)

# Top-level Pins (uppercase to match SPICE strict LVS)
b.pin("TopMetal1", "TANK_P", x_tp_drop, c_trk_p["TOP"][1], size_um=2.0)
b.pin("TopMetal1", "TANK_N", x_tn_drop, c_trk_n["TOP"][1], size_um=2.0)
b.pin("Metal5", "VDD_DCO", x_vdd_trunk, 0.5 * (min(vdd_ys) + max(vdd_ys)), size_um=2.4)
b.pin("Metal5", "VSS",     x_vss_trunk, 0.5 * (min(vss_ys) + max(vss_ys)), size_um=2.4)

for r in all_rows:
    for pname, pt in r["ctrl_pins"].items():
        b.pin("Metal3", pname, pt[0], pt[1], size_um=0.6)

bb = b.top.dbbox()
b.box(L_PRBOUND, bb.left - 1.5, bb.bottom - 1.5, bb.right + 1.5, bb.top + 1.5)

out_gds = "layout/neelshin_dco_var_banks.gds"
b.ly.write(out_gds)
print(f"[PASS] Wrote {out_gds} ({bb.width():.1f} um x {bb.height():.1f} um)")
