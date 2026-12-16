# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: 2.4 GHz /4 TSPC prescaler (2x Stage-1 + 1x Stage-2 Yuan-Svensson) on IHP SG13G2.

import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rf_layout_lib import SG13Builder, L_NWELL, L_PRBOUND


def route_channel_net(b, endpoints, y_m2, w_m2=0.44, w_m3=0.44):
    """Connect (pt_xy, x_drop) endpoints via M1->M3 jogs to a dedicated horizontal M2 track at y_m2."""
    xs = []
    for pt, x_drop in endpoints:
        b.via("Metal1", "Metal3", pt[0], pt[1], cols=2, rows=2)
        if abs(x_drop - pt[0]) > 1e-3:
            b.wire("Metal3", [pt, (x_drop, pt[1]), (x_drop, y_m2)], w_m3)
        else:
            b.wire("Metal3", [pt, (x_drop, y_m2)], w_m3)
        b.via("Metal2", "Metal3", x_drop, y_m2, cols=2, rows=2)
        xs.append(x_drop)
    if len(xs) >= 2:
        b.wire("Metal2", [(min(xs), y_m2), (max(xs), y_m2)], w_m2)
    return min(xs), max(xs)


def build_tspc_div2(b, x0, scale=1, ng=1, pitch=6.4, mid_tap=False):
    """Build one 9T Yuan-Svensson TSPC /2 stage + static inverter buffer starting at x0."""
    yp = 9.5
    yn = -7.5

    # PMOS row (5 devices, gate_side="bot")
    mp1 = b.place_mos("pmos", 1.6 * scale, 0.13, ng, x0 + 0 * pitch, yp, gate_side="bot")
    mp2 = b.place_mos("pmos", 1.6 * scale, 0.13, ng, x0 + 1 * pitch, yp, gate_side="bot")
    mp3 = b.place_mos("pmos", 1.6 * scale, 0.13, ng, x0 + 2 * pitch, yp, gate_side="bot")
    mp4 = b.place_mos("pmos", 1.6 * scale, 0.13, ng, x0 + 3 * pitch, yp, gate_side="bot")
    mbp = b.place_mos("pmos", 2.4 * scale, 0.13, ng, x0 + 4 * pitch, yp, gate_side="bot")

    ntaps = [b.place_tap("ntap1", x0 - 6.0, yp + 0.5)]
    if mid_tap:
        ntaps.append(b.place_tap("ntap1", x0 + 2 * pitch + 4.8, yp + 0.5))
    ntaps.append(b.place_tap("ntap1", x0 + 5 * pitch + 1.0, yp + 0.5))

    nwells = [m["nwell"] for m in [mp1, mp2, mp3, mp4, mbp] + ntaps]
    b.box(L_NWELL,
          min(w[0] for w in nwells) - 0.5, min(w[1] for w in nwells) - 0.3,
          max(w[2] for w in nwells) + 0.5, max(w[3] for w in nwells) + 0.3)

    # NMOS row (6 devices, gate_side="top")
    mn1 = b.place_mos("nmos", 0.8 * scale, 0.13, ng, x0 + 0 * pitch, yn, gate_side="top")
    mn3 = b.place_mos("nmos", 1.2 * scale, 0.13, ng, x0 + 1 * pitch, yn, gate_side="top")
    mn2 = b.place_mos("nmos", 1.2 * scale, 0.13, ng, x0 + 2 * pitch, yn, gate_side="top")
    mn5 = b.place_mos("nmos", 1.2 * scale, 0.13, ng, x0 + 3 * pitch, yn, gate_side="top")
    mn4 = b.place_mos("nmos", 1.2 * scale, 0.13, ng, x0 + 4 * pitch, yn, gate_side="top")
    mbn = b.place_mos("nmos", 1.2 * scale, 0.13, ng, x0 + 5 * pitch, yn, gate_side="top")

    ptaps = [b.place_tap("ptap1", x0 - 4.8, yn + 0.2)]
    if mid_tap:
        ptaps.append(b.place_tap("ptap1", x0 + 2 * pitch + 4.8, yn + 0.2))
    ptaps.append(b.place_tap("ptap1", x0 + 6 * pitch + 0.8, yn + 0.2))

    # Disjoint M3 vertical drop lanes per column (M3.b-safe for both ng=1 and ng=2)
    if ng == 1:
        def s_lane(k):  return x0 + k * pitch - 1.15
        def pg_lane(k): return x0 + k * pitch + 0.15
        def ng_lane(k): return x0 + k * pitch + 1.30
        def pd_lane(k): return x0 + k * pitch + 2.45
        def nd_lane(k): return x0 + k * pitch + 3.60
    else:
        pg_off = mp1["G"][0] - x0
        def s_lane(k):  return x0 + k * pitch - 1.15
        def pg_lane(k): return x0 + k * pitch + pg_off
        def ng_lane(k): return x0 + k * pitch + 1.95
        def pd_lane(k): return x0 + k * pitch + 3.15
        def nd_lane(k): return x0 + k * pitch + 4.35

    clk_x0, _ = route_channel_net(b, [
        (mp2["G"], pg_lane(1)),
        (mp3["G"], pg_lane(2)),
        (mn2["G"], ng_lane(2)),
        (mn4["G"], ng_lane(4)),
    ], y_m2=4.9)

    route_channel_net(b, [
        (mp1["G"], pg_lane(0)),
        (mn1["G"], ng_lane(0)),
        (mp4["D"], pd_lane(3)),
        (mn4["D"], nd_lane(4)),
        (mbp["G"], pg_lane(4)),
        (mbn["G"], ng_lane(5)),
    ], y_m2=3.5)

    route_channel_net(b, [
        (mp2["D"], pd_lane(1)),
        (mn1["D"], nd_lane(0)),
        (mn3["G"], ng_lane(1)),
    ], y_m2=2.1)

    route_channel_net(b, [
        (mp3["D"], pd_lane(2)),
        (mn2["D"], nd_lane(2)),
        (mp4["G"], pg_lane(3)),
        (mn5["G"], ng_lane(3)),
    ], y_m2=0.7)

    _, out_x1 = route_channel_net(b, [
        (mbp["D"], pd_lane(4)),
        (mbn["D"], nd_lane(5)),
    ], y_m2=-0.7)

    route_channel_net(b, [
        (mp1["D"], pd_lane(0)),
        (mp2["S"], s_lane(1)),
    ], y_m2=6.3)

    route_channel_net(b, [
        (mn3["D"], nd_lane(1)),
        (mn2["S"], s_lane(2)),
    ], y_m2=-2.0)

    route_channel_net(b, [
        (mn5["D"], nd_lane(3)),
        (mn4["S"], s_lane(4)),
    ], y_m2=-3.3)

    y_vdd = mp1["S"][1]
    y_vss = mn1["S"][1]
    for pt in [mp1["S"], mp3["S"], mp4["S"], mbp["S"]] + [t["M1"] for t in ntaps]:
        b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal4", [pt, (pt[0], y_vdd)], 0.8)
    for pt in [mn1["S"], mn3["S"], mn5["S"], mbn["S"]] + [t["M1"] for t in ptaps]:
        b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal4", [pt, (pt[0], y_vss)], 0.8)

    return {
        "clk_in": (clk_x0, 4.9),
        "out":    (out_x1, -0.7),
        "y_vdd":  y_vdd,
        "y_vss":  y_vss,
        "x_min":  x0 - 6.8,
        "x_max":  x0 + 6 * pitch + 2.8,
    }


b = SG13Builder("neelshin_prescaler_div4")

s1 = build_tspc_div2(b, 0.0,  scale=2, ng=2, pitch=7.2, mid_tap=True)
s2 = build_tspc_div2(b, 55.0, scale=1, ng=1, pitch=6.4, mid_tap=False)

# Cascade Stage 1 OUT -> Stage 2 CLK_IN on Metal2
b.wire("Metal2", [s1["out"], (48.0, s1["out"][1]), (48.0, s2["clk_in"][1]), s2["clk_in"]], 0.5)

# Continuous Metal4 VDD_DCO and VSS rails across both stages
b.wire("Metal4", [(s1["x_min"], s1["y_vdd"]), (s2["x_max"], s1["y_vdd"])], 1.6)
b.wire("Metal4", [(s1["x_min"], s1["y_vss"]), (s2["x_max"], s1["y_vss"])], 1.6)

# Top-level Pins
b.wire("Metal2", [(s1["x_min"], s1["clk_in"][1]), s1["clk_in"]], 0.5)
b.pin("Metal2", "CLK_IN",   s1["x_min"], s1["clk_in"][1], size_um=0.8)
b.wire("Metal2", [s2["out"], (s2["x_max"], s2["out"][1])], 0.5)
b.pin("Metal2", "CLK_DIV4", s2["x_max"], s2["out"][1],    size_um=0.8)
b.pin("Metal4", "VDD_DCO",  s1["x_min"], s1["y_vdd"],     size_um=1.6)
b.pin("Metal4", "VSS",      s1["x_min"], s1["y_vss"],     size_um=1.6)

bb = b.top.dbbox()
b.box(L_PRBOUND, bb.left - 1.5, bb.bottom - 1.5, bb.right + 1.5, bb.top + 1.5)

out_gds = "layout/neelshin_prescaler_div4.gds"
b.ly.write(out_gds)
print(f"[PASS] Wrote {out_gds} ({bb.width():.1f} um x {bb.height():.1f} um, x_max={s2['x_max']:.2f})")
