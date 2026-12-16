# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: 2-stage AC-coupled isolation buffer + 2-bit enable decode + 3-slice Class-D PA on IHP SG13G2.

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


def place_paired_row(b, x0, y0, specs, mid_tap_after=None):
    """Place a paired PMOS/NMOS row with guaranteed disjoint M3 lanes and mid-row bulk taps.
    specs: list of (name, p_spec, n_spec) where each spec is (w, l, ng) or None.
    """
    yp = y0 + 10.5
    yn = y0 - 11.5
    cur_x = x0
    pmos, nmos, lanes = {}, {}, {}
    ntaps, ptaps = [], []

    ntaps.append(b.place_tap("ntap1", x0 - 6.0, yp + 0.5))
    ptaps.append(b.place_tap("ptap1", x0 - 6.0, yn + 0.2))

    for idx, (name, p_sp, n_sp) in enumerate(specs):
        mp = b.place_mos("pmos", p_sp[0], p_sp[1], p_sp[2], cur_x, yp, gate_side="bot") if p_sp else None
        mn = b.place_mos("nmos", n_sp[0], n_sp[1], n_sp[2], cur_x, yn, gate_side="top") if n_sp else None
        if mp:
            pmos[name] = mp
        if mn:
            nmos[name] = mn

        bbs = [m["bbox"] for m in (mp, mn) if m]
        xl = min(bb[0] for bb in bbs)
        xr = max(bb[2] for bb in bbs)

        pg_x = mp["G"][0] if mp else (xl + 0.4)
        ng_x = mn["G"][0] if mn else (pg_x + 1.30)
        if abs(ng_x - pg_x) < 1.25:
            ng_x = pg_x + 1.30

        right_edge = max(xr, pg_x, ng_x)
        lanes[name] = {
            "s":  xl - 1.30,
            "pg": pg_x,
            "ng": ng_x,
            "pd": right_edge + 1.30,
            "nd": right_edge + 2.60,
        }
        cur_x = right_edge + 5.20

        if mid_tap_after is not None and idx == mid_tap_after:
            ntaps.append(b.place_tap("ntap1", cur_x + 1.2, yp + 0.5))
            ptaps.append(b.place_tap("ptap1", cur_x + 1.2, yn + 0.2))
            cur_x += 7.0

    ntaps.append(b.place_tap("ntap1", cur_x + 1.2, yp + 0.5))
    ptaps.append(b.place_tap("ptap1", cur_x + 1.2, yn + 0.2))

    nwells = [m["nwell"] for m in list(pmos.values()) + ntaps]
    b.box(L_NWELL,
          min(w[0] for w in nwells) - 0.5, min(w[1] for w in nwells) - 0.3,
          max(w[2] for w in nwells) + 0.5, max(w[3] for w in nwells) + 0.3)

    y_vdd = next(iter(pmos.values()))["S"][1]
    y_vss = next(iter(nmos.values()))["S"][1]
    x_min = x0 - 6.8
    x_max = cur_x + 3.0
    return {
        "p": pmos, "n": nmos, "lanes": lanes,
        "ntaps": ntaps, "ptaps": ptaps,
        "y_vdd": y_vdd, "y_vss": y_vss,
        "x_min": x_min, "x_max": x_max,
    }


def tie_row_rails(b, row, p_vdd_names, n_vss_names, x_rail_l, x_rail_r):
    """Connect specified PMOS/NMOS sources + all row taps to Metal4 VDD_PA and VSS rails."""
    y_vdd, y_vss = row["y_vdd"], row["y_vss"]
    b.wire("Metal4", [(x_rail_l, y_vdd), (x_rail_r, y_vdd)], 1.6)
    b.wire("Metal4", [(x_rail_l, y_vss), (x_rail_r, y_vss)], 1.6)
    for pt in [row["p"][k]["S"] for k in p_vdd_names] + [t["M1"] for t in row["ntaps"]]:
        b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal4", [pt, (pt[0], y_vdd)], 0.8)
    for pt in [row["n"][k]["S"] for k in n_vss_names] + [t["M1"] for t in row["ptaps"]]:
        b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
        b.wire("Metal4", [pt, (pt[0], y_vss)], 0.8)


def build_enable_decode(b, x0, y0, x_rail_l, x_rail_r):
    """Row 0: X_PE0, NAND1+X_IE1, NAND2+X_IE2."""
    specs = [
        ("pe0",  (1.0, 0.13, 1), (0.5, 0.13, 1)),
        ("na1a", (1.0, 0.13, 1), (1.0, 0.13, 1)),
        ("na1b", (1.0, 0.13, 1), (1.0, 0.13, 1)),
        ("ie1",  (1.0, 0.13, 1), (0.5, 0.13, 1)),
        ("na2a", (1.0, 0.13, 1), (1.0, 0.13, 1)),
        ("na2b", (1.0, 0.13, 1), (1.0, 0.13, 1)),
        ("ie2",  (1.0, 0.13, 1), (0.5, 0.13, 1)),
    ]
    r = place_paired_row(b, x0, y0, specs, mid_tap_after=3)
    p, n, L = r["p"], r["n"], r["lanes"]

    tie_row_rails(b, r,
                  ["pe0", "na1a", "na1b", "ie1", "na2a", "na2b", "ie2"],
                  ["pe0", "na1b", "ie1", "na2b", "ie2"],
                  x_rail_l, x_rail_r)

    # Channel tracks (y0 - 6.0 .. y0 + 6.6, pitch 1.4 um)
    rf_en_x0, _ = route_channel_net(b, [
        (p["pe0"]["G"],  L["pe0"]["pg"]),  (n["pe0"]["G"],  L["pe0"]["ng"]),
        (p["na1a"]["G"], L["na1a"]["pg"]), (n["na1a"]["G"], L["na1a"]["ng"]),
        (p["na2a"]["G"], L["na2a"]["pg"]), (n["na2a"]["G"], L["na2a"]["ng"]),
    ], y0 + 5.6)

    pwr0_x0, _ = route_channel_net(b, [
        (p["na1b"]["G"], L["na1b"]["pg"]), (n["na1b"]["G"], L["na1b"]["ng"]),
    ], y0 + 4.2)

    pwr1_x0, _ = route_channel_net(b, [
        (p["na2b"]["G"], L["na2b"]["pg"]), (n["na2b"]["G"], L["na2b"]["ng"]),
    ], y0 + 2.8)

    en0b_x0, _ = route_channel_net(b, [
        (p["pe0"]["D"], L["pe0"]["pd"]), (n["pe0"]["D"], L["pe0"]["nd"]),
    ], y0 + 1.4)

    en1b_x0, _ = route_channel_net(b, [
        (p["na1a"]["D"], L["na1a"]["pd"]), (p["na1b"]["D"], L["na1b"]["pd"]),
        (n["na1a"]["D"], L["na1a"]["nd"]),
        (p["ie1"]["G"],  L["ie1"]["pg"]),  (n["ie1"]["G"],  L["ie1"]["ng"]),
    ], y0 + 0.0)

    en1_x0, _ = route_channel_net(b, [
        (p["ie1"]["D"], L["ie1"]["pd"]), (n["ie1"]["D"], L["ie1"]["nd"]),
    ], y0 - 1.4)

    en2b_x0, _ = route_channel_net(b, [
        (p["na2a"]["D"], L["na2a"]["pd"]), (p["na2b"]["D"], L["na2b"]["pd"]),
        (n["na2a"]["D"], L["na2a"]["nd"]),
        (p["ie2"]["G"],  L["ie2"]["pg"]),  (n["ie2"]["G"],  L["ie2"]["ng"]),
    ], y0 - 2.8)

    en2_x0, _ = route_channel_net(b, [
        (p["ie2"]["D"], L["ie2"]["pd"]), (n["ie2"]["D"], L["ie2"]["nd"]),
    ], y0 - 4.2)

    # Internal NAND series nodes n1_m and n2_m
    route_channel_net(b, [
        (n["na1a"]["S"], L["na1a"]["s"]), (n["na1b"]["D"], L["na1b"]["nd"]),
    ], y0 - 5.6)
    route_channel_net(b, [
        (n["na2a"]["S"], L["na2a"]["s"]), (n["na2b"]["D"], L["na2b"]["nd"]),
    ], y0 - 5.6)

    return {
        "row": r,
        "rf_pa_en": (rf_en_x0, y0 + 5.6),
        "pa_pwr0":  (pwr0_x0,  y0 + 4.2),
        "pa_pwr1":  (pwr1_x0,  y0 + 2.8),
        "en0_b":    (en0b_x0,  y0 + 1.4),
        "en1_b":    (en1b_x0,  y0 + 0.0),
        "en1":      (en1_x0,   y0 - 1.4),
        "en2_b":    (en2b_x0,  y0 - 2.8),
        "en2":      (en2_x0,   y0 - 4.2),
    }


def build_iso_buffer(b, x0, y0, x_rail_l, x_rail_r):
    """Row 1: 2-stage tapered AC-coupled RF isolation buffer (bp1..4, bn1..4, C_ac_p/n, R_fb_p/n)."""
    specs = [
        ("b1p", (16.0, 0.13, 8),  (8.0,  0.13, 4)),
        ("b2p", (24.0, 0.13, 12), (12.0, 0.13, 6)),
        ("b1n", (16.0, 0.13, 8),  (8.0,  0.13, 4)),
        ("b2n", (24.0, 0.13, 12), (12.0, 0.13, 6)),
    ]
    r = place_paired_row(b, x0, y0, specs, mid_tap_after=1)
    p, n, L = r["p"], r["n"], r["lanes"]
    tie_row_rails(b, r, ["b1p", "b2p", "b1n", "b2n"], ["b1p", "b2p", "b1n", "b2n"], x_rail_l, x_rail_r)

    bin_p_x0, _ = route_channel_net(b, [
        (p["b1p"]["G"], L["b1p"]["pg"]), (n["b1p"]["G"], L["b1p"]["ng"]),
    ], y0 + 4.2)

    bs1_p_x0, bs1_p_x1 = route_channel_net(b, [
        (p["b1p"]["D"], L["b1p"]["pd"]), (n["b1p"]["D"], L["b1p"]["nd"]),
        (p["b2p"]["G"], L["b2p"]["pg"]), (n["b2p"]["G"], L["b2p"]["ng"]),
    ], y0 + 2.4)

    bout_p_x0, bout_p_x1 = route_channel_net(b, [
        (p["b2p"]["D"], L["b2p"]["pd"]), (n["b2p"]["D"], L["b2p"]["nd"]),
    ], y0 + 0.6)

    bin_n_x0, _ = route_channel_net(b, [
        (p["b1n"]["G"], L["b1n"]["pg"]), (n["b1n"]["G"], L["b1n"]["ng"]),
    ], y0 - 1.2)

    bs1_n_x0, _ = route_channel_net(b, [
        (p["b1n"]["D"], L["b1n"]["pd"]), (n["b1n"]["D"], L["b1n"]["nd"]),
        (p["b2n"]["G"], L["b2n"]["pg"]), (n["b2n"]["G"], L["b2n"]["ng"]),
    ], y0 - 3.0)

    bout_n_x0, _ = route_channel_net(b, [
        (p["b2n"]["D"], L["b2n"]["pd"]), (n["b2n"]["D"], L["b2n"]["nd"]),
    ], y0 - 4.8)

    # Feedback resistors R_fb_p, R_fb_n (0.5u x 40u) and AC-coupling MIM caps C_ac_p, C_ac_n (6u x 6u)
    # Placed cleanly to the left of the vertical Metal5 bus zone (x <= -32)
    rfb_p = b.place_rppd(0.5, 40.0, -34.0, y0 - 20.0)
    rfb_n = b.place_rppd(0.5, 40.0, -40.0, y0 - 20.0)
    cac_p = b.place_cmim(9.0, 9.0, -57.0, y0 + 4.0)
    cac_n = b.place_cmim(9.0, 9.0, -57.0, y0 - 10.0)

    # Strict Metal2-H / Metal3-V hookup for C_ac_p/n & R_fb_p/n (zero same-layer crossings)
    x_cp = cac_p["BOT_E"][0] + 2.0
    b.wire("Metal5", [cac_p["BOT_E"], (x_cp, cac_p["BOT_E"][1])], 0.8)
    b.via("Metal3", "Metal5", x_cp, cac_p["BOT_E"][1], cols=2, rows=2)
    b.wire("Metal3", [(x_cp, cac_p["BOT_E"][1]), (x_cp, y0 + 4.2)], 0.5)
    b.via("Metal2", "Metal3", x_cp, y0 + 4.2, cols=2, rows=2)
    b.via("Metal1", "Metal3", rfb_p["B"][0], rfb_p["B"][1], cols=2, rows=2)
    b.wire("Metal3", [rfb_p["B"], (rfb_p["B"][0], y0 + 4.2)], 0.5)
    b.via("Metal2", "Metal3", rfb_p["B"][0], y0 + 4.2, cols=2, rows=2)
    b.wire("Metal2", [(x_cp, y0 + 4.2), (bin_p_x0, y0 + 4.2)], 0.5)

    # R_fb_p["A"] -> b_s1_p (y0 + 2.4): M2 stub to x=-31, vertical M3 up to y0 + 2.4, M2 right
    b.via("Metal1", "Metal2", rfb_p["A"][0], rfb_p["A"][1], cols=2, rows=2)
    b.wire("Metal2", [rfb_p["A"], (-31.0, rfb_p["A"][1])], 0.5)
    b.via("Metal2", "Metal3", -31.0, rfb_p["A"][1], cols=2, rows=2)
    b.wire("Metal3", [(-31.0, rfb_p["A"][1]), (-31.0, y0 + 2.4)], 0.5)
    b.via("Metal2", "Metal3", -31.0, y0 + 2.4, cols=2, rows=2)
    b.wire("Metal2", [(-31.0, y0 + 2.4), (bs1_p_x0, y0 + 2.4)], 0.5)

    # C_ac_n BOT_E -> R_fb_n["B"] -> b_in_n (y0 - 1.2)
    x_cn = cac_n["BOT_E"][0] + 2.0
    b.wire("Metal5", [cac_n["BOT_E"], (x_cn, cac_n["BOT_E"][1])], 0.8)
    b.via("Metal3", "Metal5", x_cn, cac_n["BOT_E"][1], cols=2, rows=2)
    b.wire("Metal3", [(x_cn, cac_n["BOT_E"][1]), (x_cn, y0 - 1.2)], 0.5)
    b.via("Metal2", "Metal3", x_cn, y0 - 1.2, cols=2, rows=2)
    b.via("Metal1", "Metal3", rfb_n["B"][0], rfb_n["B"][1], cols=2, rows=2)
    b.wire("Metal3", [rfb_n["B"], (rfb_n["B"][0], y0 - 1.2)], 0.5)
    b.via("Metal2", "Metal3", rfb_n["B"][0], y0 - 1.2, cols=2, rows=2)
    b.wire("Metal2", [(x_cn, y0 - 1.2), (bin_n_x0, y0 - 1.2)], 0.5)

    # R_fb_n["A"] -> b_s1_n (y0 - 3.0): M2 stub to x=-37, vertical M3 up to y0 - 3.0, M2 right
    b.via("Metal1", "Metal2", rfb_n["A"][0], rfb_n["A"][1], cols=2, rows=2)
    b.wire("Metal2", [rfb_n["A"], (-37.0, rfb_n["A"][1])], 0.5)
    b.via("Metal2", "Metal3", -37.0, rfb_n["A"][1], cols=2, rows=2)
    b.wire("Metal3", [(-37.0, rfb_n["A"][1]), (-37.0, y0 - 3.0)], 0.5)
    b.via("Metal2", "Metal3", -37.0, y0 - 3.0, cols=2, rows=2)
    b.wire("Metal2", [(-37.0, y0 - 3.0), (bs1_n_x0, y0 - 3.0)], 0.5)

    return {
        "row": r,
        "tank_p":  cac_p["TOP"],
        "tank_n":  cac_n["TOP"],
        "b_s1_p":  (bs1_p_x1, y0 + 2.4),
        "b_out_p": (bout_p_x0, y0 + 0.6),
        "b_out_p_r": (bout_p_x1, y0 + 0.6),
        "b_out_n": (bout_n_x0, y0 - 4.8),
    }


def build_tristate_drv(b, x0, y0, wn, wp, ngn, ngp, x_rail_l, x_rail_r):
    """Build one neelshin_tristate_drv row (14 MOSFETs)."""
    specs = [
        ("nap1", (2.0, 0.13, 1),   (2.0, 0.13, 1)),
        ("nap2", (2.0, 0.13, 1),   (2.0, 0.13, 1)),
        ("nip",  (4.0, 0.13, 2),   (2.0, 0.13, 1)),
        ("nop1", (4.0, 0.13, 2),   (1.0, 0.13, 1)),
        ("nop2", (4.0, 0.13, 2),   (1.0, 0.13, 1)),
        ("pip",  (4.0, 0.13, 2),   (2.0, 0.13, 1)),
        ("out",  (wp,  0.13, ngp), (wn,  0.13, ngn)),
    ]
    r = place_paired_row(b, x0, y0, specs, mid_tap_after=3)
    p, n, L = r["p"], r["n"], r["lanes"]

    tie_row_rails(b, r,
                  ["nap1", "nap2", "nip", "nop1", "pip", "out"],
                  ["nap2", "nip", "nop1", "nop2", "pip", "out"],
                  x_rail_l, x_rail_r)

    # 10 dedicated horizontal M2 tracks (y0 - 6.0 .. y0 + 6.6, pitch 1.4 um)
    route_channel_net(b, [
        (p["nop1"]["D"], L["nop1"]["pd"]), (p["nop2"]["S"], L["nop2"]["s"]),
    ], y0 + 6.6)

    in_x0, _ = route_channel_net(b, [
        (p["nap1"]["G"], L["nap1"]["pg"]), (n["nap1"]["G"], L["nap1"]["ng"]),
        (p["nop1"]["G"], L["nop1"]["pg"]), (n["nop1"]["G"], L["nop1"]["ng"]),
    ], y0 + 5.2)

    en_x0, _ = route_channel_net(b, [
        (p["nap2"]["G"], L["nap2"]["pg"]), (n["nap2"]["G"], L["nap2"]["ng"]),
    ], y0 + 3.8)

    enb_x0, _ = route_channel_net(b, [
        (p["nop2"]["G"], L["nop2"]["pg"]), (n["nop2"]["G"], L["nop2"]["ng"]),
    ], y0 + 2.4)

    route_channel_net(b, [
        (p["nap1"]["D"], L["nap1"]["pd"]), (p["nap2"]["D"], L["nap2"]["pd"]),
        (n["nap1"]["D"], L["nap1"]["nd"]),
        (p["nip"]["G"],  L["nip"]["pg"]),  (n["nip"]["G"],  L["nip"]["ng"]),
    ], y0 + 1.0)

    route_channel_net(b, [
        (p["nop2"]["D"], L["nop2"]["pd"]),
        (n["nop1"]["D"], L["nop1"]["nd"]), (n["nop2"]["D"], L["nop2"]["nd"]),
        (p["pip"]["G"],  L["pip"]["pg"]),  (n["pip"]["G"],  L["pip"]["ng"]),
    ], y0 - 0.4)

    route_channel_net(b, [
        (p["nip"]["D"], L["nip"]["pd"]), (n["nip"]["D"], L["nip"]["nd"]),
        (n["out"]["G"], L["out"]["ng"]),
    ], y0 - 1.8)

    route_channel_net(b, [
        (p["pip"]["D"], L["pip"]["pd"]), (n["pip"]["D"], L["pip"]["nd"]),
        (p["out"]["G"], L["out"]["pg"]),
    ], y0 - 3.2)

    route_channel_net(b, [
        (n["nap1"]["S"], L["nap1"]["s"]), (n["nap2"]["D"], L["nap2"]["nd"]),
    ], y0 - 4.6)

    _, out_x1 = route_channel_net(b, [
        (p["out"]["D"], L["out"]["pd"]), (n["out"]["D"], L["out"]["nd"]),
    ], y0 - 6.0, w_m2=0.8, w_m3=0.8)

    return {
        "row": r,
        "in":   (in_x0,  y0 + 5.2),
        "en":   (en_x0,  y0 + 3.8),
        "en_b": (enb_x0, y0 + 2.4),
        "out":  (out_x1, y0 - 6.0),
    }


def connect_m2_to_m5_trunk(b, pts, x_trunk, w_m5=0.8, w_m2=0.5):
    """Route a set of Metal2 points horizontally to a dedicated vertical Metal5 trunk at x_trunk."""
    ys = []
    for pt in pts:
        b.wire("Metal2", [pt, (x_trunk, pt[1])], w_m2)
        b.via("Metal2", "Metal5", x_trunk, pt[1], cols=2, rows=2)
        ys.append(pt[1])
    if len(ys) >= 2:
        b.wire("Metal5", [(x_trunk, min(ys)), (x_trunk, max(ys))], w_m5)
    return min(ys), max(ys)


b = SG13Builder("neelshin_classd_pa")

X0 = 0.0
ROW_PITCH = 34.0
X_RAIL_L = -8.0
X_RAIL_R = 76.0

dec = build_enable_decode(b, X0, 0 * ROW_PITCH, X_RAIL_L, X_RAIL_R)
buf = build_iso_buffer(b,    X0, 1 * ROW_PITCH, X_RAIL_L, X_RAIL_R)

s0_p = build_tristate_drv(b, X0, 2 * ROW_PITCH, 3.5,  7.0, 2,  4, X_RAIL_L, X_RAIL_R)
s0_n = build_tristate_drv(b, X0, 3 * ROW_PITCH, 3.5,  7.0, 2,  4, X_RAIL_L, X_RAIL_R)
s1_p = build_tristate_drv(b, X0, 4 * ROW_PITCH, 4.5,  9.0, 3,  6, X_RAIL_L, X_RAIL_R)
s1_n = build_tristate_drv(b, X0, 5 * ROW_PITCH, 4.5,  9.0, 3,  6, X_RAIL_L, X_RAIL_R)
s2_p = build_tristate_drv(b, X0, 6 * ROW_PITCH, 9.0, 18.0, 6, 12, X_RAIL_L, X_RAIL_R)
s2_n = build_tristate_drv(b, X0, 7 * ROW_PITCH, 9.0, 18.0, 6, 12, X_RAIL_L, X_RAIL_R)

all_rows = [dec["row"], buf["row"], s0_p["row"], s0_n["row"], s1_p["row"], s1_n["row"], s2_p["row"], s2_n["row"]]

# Dedicated vertical Metal5 signal trunks in the left bus channel (x = -26.0 .. -10.0, pitch 2.0 um)
connect_m2_to_m5_trunk(b, [dec["rf_pa_en"], s0_p["en"], s0_n["en"]],          x_trunk=-10.0)
connect_m2_to_m5_trunk(b, [dec["en0_b"],    s0_p["en_b"], s0_n["en_b"]],      x_trunk=-12.0)
connect_m2_to_m5_trunk(b, [dec["en1"],      s1_p["en"], s1_n["en"]],          x_trunk=-14.0)
connect_m2_to_m5_trunk(b, [dec["en1_b"],    s1_p["en_b"], s1_n["en_b"]],      x_trunk=-16.0)
connect_m2_to_m5_trunk(b, [dec["en2"],      s2_p["en"], s2_n["en"]],          x_trunk=-18.0)
connect_m2_to_m5_trunk(b, [dec["en2_b"],    s2_p["en_b"], s2_n["en_b"]],      x_trunk=-20.0)
connect_m2_to_m5_trunk(b, [buf["b_out_p"],  s0_p["in"], s1_p["in"], s2_p["in"]], x_trunk=-22.0)
connect_m2_to_m5_trunk(b, [buf["b_out_n"],  s0_n["in"], s1_n["in"], s2_n["in"]], x_trunk=-24.0)

# Dedicated vertical Metal5 RF output trunks on the right (x = 76.0, 81.0)
yp_lo, yp_hi = connect_m2_to_m5_trunk(b, [s0_p["out"], s1_p["out"], s2_p["out"]], x_trunk=80.0, w_m5=2.4, w_m2=0.8)
yn_lo, yn_hi = connect_m2_to_m5_trunk(b, [s0_n["out"], s1_n["out"], s2_n["out"]], x_trunk=85.0, w_m5=2.4, w_m2=0.8)

# Vertical Metal5 VDD_PA and VSS power trunks on the right (x = 91.0, 96.0)
vdd_ys = [r["y_vdd"] for r in all_rows]
vss_ys = [r["y_vss"] for r in all_rows]
for y in vdd_ys:
    b.wire("Metal4", [(X_RAIL_R, y), (91.0, y)], 1.6)
    b.via("Metal4", "Metal5", 91.0, y, cols=3, rows=3)
b.wire("Metal5", [(91.0, min(vdd_ys)), (91.0, max(vdd_ys))], 2.4)

for y in vss_ys:
    b.wire("Metal4", [(X_RAIL_R, y), (96.0, y)], 1.6)
    b.via("Metal4", "Metal5", 96.0, y, cols=3, rows=3)
b.wire("Metal5", [(96.0, min(vss_ys)), (96.0, max(vss_ys))], 2.4)

# Top-level Pins (uppercase to match SPICE strict LVS)
b.pin("TopMetal1", "TANK_P",   buf["tank_p"][0], buf["tank_p"][1], size_um=2.0)
b.pin("TopMetal1", "TANK_N",   buf["tank_n"][0], buf["tank_n"][1], size_um=2.0)

b.wire("Metal2", [buf["b_out_p_r"], (70.0, buf["b_out_p_r"][1])], 0.5)
b.pin("Metal2", "B_OUT_P", 70.0, buf["b_out_p_r"][1], size_um=0.8)

b.pin("Metal5", "RF_PA_EN", -10.0, dec["rf_pa_en"][1], size_um=0.8)
b.wire("Metal2", [(-26.0, dec["pa_pwr0"][1]), dec["pa_pwr0"]], 0.5)
b.pin("Metal2", "PA_PWR0", -26.0, dec["pa_pwr0"][1], size_um=0.8)
b.wire("Metal2", [(-26.0, dec["pa_pwr1"][1]), dec["pa_pwr1"]], 0.5)
b.pin("Metal2", "PA_PWR1", -26.0, dec["pa_pwr1"][1], size_um=0.8)

b.pin("Metal5", "PA_OUT_P", 80.0, 0.5 * (yp_lo + yp_hi), size_um=2.4)
b.pin("Metal5", "PA_OUT_N", 85.0, 0.5 * (yn_lo + yn_hi), size_um=2.4)
b.pin("Metal5", "VDD_PA",   91.0, 0.5 * (min(vdd_ys) + max(vdd_ys)), size_um=2.4)
b.pin("Metal5", "VSS",      96.0, 0.5 * (min(vss_ys) + max(vss_ys)), size_um=2.4)

bb = b.top.dbbox()
b.box(L_PRBOUND, bb.left - 1.5, bb.bottom - 1.5, bb.right + 1.5, bb.top + 1.5)

out_gds = "layout/neelshin_classd_pa.gds"
b.ly.write(out_gds)
print(f"[PASS] Wrote {out_gds} ({bb.width():.1f} um x {bb.height():.1f} um)")
