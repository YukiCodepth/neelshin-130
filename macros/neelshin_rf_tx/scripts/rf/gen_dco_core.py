# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Zero-crossing mirror-symmetric 2.4 GHz neelshin_dco_core.gds (0 DRC, LVS-clean).

import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rf_layout_lib import SG13Builder, L_NWELL, L_PRBOUND

b = SG13Builder("neelshin_dco_core")

# 1. EM-verified, DRC-clean 4-turn TopMetal2 octagonal inductor
b.import_gds_cell("layout/neelshin_ind_2g4.gds", "neelshin_ind_2g4", 0.0, 0.0)

# 2. Row 1: Anti-parallel symmetric fixed MIM tank caps (zero Metal5 crossing: north vs south)
c_fix_a = b.place_cmim(13.4, 13.4, -29.16, -28.0)   # TOP = tank_p, BOT = tank_n (north)
c_fix_b = b.place_cmim(13.4, 13.4,  15.76, -28.0)   # TOP = tank_n, BOT = tank_p (south)

# LA -> XC_fix_a.TOP -> trunk (tank_p) and LB -> XC_fix_b.TOP -> trunk (tank_n) on TopMetal1
b.wire("TopMetal1", [(-22.46, 0.0), (-22.46, -36.0)], 3.6)
b.wire("TopMetal1", [( 22.46, 0.0), ( 22.46, -36.0)], 3.6)

# tank_n (LB) -> XC_fix_a.BOT_N on Metal5 (north lane y = -9.5)
b.via("Metal5", "TopMetal1",  22.46, -9.5, cols=2, rows=2, vt1=2)
b.wire("Metal5", [(22.46, -9.5), (c_fix_a["BOT_N"][0], -9.5), c_fix_a["BOT_N"]], 1.6)

# tank_p (LA) -> XC_fix_b.BOT_S on Metal5 (south lane y = -32.0)
b.via("Metal5", "TopMetal1", -22.46, -32.0, cols=2, rows=2, vt1=2)
b.wire("Metal5", [(-22.46, -32.0), (c_fix_b["BOT_S"][0], -32.0), c_fix_b["BOT_S"]], 1.6)

# 3. Row 2: Symmetric Cross-Coupled -gm Core (y = -48.0)
mn1 = b.place_mos("nmos", 34.0, 0.13, 17, -14.0, -48.0, gate_side="bot")
mn2 = b.place_mos("nmos", 34.0, 0.13, 17,   5.0, -48.0, gate_side="bot")
mp1 = b.place_mos("pmos", 68.0, 0.13, 34, -40.0, -48.0, gate_side="bot")
mp2 = b.place_mos("pmos", 68.0, 0.13, 34,  22.4, -48.0, gate_side="bot")

nt_p1   = b.place_tap("ntap1", -43.5, -47.5)
nt_p1_r = b.place_tap("ntap1", -20.8, -47.5)
nt_p2_l = b.place_tap("ntap1",  19.8, -47.5)
nt_p2   = b.place_tap("ntap1",  42.5, -47.5)
for mp, nta, ntb in ((mp1, nt_p1, nt_p1_r), (mp2, nt_p2_l, nt_p2)):
    b.box(L_NWELL,
          min(mp["nwell"][0], nta["nwell"][0], ntb["nwell"][0]),
          min(mp["nwell"][1], nta["nwell"][1], ntb["nwell"][1]),
          max(mp["nwell"][2], nta["nwell"][2], ntb["nwell"][2]),
          max(mp["nwell"][3], nta["nwell"][3], ntb["nwell"][3]))

# P-taps placed below the y=-48.6 vdd_dco Metal4 rail so their vss drops never cross vdd_dco
pt_n1 = b.place_tap("ptap1", -17.5, -52.5)
pt_n2 = b.place_tap("ptap1",  16.5, -52.5)

# Drop tank_p (-22.46, -36) and tank_n (+22.46, -36) from TopMetal1 to Metal3
b.via("Metal3", "TopMetal1", -22.46, -36.0, cols=3, rows=3, vt1=2)
b.via("Metal3", "TopMetal1",  22.46, -36.0, cols=3, rows=3, vt1=2)
b.wire("Metal3", [(mp1["D"][0], -36.0), (mn1["D"][0], -36.0)], 1.6)
b.wire("Metal3", [(mn2["D"][0], -36.0), (mp2["D"][0], -36.0)], 1.6)

for d_pt in (mp1["D"], mn1["D"], mn2["D"], mp2["D"]):
    b.via("Metal1", "Metal3", d_pt[0], d_pt[1], cols=2, rows=2)
    b.wire("Metal3", [d_pt, (d_pt[0], -36.0)], 1.2)

# Non-crossing gate cross-coupling:
#   Left gate bus (tank_n): Metal2 at y = -53.5 (mp1.G .. mn1.G)
#   Right gate bus (tank_p): Metal2 at y = -53.5 (mn2.G .. mp2.G)
for g_pt in (mp1["G"], mn1["G"], mn2["G"], mp2["G"]):
    b.via("Metal1", "Metal2", g_pt[0], g_pt[1], cols=2, rows=2)
    b.wire("Metal2", [g_pt, (g_pt[0], -53.5)], 0.6)
b.wire("Metal2", [(mp1["G"][0], -53.5), (mn1["G"][0], -53.5)], 0.8)
b.wire("Metal2", [(mn2["G"][0], -53.5), (mp2["G"][0], -53.5)], 0.8)

#   tank_p (-22.46) -> right gate bus (+19.0, -53.5) via Metal2 lane y = -56.5
b.wire("Metal3", [(-22.46, -36.0), (-22.46, -56.5)], 1.0)
b.via("Metal2", "Metal3", -22.46, -56.5, cols=2, rows=2)
b.wire("Metal2", [(-22.46, -56.5), (19.0, -56.5), (19.0, -53.5)], 0.8)

#   tank_n (+22.46) -> left gate bus (-19.0, -53.5) via Metal2 lane y = -59.5 + Metal3 bridge at x = -19.0
b.wire("Metal3", [(22.46, -36.0), (22.46, -59.5)], 1.0)
b.via("Metal2", "Metal3", 22.46, -59.5, cols=2, rows=2)
b.wire("Metal2", [(22.46, -59.5), (-19.0, -59.5)], 0.8)
b.via("Metal2", "Metal3", -19.0, -59.5, cols=2, rows=2)
b.wire("Metal3", [(-19.0, -59.5), (-19.0, -53.5)], 0.8)
b.via("Metal2", "Metal3", -19.0, -53.5, cols=2, rows=2)

# 4. Row 3: Tail Current Source (x = -10.25..+10.25, y = -70.0) & Bias Mirror (x = -68..-27)
mtail   = b.place_mos("nmos", 64.0, 0.26, 32, -10.25, -70.0, gate_side="bot")
pt_tail = b.place_tap("ptap1", 13.0, -69.5)

# tail_n: mn1.S <-> mn2.S on Metal1 at y = mn1.S.y, then drop down x=0 on Metal3 to mtail.D
b.wire("Metal1", [mn1["S"], mn2["S"]], 0.66)
b.via("Metal1", "Metal3", 0.0, mn1["S"][1], cols=2, rows=2)
b.via("Metal1", "Metal3", 0.0, mtail["D"][1], cols=2, rows=2)
b.wire("Metal3", [(0.0, mn1["S"][1]), (0.0, mtail["D"][1])], 1.4)

# Bias block (ordered left-to-right to eliminate every M2/M3 crossing)
nt_b   = b.place_tap("ntap1", -68.5, -69.5)
minv_p = b.place_mos("pmos", 2.0, 0.13, 1, -64.5, -70.0, gate_side="bot")
mmir_p = b.place_mos("pmos", 8.0, 0.13, 4, -58.5, -70.0, gate_side="bot")
b.box(L_NWELL,
      min(minv_p["nwell"][0], mmir_p["nwell"][0], nt_b["nwell"][0]),
      min(minv_p["nwell"][1], mmir_p["nwell"][1], nt_b["nwell"][1]),
      max(minv_p["nwell"][2], mmir_p["nwell"][2], nt_b["nwell"][2]),
      max(minv_p["nwell"][3], mmir_p["nwell"][3], nt_b["nwell"][3]))

minv_n = b.place_mos("nmos", 1.0, 0.13, 1, -50.5, -70.0, gate_side="bot")
rbias  = b.place_rppd(1.0, 7.5, -45.5, -69.0)
mmir_e = b.place_mos("nmos", 4.0, 0.13, 2, -40.5, -70.0, gate_side="bot")
mmir_n = b.place_mos("nmos", 4.0, 0.26, 2, -33.5, -70.0, gate_side="bot")
pt_b_l = b.place_tap("ptap1", -52.8, -69.5)
pt_b   = b.place_tap("ptap1", -27.5, -69.5)

#   rf_dco_en: minv_p.G & minv_n.G on Metal2 at y = -76.5 (x = -64 .. -50)
for pt in (minv_p["G"], minv_n["G"]):
    b.via("Metal1", "Metal2", pt[0], pt[1], cols=2, rows=2)
    b.wire("Metal2", [pt, (pt[0], -76.5)], 0.5)
b.wire("Metal2", [(minv_p["G"][0], -76.5), (minv_n["G"][0], -76.5)], 0.5)

#   vbias_t: mmir_p.D -> rbias.B on Metal2 at y = -60.5 (x = -57 .. -45)
b.via("Metal1", "Metal2", mmir_p["D"][0], mmir_p["D"][1], cols=2, rows=2)
b.via("Metal1", "Metal2", rbias["B"][0],  rbias["B"][1],  cols=2, rows=2)
b.wire("Metal2", [mmir_p["D"], (mmir_p["D"][0], -59.5), (rbias["B"][0], -59.5), rbias["B"]], 0.8)

#   dco_en_b: minv_p.D & minv_n.D on Metal3 at y = -64.0 -> drop at x=-48.0 -> y = -74.0 -> mmir_p.G & mmir_e.G
for pt in (minv_p["D"], minv_n["D"]):
    b.via("Metal1", "Metal3", pt[0], pt[1], cols=2, rows=2)
    b.wire("Metal3", [pt, (pt[0], -64.0)], 0.6)
b.wire("Metal3", [(minv_p["D"][0], -64.0), (minv_n["D"][0], -64.0), (-48.0, -64.0), (-48.0, -74.0)], 0.6)
b.wire("Metal3", [(mmir_p["G"][0], -74.0), (mmir_e["G"][0], -74.0)], 0.6)
for pt in (mmir_p["G"], mmir_e["G"]):
    b.via("Metal1", "Metal3", pt[0], pt[1], cols=2, rows=2)
    b.wire("Metal3", [pt, (pt[0], -74.0)], 0.6)

#   vbias_n: rbias.A, mmir_e.D (offset at x=-36.5), mmir_n.D, mmir_n.G, mtail.G -> Metal2 down to y=-79.5 -> Metal3 bus
b.via("Metal1", "Metal2", rbias["A"][0], rbias["A"][1], cols=2, rows=2)
b.wire("Metal2", [rbias["A"], (rbias["A"][0], -79.5)], 0.6)
b.via("Metal2", "Metal3", rbias["A"][0], -79.5, cols=2, rows=2)

b.via("Metal1", "Metal2", mmir_e["D"][0], mmir_e["D"][1], cols=2, rows=2)
b.wire("Metal2", [mmir_e["D"], (-36.5, mmir_e["D"][1]), (-36.5, -79.5)], 0.6)
b.via("Metal2", "Metal3", -36.5, -79.5, cols=2, rows=2)

b.via("Metal1", "Metal2", mmir_n["D"][0], mmir_n["D"][1], cols=2, rows=2)
b.wire("Metal2", [mmir_n["D"], (-36.5, mmir_n["D"][1])], 0.6)
b.via("Metal1", "Metal2", mmir_n["G"][0], mmir_n["G"][1], cols=2, rows=2)
b.wire("Metal2", [mmir_n["G"], (mmir_n["G"][0], -79.5)], 0.6)
b.via("Metal2", "Metal3", mmir_n["G"][0], -79.5, cols=2, rows=2)

b.via("Metal1", "Metal2", mtail["G"][0], mtail["G"][1], cols=2, rows=2)
b.wire("Metal2", [mtail["G"], (mtail["G"][0], -79.5)], 0.6)
b.via("Metal2", "Metal3", mtail["G"][0], -79.5, cols=2, rows=2)

b.wire("Metal3", [(rbias["A"][0], -79.5), (mtail["G"][0], -79.5)], 0.8)

# 5. Row 4: Physical MIM Bypass Caps: XC_tail (44x44 um) & XC_ct (36x36 um)
c_tail = b.place_cmim(44.0, 44.0, -52.0, -130.0)
c_ct   = b.place_cmim(36.0, 36.0,  10.0, -130.0)

# tail_n -> XC_tail.TOP: Metal3 (0, -67.4) -> (-14, -67.4) -> TopMetal1 -> (-30, -67.4) -> XC_tail.TOP
b.wire("Metal3", [(0.0, mtail["D"][1]), (-14.0, mtail["D"][1])], 1.4)
b.via("Metal3", "TopMetal1", -14.0, mtail["D"][1], cols=2, rows=2, vt1=2)
b.wire("TopMetal1", [(-14.0, mtail["D"][1]), (-30.0, mtail["D"][1]), (-30.0, c_tail["TOP"][1])], 2.5)

# vct: LC (0, 0) on TopMetal2 -> drop to TopMetal1 at (0, -3.5) -> straight down x=0 -> XC_ct.TOP
b.wire("TopMetal2", [(0.0, 0.0), (0.0, -3.5)], 4.0)
b.via("TopMetal1", "TopMetal2", 0.0, -3.5, vt2=2)
b.wire("TopMetal1", [(0.0, -3.5), (0.0, -84.0), (c_ct["TOP"][0], -84.0), c_ct["TOP"]], 2.5)

# 6. Power Rails on Metal4 (zero crossings)
#    vdd_dco: y = -48.6 (Row 2 PMOS & ntaps) + left trunk x = -73 -> y = -70.6 (Bias PMOS & ntap)
b.wire("Metal4", [(-73.0, -48.6), (44.0, -48.6)], 2.0)
for pt in (mp1["S"], mp2["S"], nt_p1["M1"], nt_p1_r["M1"], nt_p2_l["M1"], nt_p2["M1"]):
    b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
    b.wire("Metal4", [pt, (pt[0], -48.6)], 1.0)

b.wire("Metal4", [(-73.0, -48.6), (-73.0, -70.6), (-56.0, -70.6)], 2.0)
for pt in (minv_p["S"], mmir_p["S"], nt_b["M1"]):
    b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
    b.wire("Metal4", [pt, (pt[0], -70.6)], 1.0)

#    vss: y = -83.0 (below Row 3); pt_n1/pt_n2 drop straight down from y=-52.5 (below vdd_dco!)
b.wire("Metal4", [(-52.0, -83.0), (52.0, -83.0)], 2.5)
for pt in (mtail["S"], minv_n["S"], mmir_e["S"], mmir_n["S"], pt_tail["M1"], pt_b_l["M1"], pt_b["M1"], pt_n1["M1"], pt_n2["M1"]):
    b.via("Metal1", "Metal4", pt[0], pt[1], cols=2, rows=2)
    b.wire("Metal4", [pt, (pt[0], -83.0)], 1.0)

#    XC_tail.BOT & XC_ct.BOT (Metal5) -> vss Metal4 bus
b.wire("Metal5", [c_tail["BOT_N"], (c_tail["BOT_N"][0], -83.0), (c_ct["BOT_N"][0], -83.0), c_ct["BOT_N"]], 2.5)
b.via("Metal4", "Metal5", -30.0, -83.0, cols=3, rows=3)
b.via("Metal4", "Metal5",  28.0, -83.0, cols=3, rows=3)

# 7. Top-level Pins & prBoundary
b.pin("Metal4",    "VDD_DCO",   -73.0, -48.6, size_um=2.0)
b.pin("Metal4",    "VSS",        52.0, -83.0, size_um=2.0)
b.pin("Metal2",    "RF_DCO_EN", -64.0, -76.5, size_um=0.8)
b.pin("TopMetal1", "TANK_P",    -22.46, -36.0, size_um=2.0)
b.pin("TopMetal1", "TANK_N",     22.46, -36.0, size_um=2.0)
b.pin("TopMetal2", "VCT",         0.00,   0.0, size_um=2.0)

bb = b.top.dbbox()
b.box(L_PRBOUND, bb.left - 2.0, bb.bottom - 2.0, bb.right + 2.0, bb.top + 2.0)

out_gds = "layout/neelshin_dco_core.gds"
b.ly.write(out_gds)
print(f"[PASS] Wrote {out_gds} ({bb.width():.1f} um x {bb.height():.1f} um)")
