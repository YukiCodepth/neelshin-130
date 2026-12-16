# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Compacted hierarchical 2.4 GHz RF TX macro (neelshin_rf_tx_top) on IHP SG13G2.

import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import math
import pya
from rf_layout_lib import SG13Builder, L_PRBOUND, snap

b = SG13Builder("neelshin_rf_tx_top")

# ---------------------------------------------------------------------------
# 1. Instantiate all 5 DRC/LVS-verified leaf blocks hierarchically
# ---------------------------------------------------------------------------
OX_DCO, OY_DCO =    0.0,    0.0
OX_PVT, OY_PVT = -134.0, -360.0
OX_PA,  OY_PA  =  120.0, -268.0
OX_DIV, OY_DIV =  116.0, -306.0
OX_VAR, OY_VAR =  -30.0, -484.0

b.import_gds_cell("layout/neelshin_dco_core.gds",       "neelshin_dco_core",       OX_DCO, OY_DCO)
b.import_gds_cell("layout/neelshin_dco_pvt_bank.gds",   "neelshin_dco_pvt_bank",   OX_PVT, OY_PVT)
b.import_gds_cell("layout/neelshin_classd_pa.gds",      "neelshin_classd_pa",      OX_PA,  OY_PA)
b.import_gds_cell("layout/neelshin_prescaler_div4.gds", "neelshin_prescaler_div4", OX_DIV, OY_DIV)
b.import_gds_cell("layout/neelshin_dco_var_banks.gds",  "neelshin_dco_var_banks",  OX_VAR, OY_VAR)

# ---------------------------------------------------------------------------
# 2. RF Differential Tank (TANK_P, TANK_N) & Center-Tap (VCT) on TM2 / TM1
# ---------------------------------------------------------------------------
# TANK_P: dco_core (-22.46, -36) -> left spine x=-85 -> var_banks (-85, -434.75)
b.via("TopMetal1", "TopMetal2", -22.46, -36.00, vt2=1)
b.wire("TopMetal2", [
    (-22.46, -36.00), (-62.00, -36.00), (-62.00, -136.50),
    (-85.00, -136.50), (-85.00, -434.75),
], 3.0)
b.via("TopMetal1", "TopMetal2", -85.00, -434.75, vt2=1)

# Tap TANK_P -> pvt_bank (+51.00, -244.20) via TM1 bridge at y=-136.50 under VCT, then TM2 at x=+51.00
b.via("TopMetal1", "TopMetal2", -62.00, -136.50, vt2=1)
b.wire("TopMetal1", [(-62.00, -136.50), (51.00, -136.50)], 2.4)
b.via("TopMetal1", "TopMetal2",  51.00, -136.50, vt2=1)
b.wire("TopMetal2", [(51.00, -136.50), (51.00, -244.20)], 2.4)
b.via("TopMetal1", "TopMetal2",  51.00, -244.20, vt2=1)

# Tap TANK_P -> classd_pa (+67.50, -225.50) from pvt_bank TANK_P TM1 trunk (x=+51) under TANK_N TM2
b.wire("TopMetal1", [(51.00, -225.50), (67.50, -225.50)], 2.4)

# TANK_N: dco_core (+22.46, -36) -> right spine x=+57.50 down to y=-376.50
b.via("TopMetal1", "TopMetal2", 22.46, -36.00, vt2=1)
b.wire("TopMetal2", [
    (22.46, -36.00), (57.50, -36.00), (57.50, -376.50),
], 3.0)

# Tap TANK_N -> classd_pa (+67.50, -239.50) on TM1
b.via("TopMetal1", "TopMetal2", 57.50, -239.50, vt2=1)
b.wire("TopMetal1", [(57.50, -239.50), (67.50, -239.50)], 2.4)

# Tap TANK_N -> pvt_bank (-56.00, -262.20) & var_banks (-80.00, -450.75) via TM1 bridge at y=-376.50
b.via("TopMetal1", "TopMetal2",  57.50, -376.50, vt2=1)
b.wire("TopMetal1", [(57.50, -376.50), (-56.00, -376.50)], 2.4)
b.via("TopMetal1", "TopMetal2", -56.00, -376.50, vt2=1)
b.wire("TopMetal2", [(-56.00, -262.20), (-56.00, -450.75), (-80.00, -450.75)], 2.4)
b.via("TopMetal1", "TopMetal2", -56.00, -262.20, vt2=1)
b.via("TopMetal1", "TopMetal2", -80.00, -450.75, vt2=1)

# VCT (internal): dco_core (0, -3.5) TM2 -> var_banks (-52.75, -466.28) M2
b.wire("TopMetal2", [
    (0.00, -3.50), (0.00, -382.00), (-46.00, -382.00),
    (-46.00, -466.28), (-52.75, -466.28),
], 2.4)
b.via("Metal2", "TopMetal2", -52.75, -466.28, cols=2, rows=2, vt1=1, vt2=1)

# ---------------------------------------------------------------------------
# 3. Buffer-to-Prescaler Clock Tap (B_OUT_P -> CLK_IN via M5 drop + M4 bridge)
# ---------------------------------------------------------------------------
b.via("Metal2", "Metal5", OX_PA + 70.00, OY_PA + 34.60, cols=2, rows=2)
b.wire("Metal5", [(OX_PA + 70.00, OY_PA + 34.60), (OX_PA + 70.00, -286.00)], 0.6)
b.via("Metal4", "Metal5", OX_PA + 70.00, -286.00, cols=2, rows=2)
b.wire("Metal4", [
    (OX_PA + 70.00, -286.00), (OX_DIV - 11.50, -286.00),
    (OX_DIV - 11.50, OY_DIV + 4.90), (OX_DIV - 6.80, OY_DIV + 4.90),
], 0.6)
b.via("Metal2", "Metal4", OX_DIV - 6.80, OY_DIV + 4.90, cols=2, rows=2)

# ---------------------------------------------------------------------------
# 4. Compact Power & Ground Distribution (VDD_DCO, VSS, isolated VDD_PA)
# ---------------------------------------------------------------------------
X_WEST  = -163.00
X_EAST  =  223.00
Y_SOUTH = -502.00

# VDD_DCO: extend pvt_bank M5 trunk (x=-68) UP to dco_core (-73, -48.6) & West edge
x_pvt_vdd = OX_PVT + 66.00   # -68.00
y_pvt_vdd_top = OY_PVT + 11.37 + 38.5 * 5  # -156.13
y_pvt_vdd_bot = OY_PVT + 11.37             # -348.63

b.wire("Metal5", [(x_pvt_vdd, -376.00), (x_pvt_vdd, -48.60)], 2.4)
b.via("Metal4", "Metal5", x_pvt_vdd, -48.60, cols=3, rows=3)
b.wire("Metal4", [(X_WEST, -48.60), (-73.00, -48.60), (x_pvt_vdd, -48.60)], 2.4)

# VDD_DCO channel bus (y=-376.00 M4) -> var_banks M5 trunk (x=+181.08) & prescaler_div4 (x=+212.20)
x_var_vdd = OX_VAR + 211.08  # +181.08
x_div_pwr = OX_DIV + 96.20   # +212.20
b.via("Metal4", "Metal5", x_pvt_vdd, -376.00, cols=3, rows=3)
b.wire("Metal4", [(x_pvt_vdd, -376.00), (x_div_pwr, -376.00)], 2.4)
b.via("Metal4", "Metal5", x_var_vdd, -376.00, cols=3, rows=3)
b.wire("Metal5", [(x_var_vdd, -376.00), (x_var_vdd, OY_VAR + 96.60)], 2.4)
b.via("Metal4", "Metal5", x_div_pwr, -376.00, cols=3, rows=3)
b.wire("Metal5", [(x_div_pwr, -376.00), (x_div_pwr, OY_DIV + 8.87)], 2.0)
b.via("Metal4", "Metal5", x_div_pwr, OY_DIV + 8.87, cols=3, rows=3)

# VSS: dco_core (+52, -83) -> pvt_bank M5 trunk (x=-63) via y=-137.00 M4 channel
x_pvt_vss = OX_PVT + 71.00   # -63.00
y_pvt_vss_top = OY_PVT - 8.63 + 38.5 * 5   # -176.13
b.via("Metal4", "Metal5", 52.00, -83.00, cols=3, rows=3)
b.wire("Metal5", [(52.00, -83.00), (52.00, -137.00)], 2.4)
b.via("Metal4", "Metal5", 52.00, -137.00, cols=3, rows=3)
b.wire("Metal4", [(x_pvt_vss, -137.00), (52.00, -137.00)], 2.4)
b.via("Metal4", "Metal5", x_pvt_vss, -137.00, cols=3, rows=3)
b.wire("Metal5", [(x_pvt_vss, -381.00), (x_pvt_vss, -137.00)], 2.4)

# VSS channel bus (y=-381.00 M4) -> var_banks M5 trunk (x=+186.08) -> classd_pa/prescaler M5 trunk (x=+216.00) -> East
x_var_vss = OX_VAR + 216.08  # +186.08
x_pa_vss  = OX_PA  + 96.00   # +216.00
b.via("Metal4", "Metal5", x_pvt_vss, -381.00, cols=3, rows=3)
b.wire("Metal4", [(x_pvt_vss, -381.00), (X_EAST, -381.00)], 2.4)
b.via("Metal4", "Metal5", x_var_vss, -381.00, cols=3, rows=3)
b.wire("Metal5", [(x_var_vss, -381.00), (x_var_vss, OY_VAR + 72.37)], 2.4)
b.via("Metal4", "Metal5", x_pa_vss, -381.00, cols=3, rows=3)
b.wire("Metal5", [(x_pa_vss, -381.00), (x_pa_vss, OY_PA - 8.63)], 2.4)
b.wire("Metal4", [(x_div_pwr, OY_DIV - 8.13), (x_pa_vss, OY_DIV - 8.13)], 1.6)
b.via("Metal4", "Metal5", x_pa_vss, OY_DIV - 8.13, cols=3, rows=3)

# Isolated VDD_PA exit from top of classd_pa VDD_PA M5 trunk (x=+211, y=-20.13) -> East edge
y_pa_vdd_top = OY_PA + 247.87
b.via("Metal4", "Metal5", OX_PA + 91.00, y_pa_vdd_top, cols=3, rows=3)
b.wire("Metal4", [(OX_PA + 91.00, y_pa_vdd_top), (X_EAST, y_pa_vdd_top)], 3.0)

# ---------------------------------------------------------------------------
# 5. Promote All 33 Macro Ports to Perimeter Pins
# ---------------------------------------------------------------------------
b.pin("Metal4",    "VDD_DCO", X_WEST, -48.60,       size_um=3.0)
b.pin("Metal4",    "VDD_PA",  X_EAST, y_pa_vdd_top, size_um=3.0)
b.pin("Metal4",    "VSS",     X_EAST, -381.00,      size_um=3.0)
b.pin("TopMetal2", "TANK_P",  -85.00, -136.50,      size_um=3.0)
b.pin("TopMetal2", "TANK_N",   57.50, -136.50,      size_um=3.0)

# West Edge: RF_DCO_EN (with M3 antenna jumper) + PVT0..5
b.wire("Metal2", [(-64.00, -76.50), (-80.00, -76.50)], 0.6)
b.via("Metal2", "Metal3", -80.00, -76.50, cols=2, rows=2)
b.wire("Metal3", [(-80.00, -76.50), (-83.00, -76.50)], 0.6)
b.via("Metal2", "Metal3", -83.00, -76.50, cols=2, rows=2)
b.wire("Metal2", [(-83.00, -76.50), (X_WEST, -76.50)], 0.6)
b.pin("Metal2", "RF_DCO_EN", X_WEST, -76.50, size_um=1.0)

for k in range(6):
    px, py = OX_PVT + 0.41, OY_PVT + 6.00 + 38.5 * k
    b.via("Metal2", "Metal3", px, py, cols=2, rows=2)
    b.wire("Metal2", [(px, py), (X_WEST, py)], 0.6)
    b.pin("Metal2", f"PVT{k}", X_WEST, py, size_um=1.0)

# South Edge: ACQ0..5, DCO_DITH, TRK0..7 via short M4 offsets + TM1 antenna jumpers + M5 drops
var_pin_specs = [
    # Row 0 (dx = -3.0)
    ("ACQ0",      0.41, -2.00, -3.0),
    ("ACQ1",     11.17, -2.00, -3.0),
    ("ACQ2",     28.32, -2.00, -3.0),
    ("ACQ3",     47.88, -2.00, -3.0),
    ("ACQ4",     72.25, -2.00, -3.0),
    ("ACQ5",    106.20, -2.00, -3.0),
    # Row 1 (dx = +3.0)
    ("DCO_DITH",  0.41, 25.00, +3.0),
    ("TRK0",     11.11, 25.00, +3.0),
    ("TRK1",     27.00, 25.00, +3.0),
    ("TRK2",     44.05, 25.00, +3.0),
    ("TRK3",     63.37, 25.00, +3.0),
    ("TRK4",     87.25, 25.00, +3.0),
    ("TRK5",    120.25, 25.00, +3.0),
    # Row 2 (dx = +6.0)
    ("TRK6",      0.41, 52.00, +6.0),
    # Row 3 (dx = -6.0)
    ("TRK7",      0.41, 79.00, -6.0),
]
for pname, lx, ly, dx in var_pin_specs:
    px, py = OX_VAR + lx, OY_VAR + ly
    xm5 = px + dx
    b.via("Metal3", "Metal4", px, py, cols=2, rows=2)
    b.wire("Metal4", [(px, py), (xm5, py)], 0.6)
    b.via("Metal4", "TopMetal1", xm5, py, cols=2, rows=2, vt1=1)
    b.wire("TopMetal1", [(xm5, py), (xm5, py - 3.5)], 2.0)
    b.via("Metal5", "TopMetal1", xm5, py - 3.5, cols=2, rows=2, vt1=1)
    b.wire("Metal5", [(xm5, py - 3.5), (xm5, Y_SOUTH)], 0.6)
    b.pin("Metal5", pname, xm5, Y_SOUTH, size_um=1.0)

# East Edge: RF_PA_EN, PA_PWR0, PA_PWR1 (routed down left of prescaler_div4 into y=-322..-330 channel)
b.wire("Metal5", [(OX_PA - 10.00, OY_PA + 5.60), (OX_PA - 10.00, -284.00)], 0.8)
b.via("Metal4", "Metal5", OX_PA - 10.00, -284.00, cols=2, rows=2)
b.wire("Metal4", [(OX_PA - 10.00, -284.00), (102.00, -284.00)], 0.8)
b.via("Metal4", "Metal5", 102.00, -284.00, cols=2, rows=2)
b.wire("Metal5", [(102.00, -284.00), (102.00, -322.00)], 0.8)
b.via("Metal4", "Metal5", 102.00, -322.00, cols=2, rows=2)
b.wire("Metal4", [(102.00, -322.00), (X_EAST, -322.00)], 0.8)
b.pin("Metal4", "RF_PA_EN", X_EAST, -322.00, size_um=1.0)

for pname, ly, x_drop, y_bus in [
    ("PA_PWR0", 4.20, OX_PA - 29.00, -326.00),
    ("PA_PWR1", 2.80, OX_PA - 32.00, -330.00),
]:
    px, py = OX_PA - 26.00, OY_PA + ly
    b.wire("Metal2", [(px, py), (x_drop, py)], 0.6)
    b.via("Metal2", "Metal5", x_drop, py, cols=2, rows=2)
    b.wire("Metal5", [(x_drop, py), (x_drop, y_bus)], 0.6)
    b.via("Metal4", "Metal5", x_drop, y_bus, cols=2, rows=2)
    b.wire("Metal4", [(x_drop, y_bus), (X_EAST, y_bus)], 0.8)
    b.pin("Metal4", pname, X_EAST, y_bus, size_um=1.0)

# East Edge: PA_OUT_P, PA_OUT_N (TopMetal1) & CLK_DIV4 (Metal2)
for pname, lx, ly in [("PA_OUT_P", 80.00, 130.00), ("PA_OUT_N", 85.00, 164.00)]:
    px, py = OX_PA + lx, OY_PA + ly
    b.via("Metal5", "TopMetal1", px, py, cols=2, rows=2, vt1=2)
    b.wire("TopMetal1", [(px, py), (X_EAST, py)], 3.0)
    b.pin("TopMetal1", pname, X_EAST, py, size_um=3.0)

b.wire("Metal2", [(OX_DIV + 96.20, OY_DIV - 0.70), (X_EAST, OY_DIV - 0.70)], 0.8)
b.pin("Metal2", "CLK_DIV4", X_EAST, OY_DIV - 0.70, size_um=1.0)

# ---------------------------------------------------------------------------
# 6. Inductor Fill Keepout (Activ/GatPoly/M1..M5/TM1/TM2 .nofill over ind_2g4)
# ---------------------------------------------------------------------------
NOFILL_LAYERS = [
    (1, 23), (5, 23),
    (8, 23), (10, 23), (30, 23), (50, 23), (67, 23),
    (126, 23), (134, 23),
]
ind_ly = pya.Layout()
ind_ly.read("layout/neelshin_ind_2g4.gds")
ibb = ind_ly.top_cell().dbbox()
kx0 = OX_DCO + ibb.left - 10.0
ky0 = max(OY_DCO + ibb.bottom - 5.0, OY_DCO - 5.0)
kx1 = OX_DCO + ibb.right + 10.0
ky1 = OY_DCO + ibb.top + 10.0
for ldt in NOFILL_LAYERS:
    b.box(ldt, kx0, ky0, kx1, ky1)

# ---------------------------------------------------------------------------
# 7. Normalize origin so prBoundary starts at (0, 0) on 0.48 um site grid
# ---------------------------------------------------------------------------
bb = b.top.dbbox()
dx = -(bb.left - 2.0)
dy = -(bb.bottom - 2.0)
b.top.transform(pya.Trans(snap(dx), snap(dy)))

bb2 = b.top.dbbox()
w_grid = math.ceil((bb2.right + 2.0) / 0.48) * 0.48
h_grid = math.ceil((bb2.top + 2.0) / 0.48) * 0.48
b.box(L_PRBOUND, 0.0, 0.0, w_grid, h_grid)

out_gds = "layout/neelshin_rf_tx_top.gds"
b.ly.write(out_gds)
print(f"[PASS] Wrote {out_gds} origin=(0,0) prBoundary=({w_grid:.2f} um x {h_grid:.2f} um) shift=({dx:.2f}, {dy:.2f})")
