import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pya
from rf_layout_lib import (
    SG13Builder, L_M1, L_M2, L_M3, L_M4, L_M5, L_TM1, L_NWELL, L_PRBOUND
)

W_UM = 123.84
H_UM = 136.08
LD_MAP = {
    "Metal1": L_M1, "Metal2": L_M2, "Metal3": L_M3,
    "Metal4": L_M4, "Metal5": L_M5, "TopMetal1": L_TM1,
}

class AMSAnaGenerator(SG13Builder):
    def __init__(self):
        super().__init__("neelshin_ams_ana")
        self.net_ports = {}   # net -> list of (layer, x, y)
        self.occ = {k: [] for k in LD_MAP}  # layer -> list of (x1, y1, x2, y2, net)
        self.vias = {k: [] for k in LD_MAP} # layer -> list of (x, y, rad)
        self.dev_counts = {}
        self.nw_lv = []
        self.nw_hv_top = []
        self.nw_hv_bot = []

    def count_dev(self, kind):
        self.dev_counts[kind] = self.dev_counts.get(kind, 0) + 1

    def add_port(self, net, layer_name, x, y):
        self.net_ports.setdefault(net, []).append((layer_name, round(x, 3), round(y, 3)))

    def rect(self, net, layer_name, x1, y1, x2, y2):
        xa, xb = sorted((round(x1, 3), round(x2, 3)))
        ya, yb = sorted((round(y1, 3), round(y2, 3)))
        self.box(LD_MAP[layer_name], xa, ya, xb, yb)
        self.occ[layer_name].append((xa, ya, xb, yb, net))

    def is_free(self, layer_name, x1, y1, x2, y2, net, clr=0.34):
        xa, xb = sorted((x1, x2))
        ya, yb = sorted((y1, y2))
        for ox1, oy1, ox2, oy2, onet in self.occ[layer_name]:
            if onet == net:
                continue
            if not (xb + clr <= ox1 or xa - clr >= ox2 or yb + clr <= oy1 or ya - clr >= oy2):
                return False
        return True

    def seg(self, net, layer_name, x1, y1, x2, y2, w=0.22):
        hw = w / 2.0
        if abs(x1 - x2) < 1e-6:
            self.rect(net, layer_name, x1 - hw, min(y1, y2) - hw, x1 + hw, max(y1, y2) + hw)
        else:
            self.rect(net, layer_name, min(x1, x2) - hw, y1 - hw, max(x1, x2) + hw, y1 + hw)

    def via_clear(self, lyr, x, y, rad=0.28):
        for vx, vy, vrad in self.vias[lyr]:
            if max(abs(x - vx), abs(y - vy)) < (rad + vrad):
                return False
        return True

    def drop_via(self, net, b_layer, t_layer, x, y, cols=1, rows=1):
        self.via(b_layer, t_layer, x, y, cols=cols, rows=rows)
        order = ["Metal1", "Metal2", "Metal3", "Metal4", "Metal5", "TopMetal1"]
        i0, i1 = sorted((order.index(b_layer), order.index(t_layer)))
        for idx in range(i0, i1 + 1):
            lyr = order[idx]
            hw = 0.65 if lyr == "TopMetal1" else (0.42 if cols >= 2 else 0.16)
            vrad = 0.55 if cols >= 2 else 0.28
            self.occ[lyr].append((round(x - hw, 3), round(y - hw, 3),
                                  round(x + hw, 3), round(y + hw, 3), net))
            self.vias[lyr].append((round(x, 3), round(y, 3), vrad))

    def mos(self, kind, w_um, l_um, ng, ox, oy, gate_side, s_net, d_net, g_net,
            nw_group=None, register_ports=True):
        m = self.place_mos(kind, w_um, l_um, ng, ox, oy, gate_side=gate_side)
        self.count_dev(kind)
        if m["nwell"] is not None and nw_group is not None:
            nw_group.append(m["nwell"])
        if register_ports:
            for net, pt in ((s_net, m["S"]), (d_net, m["D"]), (g_net, m["G"])):
                self.add_port(net, "Metal1", pt[0], pt[1])
        return m

    def place_row(self, specs, kind, x_start, x_max, y_rows, gate_side, gap_x, nw_group=None):
        r_idx = 0
        x_cur = x_start
        for w, l, ng, sn, dn, gn in specs:
            # Estimate width conservatively before placing to decide row wrap
            est_w = max(1.5, ng * (l + 0.55) + 1.0)
            if x_cur + est_w > x_max and r_idx + 1 < len(y_rows):
                r_idx += 1
                x_cur = x_start
            m = self.mos(kind, w, l, ng, x_cur, y_rows[r_idx], gate_side, sn, dn, gn, nw_group)
            x_cur = round(m["bbox"][2] + gap_x, 2)
        assert x_cur <= x_max + 2.5, f"{kind} row overflow: x_cur={x_cur} > {x_max}"

    def rhigh_u(self, w_um, l_um, ox, oy, a_net, b_net):
        lb = self.add_pcell_flat(
            "rhigh", {"Calculate": "R", "w": f"{w_um:.3f}u", "l": f"{l_um:.3f}u", "b": "0", "m": "1"},
            ox, oy
        )
        self.count_dev("rhigh")
        dbu = self.ly.dbu
        m1s = sorted(lb[L_M1], key=lambda b: b.center().y)
        pa = (m1s[0].center().x * dbu, m1s[0].center().y * dbu)
        pb = (m1s[-1].center().x * dbu, m1s[-1].center().y * dbu)
        self.add_port(a_net, "Metal1", pa[0], pa[1])
        self.add_port(b_net, "Metal1", pb[0], pb[1])
        return pa, pb

    def rppd_u(self, w_um, l_um, ox, oy, a_net, b_net):
        r = self.place_rppd(w_um, l_um, ox, oy)
        self.count_dev("rppd")
        self.add_port(a_net, "Metal1", r["A"][0], r["A"][1])
        self.add_port(b_net, "Metal1", r["B"][0], r["B"][1])
        return r["A"], r["B"]

    def build(self):
        self.box(L_PRBOUND, 0.0, 0.0, W_UM, H_UM)

        # =====================================================================
        # 1. BAND 1 (y = 95..128 um): 1.2V LV Logic + Level-Shifter LV + ROSC
        # =====================================================================
        # 26 LV PMOS devices (exact CDL match)
        lv_pmos_specs = [
            # Top OR gate (3)
            (1.0, 0.13, 1, "VDD",     "OR_M",       "AMS_LDO_EN"),
            (1.0, 0.13, 1, "OR_M",    "BG_EN_B",    "AMS_ROSC_EN"),
            (1.0, 0.13, 1, "VDD",     "BG_EN_LV",   "BG_EN_B"),
            # Level-shifter LV inverters (2)
            (0.8, 0.13, 1, "VDD",     "LSBG_INB",   "BG_EN_LV"),
            (0.8, 0.13, 1, "VDD",     "LSLDO_INB",  "AMS_LDO_EN"),
            # ROSC mux + bias mirror + NAND2 (7)
            (0.8, 0.13, 1, "VDD",     "SMUX_B",     "AMS_SENS_MUX"),
            (1.0, 0.13, 1, "VBE_INT", "V_CTRL",     "AMS_SENS_MUX"),
            (1.0, 0.13, 1, "SENS_AIN","V_CTRL",     "SMUX_B"),
            (4.0, 0.50, 2, "VDD",     "VBP",        "VBP"),
            (2.0, 0.50, 1, "VDD",     "VBN",        "VBP"),
            (1.0, 0.25, 1, "VDD",     "N1",         "AMS_ROSC_EN"),
            (1.0, 0.25, 1, "VDD",     "N1",         "N7"),
            # 6 CS inverter stages (12)
            (1.0, 0.50, 1, "VDD",     "PH1",        "VBP"),
            (1.0, 0.25, 1, "PH1",     "N2",         "N1"),
            (1.0, 0.50, 1, "VDD",     "PH2",        "VBP"),
            (1.0, 0.25, 1, "PH2",     "N3",         "N2"),
            (1.0, 0.50, 1, "VDD",     "PH3",        "VBP"),
            (1.0, 0.25, 1, "PH3",     "N4",         "N3"),
            (1.0, 0.50, 1, "VDD",     "PH4",        "VBP"),
            (1.0, 0.25, 1, "PH4",     "N5",         "N4"),
            (1.0, 0.50, 1, "VDD",     "PH5",        "VBP"),
            (1.0, 0.25, 1, "PH5",     "N6",         "N5"),
            (1.0, 0.50, 1, "VDD",     "PH6",        "VBP"),
            (1.0, 0.25, 1, "PH6",     "N7",         "N6"),
            # Output buffer PMOS (2)
            (1.2, 0.13, 1, "VDD",     "OB",         "N7"),
            (2.4, 0.13, 1, "VDD",     "ROSC_RAW",   "OB"),
        ]
        self.place_row(lv_pmos_specs, "pmos", 4.0, 112.0, [119.0, 111.5], "bot", 1.5, self.nw_lv)

        # Unified 1.2V VDD NWell island + ntap1 ties
        for tx in (6.0, 22.0, 40.0, 58.0, 76.0, 94.0, 108.0):
            nt = self.place_tap("ntap1", tx, 124.5, 1.0, 0.78)
            self.nw_lv.append(nt["nwell"])
            self.add_port("VDD", "Metal1", nt["M1"][0], nt["M1"][1])
        self.box(L_NWELL,
                 min(b[0] for b in self.nw_lv) - 0.2,
                 min(b[1] for b in self.nw_lv) - 0.2,
                 max(b[2] for b in self.nw_lv) + 0.2,
                 max(b[3] for b in self.nw_lv) + 0.2)

        # 33 LV NMOS devices (exact CDL match)
        lv_nmos_specs = [
            # Top OR gate (3)
            (0.5, 0.13, 1, "VSS",     "BG_EN_B",    "AMS_LDO_EN"),
            (0.5, 0.13, 1, "VSS",     "BG_EN_B",    "AMS_ROSC_EN"),
            (0.5, 0.13, 1, "VSS",     "BG_EN_LV",   "BG_EN_B"),
            # Level-shifter LV inverters (2)
            (0.4, 0.13, 1, "VSS",     "LSBG_INB",   "BG_EN_LV"),
            (0.4, 0.13, 1, "VSS",     "LSLDO_INB",  "AMS_LDO_EN"),
            # ROSC mux + V2I + mirror + NAND2 (8)
            (0.4, 0.13, 1, "VSS",     "SMUX_B",     "AMS_SENS_MUX"),
            (0.5, 0.13, 1, "VBE_INT", "V_CTRL",     "SMUX_B"),
            (0.5, 0.13, 1, "SENS_AIN","V_CTRL",     "AMS_SENS_MUX"),
            (2.0, 0.50, 1, "N_DEG",   "VBP",        "V_CTRL"),
            (2.0, 0.13, 1, "VSS",     "N_DEN",      "AMS_ROSC_EN"),
            (1.0, 0.50, 1, "VSS",     "VBN",        "VBN"),
            (0.8, 0.25, 1, "NM0",     "N1",         "AMS_ROSC_EN"),
            (0.8, 0.25, 1, "VSS",     "NM0",        "N7"),
            # 6 CS stages (18)
            (0.5, 0.25, 1, "NL1",     "N2",         "N1"),
            (0.5, 0.50, 1, "VSS",     "NL1",        "VBN"),
            (2.0, 0.60, 1, "VSS",     "VSS",        "N2"),
            (0.5, 0.25, 1, "NL2",     "N3",         "N2"),
            (0.5, 0.50, 1, "VSS",     "NL2",        "VBN"),
            (2.0, 0.60, 1, "VSS",     "VSS",        "N3"),
            (0.5, 0.25, 1, "NL3",     "N4",         "N3"),
            (0.5, 0.50, 1, "VSS",     "NL3",        "VBN"),
            (2.0, 0.60, 1, "VSS",     "VSS",        "N4"),
            (0.5, 0.25, 1, "NL4",     "N5",         "N4"),
            (0.5, 0.50, 1, "VSS",     "NL4",        "VBN"),
            (2.0, 0.60, 1, "VSS",     "VSS",        "N5"),
            (0.5, 0.25, 1, "NL5",     "N6",         "N5"),
            (0.5, 0.50, 1, "VSS",     "NL5",        "VBN"),
            (2.0, 0.60, 1, "VSS",     "VSS",        "N6"),
            (0.5, 0.25, 1, "NL6",     "N7",         "N6"),
            (0.5, 0.50, 1, "VSS",     "NL6",        "VBN"),
            (2.0, 0.60, 1, "VSS",     "VSS",        "N7"),
            # Output buffer NMOS (2)
            (0.6, 0.13, 1, "VSS",     "OB",         "N7"),
            (1.2, 0.13, 1, "VSS",     "ROSC_RAW",   "OB"),
        ]
        self.place_row(lv_nmos_specs, "nmos", 4.0, 112.0, [97.5, 104.5], "top", 1.5)

        # XR_deg (rppd 0.5u x 30u) at East of Band 1 (clear of all LV MOS)
        self.rppd_u(0.5, 30.0, 117.5, 96.0, "N_DEG", "N_DEN")

        # =====================================================================
        # 2. BAND 2 (y = 35..84 um): 3x3 PNP + 28x rhigh + HV OTAs/LS/Mirrors
        # =====================================================================
        # 3x3 Common-Centroid pnpMPA (Q1 at center, Q2_0..7 perimeter)
        pnp_emitters = ["E8", "E8", "E8", "E8", "VBE_INT", "E8", "E8", "E8", "E8"]
        for idx, enet in enumerate(pnp_emitters):
            r, c = divmod(idx, 3)
            cx = 7.5 + c * 7.2
            cy = 51.0 + r * 7.6
            self.add_pcell_flat("pnpMPA", {"w": "1.000u", "l": "2.000u"}, cx, cy)
            self.count_dev("pnpMPA")
            self.rect("VSS", "Metal1", cx - 0.30, cy - 3.01, cx + 0.30, cy - 1.38)
            self.add_port("VSS", "Metal1", cx, cy - 2.83)
            self.add_port(enet, "Metal1", cx, cy)

        # 27 matched rhigh units in 3 rows x 9 cols (x = 28.5..60.5, y = 47.5..79.5)
        rhigh_list = [
            (1.0, 7.35, "VB",       "E8"),
            (1.0, 7.00, "VBE_INT",  "R2A_1"),
            (1.0, 7.00, "R2A_1",    "R2A_2"),
            (1.0, 7.00, "R2A_2",    "R2A_3"),
            (1.0, 7.00, "R2A_3",    "R2A_4"),
            (1.0, 7.00, "R2A_4",    "R2A_5"),
            (1.0, 7.00, "R2A_5",    "R2A_6"),
            (1.0, 7.00, "R2A_6",    "VSS"),
            (1.0, 3.95, "R3_3",     "VSS"),
            (1.0, 7.00, "VB",       "R2B_1"),
            (1.0, 7.00, "R2B_1",    "R2B_2"),
            (1.0, 7.00, "R2B_2",    "R2B_3"),
            (1.0, 7.00, "R2B_3",    "R2B_4"),
            (1.0, 7.00, "R2B_4",    "R2B_5"),
            (1.0, 7.00, "R2B_5",    "R2B_6"),
            (1.0, 7.00, "R2B_6",    "VSS"),
            (1.0, 7.00, "VREF_TEST","R3_1"),
            (1.0, 7.00, "R3_1",     "R3_2"),
            (1.0, 7.00, "R3_2",     "R3_3"),
            (1.0, 7.00, "VREG_1V2", "FT1"),
            (1.0, 7.00, "FT1",      "FT2"),
            (1.0, 7.00, "FT2",      "FT3"),
            (1.0, 7.00, "FT3",      "VFB"),
            (1.0, 7.00, "VFB",      "FB1"),
            (1.0, 7.00, "FB1",      "FB2"),
            (1.0, 7.00, "FB2",      "FB3"),
            (1.0, 7.00, "FB3",      "VSS"),
        ]
        for idx, (rw, rl, na, nb) in enumerate(rhigh_list):
            row, col = divmod(idx, 9)
            self.rhigh_u(rw, rl, 28.5 + col * 3.8, 47.5 + row * 11.5, na, nb)

        # XR_su (rhigh 0.5u x 40u) at x = 63.5, y = 45.0
        self.rhigh_u(0.5, 40.0, 63.5, 45.0, "SU_N", "SU_B")

        # 24 core HV PMOS devices across 3 auto-wrapped rows (y = 75.5, 65.0, 54.5)
        hv_pmos_specs = [
            # LS_BG (4) & LS_LDO (4)
            (0.5, 1.00, 1, "VDDA_1V8", "LSBG_NB",   "LSBG_NP"),
            (0.5, 1.00, 1, "VDDA_1V8", "LSBG_NP",   "LSBG_NB"),
            (2.0, 0.45, 1, "VDDA_1V8", "BG_EN_HV",  "LSBG_NB"),
            (2.0, 0.45, 1, "VDDA_1V8", "BG_EN_HVB", "BG_EN_HV"),
            (0.5, 1.00, 1, "VDDA_1V8", "LSLDO_NB",  "LSLDO_NP"),
            (0.5, 1.00, 1, "VDDA_1V8", "LSLDO_NP",  "LSLDO_NB"),
            (2.0, 0.45, 1, "VDDA_1V8", "LDO_EN_HV", "LSLDO_NB"),
            (2.0, 0.45, 1, "VDDA_1V8", "LDO_ENHVB", "LDO_EN_HV"),
            # Bandgap mirrors (3) + off/startup (4)
            (12.0,1.00, 3, "VDDA_1V8", "VBE_INT",   "VG_BG"),
            (12.0,1.00, 3, "VDDA_1V8", "VB",        "VG_BG"),
            (12.0,1.00, 3, "VDDA_1V8", "VREF_TEST", "VG_BG"),
            (2.0, 0.45, 1, "VDDA_1V8", "VG_BG",     "BG_EN_HV"),
            (1.0, 0.45, 1, "VDDA_1V8", "SU_N",      "BG_EN_HV"),
            (12.0,1.00, 3, "VDDA_1V8", "SU_N",      "VG_BG"),
            (1.0, 1.00, 1, "VDDA_1V8", "SU_DRV",    "SU_N"),
            # BG OTA PMOS (4)
            (16.0,0.45, 4, "VDDA_1V8", "BG_TAILS",  "BG_EN_HVB"),
            (8.0, 1.00, 2, "BG_TAILS", "BG_TAIL",   "VG_BG"),
            (24.0,0.80, 6, "BG_TAIL",  "BG_NM",     "R2B_3"),
            (24.0,0.80, 6, "BG_TAIL",  "VG_BG",     "R2A_3"),
            # LDO off (1) + LDO OTA PMOS (4)
            (2.0, 0.45, 1, "VDDA_1V8", "VG_PASS",   "LDO_EN_HV"),
            (16.0,0.45, 4, "VDDA_1V8", "LDO_TAILS", "LDO_ENHVB"),
            (8.0, 1.00, 2, "LDO_TAILS","LDO_TAIL",  "VG_BG"),
            (24.0,0.80, 6, "LDO_TAIL", "LDO_NM",    "VFB"),
            (24.0,0.80, 6, "LDO_TAIL", "VG_PASS",   "VREF_TEST"),
        ]
        self.place_row(hv_pmos_specs, "pmosHV", 67.5, 119.5, [75.5, 65.0, 54.5], "bot", 1.8, self.nw_hv_top)

        for tx, ty in ((72.0, 81.5), (92.0, 81.5), (112.0, 81.5), (71.5, 51.5), (81.5, 51.5)):
            nt = self.place_tap("ntap1", tx, ty, 1.0, 0.78)
            self.nw_hv_top.append(nt["nwell"])
            self.add_port("VDDA_1V8", "Metal1", nt["M1"][0], nt["M1"][1])
        self.box(L_NWELL,
                 min(b[0] for b in self.nw_hv_top) - 0.2,
                 min(b[1] for b in self.nw_hv_top) - 0.2,
                 max(b[2] for b in self.nw_hv_top) + 0.2,
                 max(b[3] for b in self.nw_hv_top) + 0.2)

        # 17 HV NMOS devices across 2 auto-wrapped rows (y = 44.5, 35.5; well below HV PMOS NWell)
        hv_nmos_specs = [
            (2.0, 0.45, 1, "VSS",      "LSBG_NB",   "BG_EN_LV"),
            (2.0, 0.45, 1, "VSS",      "LSBG_NP",   "LSBG_INB"),
            (1.0, 0.45, 1, "VSS",      "BG_EN_HV",  "LSBG_NB"),
            (1.0, 0.45, 1, "VSS",      "BG_EN_HVB", "BG_EN_HV"),
            (2.0, 0.45, 1, "VSS",      "LSLDO_NB",  "AMS_LDO_EN"),
            (2.0, 0.45, 1, "VSS",      "LSLDO_NP",  "LSLDO_INB"),
            (1.0, 0.45, 1, "VSS",      "LDO_EN_HV", "LSLDO_NB"),
            (1.0, 0.45, 1, "VSS",      "LDO_ENHVB", "LDO_EN_HV"),
            (1.0, 0.45, 1, "VSS",      "SU_B",      "BG_EN_HV"),
            (3.0, 0.45, 1, "VSS",      "SU_DRV",    "SU_N"),
            (1.0, 0.45, 1, "VSS",      "VG_BG",     "SU_DRV"),
            (4.0, 1.50, 2, "BG_NSCOM", "BG_NM",     "BG_NM"),
            (4.0, 1.50, 2, "BG_NSCOM", "VG_BG",     "BG_NM"),
            (8.0, 0.45, 2, "VSS",      "BG_NSCOM",  "BG_EN_HV"),
            (4.0, 1.50, 2, "LDO_NSCOM","LDO_NM",    "LDO_NM"),
            (4.0, 1.50, 2, "LDO_NSCOM","VG_PASS",   "LDO_NM"),
            (8.0, 0.45, 2, "VSS",      "LDO_NSCOM", "LDO_EN_HV"),
        ]
        self.place_row(hv_nmos_specs, "nmosHV", 74.5, 121.0, [44.5, 35.5], "top", 1.5)

        # =====================================================================
        # 3. BAND 3 (y = 5..41 um): 4x4 LDO Pass Array (1440u) + MIM Caps
        # =====================================================================
        pass_cols = {}  # col -> list of (s_y, d_y)
        for idx in range(16):
            r, c = divmod(idx, 4)
            px = 4.0 + c * 17.5
            py = 7.0 + r * 8.8
            m = self.mos("pmosHV", 90.0, 0.45, 18, px, py, "bot",
                         "VDDA_1V8", "VREG_1V2", "VG_PASS", self.nw_hv_bot, register_ports=False)
            # Only register gate in general router; S & D get wide dedicated M4 power columns below
            self.add_port("VG_PASS", "Metal1", m["G"][0], m["G"][1])
            pass_cols.setdefault(c, []).append((px, m["S"][1], m["D"][1]))

        for tx in (12.0, 38.0, 64.0):
            nt = self.place_tap("ntap1", tx, 40.8, 1.0, 0.78)
            self.nw_hv_bot.append(nt["nwell"])
            self.add_port("VDDA_1V8", "Metal1", nt["M1"][0], nt["M1"][1])
        self.box(L_NWELL,
                 min(b[0] for b in self.nw_hv_bot) - 0.2,
                 min(b[1] for b in self.nw_hv_bot) - 0.2,
                 max(b[2] for b in self.nw_hv_bot) + 0.2,
                 max(b[3] for b in self.nw_hv_bot) + 0.2)

        # Dedicated low-IR M4 vertical power bars for the 4 pass-FET columns
        for c, rows in pass_cols.items():
            px = rows[0][0]
            x_vdda = round(px + 3.0, 2)
            x_vreg = round(px + 12.0, 2)
            self.rect("VDDA_1V8", "Metal4", x_vdda - 0.6, 5.8, x_vdda + 0.6, 40.5)
            self.rect("VREG_1V2", "Metal4", x_vreg - 0.6, 2.5, x_vreg + 0.6, 39.8)
            for _, sy, dy in rows:
                self.drop_via("VDDA_1V8", "Metal1", "Metal4", x_vdda, sy, cols=2, rows=2)
                self.drop_via("VREG_1V2", "Metal1", "Metal4", x_vreg, dy, cols=2, rows=2)
            # Stitch to M5 rails at y=3.0, 33.0 (VREG_1V2) and y=40.0 (VDDA_1V8)
            self.drop_via("VREG_1V2", "Metal4", "Metal5", x_vreg, 3.0, cols=2, rows=2)
            self.drop_via("VREG_1V2", "Metal4", "Metal5", x_vreg, 33.0, cols=2, rows=2)
            self.drop_via("VDDA_1V8", "Metal4", "Metal5", x_vdda, 40.0, cols=2, rows=2)
            nt_b = self.place_tap("ntap1", x_vdda - 0.5, 3.9, 1.0, 0.78)
            self.box(L_NWELL, nt_b["nwell"][0], nt_b["nwell"][1], nt_b["nwell"][2], 7.0)
            self.drop_via("VDDA_1V8", "Metal1", "Metal4", nt_b["M1"][0], nt_b["M1"][1], cols=1, rows=1)
            self.rect("VDDA_1V8", "Metal4", x_vdda - 0.6, nt_b["M1"][1] - 0.3, x_vdda + 0.6, 8.5)

        # Miller Rrz (rppd 0.5u x 5u) + Cc (22x22u) + Cbg (16x16u)
        self.rppd_u(0.5, 5.0, 76.2, 6.8, "VG_PASS", "C_MID")

        cc = self.place_cmim(22.0, 22.0, 80.2, 6.5)
        self.count_dev("cap_cmim")
        # Register Cc Metal5 + TopMetal1 keepout footprints
        self.occ["Metal5"].append((cc["bbox"][0] - 0.4, cc["bbox"][1] - 0.4,
                                   cc["bbox"][2] + 0.4, cc["bbox"][3] + 0.4, "VREG_1V2"))
        self.occ["TopMetal1"].append((cc["bbox"][0] - 0.4, cc["bbox"][1] - 0.4,
                                      cc["bbox"][2] + 0.4, cc["bbox"][3] + 0.4, "C_MID"))
        # Bottom plate (Metal5) straps directly South to VREG_1V2 M5 rail (y = 3.0)
        self.rect("VREG_1V2", "Metal5", 91.5, 2.4, 93.5, 7.2)
        # Top plate (TopMetal1) extends West outside Metal5 to x = 78.2 before dropping via
        self.rect("C_MID", "TopMetal1", 77.4, 16.5, cc["TOP"][0], 18.5)
        self.drop_via("C_MID", "Metal3", "TopMetal1", 78.2, 17.5, cols=2, rows=2)
        self.add_port("C_MID", "Metal3", 78.2, 17.5)

        cbg = self.place_cmim(16.0, 16.0, 106.2, 12.0)
        self.count_dev("cap_cmim")
        self.occ["Metal5"].append((cbg["bbox"][0] - 0.4, cbg["bbox"][1] - 0.4,
                                   cbg["bbox"][2] + 0.4, cbg["bbox"][3] + 0.4, "VDDA_1V8"))
        self.occ["TopMetal1"].append((cbg["bbox"][0] - 0.4, cbg["bbox"][1] - 0.4,
                                      cbg["bbox"][2] + 0.4, cbg["bbox"][3] + 0.4, "VG_BG"))
        # Bottom plate (Metal5) straps directly North to VDDA_1V8 M5 rail (y = 40.0)
        self.rect("VDDA_1V8", "Metal5", 112.5, 27.2, 114.5, 40.6)
        # Top plate (TopMetal1) extends South outside Metal5 to y = 8.2 before dropping via
        self.rect("VG_BG", "TopMetal1", 112.5, 7.4, 114.5, cbg["TOP"][1])
        self.drop_via("VG_BG", "Metal3", "TopMetal1", 113.5, 8.2, cols=2, rows=2)
        self.add_port("VG_BG", "Metal3", 113.5, 8.2)

        # =====================================================================
        # 4. SUBSTRATE TAPS & EXTERNAL BOUNDARY PINS
        # =====================================================================
        for sy, xs in [
            (2.0,   (5.0, 25.0, 45.0, 65.0, 85.0, 105.0)),
            (43.2,  (5.0, 25.0, 45.0, 60.0)),
            (32.0,  (82.0, 100.0, 118.0)),
            (89.0,  (5.0, 25.0, 45.0, 65.0, 85.0, 105.0, 120.0)),
            (133.0, (5.0, 25.0, 45.0, 65.0, 85.0, 105.0, 120.0)),
        ]:
            for sx in xs:
                pt = self.place_tap("ptap1", sx, sy, 1.0, 0.78)
                self.add_port("VSS", "Metal1", pt["M1"][0], pt["M1"][1])

        pins = [
            ("Metal3",    "ROSC_RAW",      0.5,  102.06, 0.6),
            ("Metal3",    "AMS_ROSC_EN",   0.5,  122.00, 0.6),
            ("Metal3",    "AMS_LDO_EN",   14.0,    0.50, 0.6),
            ("Metal3",    "AMS_SENS_MUX", 26.0,    0.50, 0.6),
            ("Metal3",    "SENS_AIN",    123.34, 110.00, 0.6),
            ("Metal3",    "VREF_TEST",   123.34,  75.00, 0.6),
            ("TopMetal1", "VREG_1V2",    122.50,  33.00, 2.0),
            ("TopMetal1", "VDDA_1V8",    122.50,  55.00, 2.0),
            ("TopMetal1", "VDD",          18.00, 135.08, 2.0),
            ("TopMetal1", "VSS",          24.00, 135.08, 2.0),
        ]
        for mname, pname, px, py, psz in pins:
            self.pin(mname, pname, px, py, psz)
            if mname != "TopMetal1":
                self.add_port(pname, mname, px, py)
            if mname == "Metal3":
                self.vias["Metal3"].append((round(px, 3), round(py, 3), 0.55))

        # =====================================================================
        # 5. POWER RAILS (M5 horizontal + TM1 vertical) & COLLISION-FREE ROUTER
        # =====================================================================
        self.build_power_grid()
        self.route_all_nets()
        self.check_no_shorts()

    def build_power_grid(self):
        # Horizontal Metal5 power rails (all strictly clear of Cc & Cbg Metal5 plates!)
        self.power_rails = {
            "VREG_1V2": [3.0, 33.0],
            "VDDA_1V8": [40.0, 83.0],
            "VSS":      [43.2, 88.5, 133.0],
            "VDD":      [129.0],
        }
        # VREG_1V2 M5 rails + TM1 vertical trunk (x=73.5) + East TM1 bar at y=33.0
        self.rect("VREG_1V2", "Metal5", 3.0, 2.2, 95.0, 3.8)
        self.rect("VREG_1V2", "Metal5", 3.0, 32.2, 76.0, 33.8)
        self.rect("VREG_1V2", "TopMetal1", 72.5, 2.2, 74.5, 34.0)
        self.rect("VREG_1V2", "TopMetal1", 72.5, 32.0, 123.5, 34.0)
        self.drop_via("VREG_1V2", "Metal5", "TopMetal1", 73.5, 3.0, cols=2, rows=2)
        self.drop_via("VREG_1V2", "Metal5", "TopMetal1", 73.5, 33.0, cols=2, rows=2)

        # VDDA_1V8 M5 rails + East TM1 trunk (x=122.5, y=39..84, clear of VREG_1V2 y=34)
        self.rect("VDDA_1V8", "Metal5", 3.0, 39.2, 123.2, 40.8)
        self.rect("VDDA_1V8", "Metal5", 66.0, 82.2, 123.2, 83.8)
        self.rect("VDDA_1V8", "TopMetal1", 121.5, 39.0, 123.5, 84.0)
        self.drop_via("VDDA_1V8", "Metal5", "TopMetal1", 122.5, 40.0, cols=2, rows=2)
        self.drop_via("VDDA_1V8", "Metal5", "TopMetal1", 122.5, 83.0, cols=2, rows=2)

        # VSS M5 rails + TM1 trunk at x=24.0 (y=42..135.5)
        for vy in (43.2, 88.5, 133.0):
            self.rect("VSS", "Metal5", 2.0, vy - 0.8, 122.5, vy + 0.8)
            self.drop_via("VSS", "Metal5", "TopMetal1", 24.0, vy, cols=2, rows=2)
        self.rect("VSS", "TopMetal1", 23.0, 42.2, 25.0, 135.5)

        # VDD M5 rail + TM1 trunk at x=18.0 (y=128..135.5)
        self.rect("VDD", "Metal5", 2.0, 128.2, 114.0, 129.8)
        self.rect("VDD", "TopMetal1", 17.0, 128.0, 19.0, 135.5)
        self.drop_via("VDD", "Metal5", "TopMetal1", 18.0, 129.0, cols=2, rows=2)

    def find_free_route(self, net, px, py, target_y, m_port, m_top):
        """Return (vx, ey) for a collision-free M2 escape (py -> ey -> vx) and M3 run (ey -> target_y)."""
        x0 = round(round(px / 0.60) * 0.60, 2)
        cands = [x0]
        for step in range(1, 190):
            for sgn in (1, -1):
                vx = round(x0 + sgn * step * 0.60, 2)
                if 1.4 <= vx <= W_UM - 1.4:
                    cands.append(vx)
        dy_list = [0.0] + [sgn * round(k * 0.56, 2) for k in range(1, 23) for sgn in (1, -1)]
        clr = 0.23
        for dy in dy_list:
            ey = round(py + dy, 3)
            if not (1.0 <= ey <= H_UM - 1.0):
                continue
            if m_top == "Metal4" and 0.005 < abs(ey - target_y) < 0.55:
                continue
            # Check M2 vertical jog from (px, py) to (px, ey)
            if abs(dy) > 1e-6:
                if not self.is_free("Metal2", px - 0.11, min(py, ey) - 0.11,
                                    px + 0.11, max(py, ey) + 0.11, net, clr=clr):
                    continue
            ylo, yhi = sorted((ey, target_y))
            for vx in cands:
                # Check M2 horizontal escape from (px, ey) to (vx, ey)
                if abs(vx - px) > 1e-6:
                    if not self.is_free("Metal2", min(px, vx) - 0.16, ey - 0.16,
                                        max(px, vx) + 0.16, ey + 0.16, net, clr=clr):
                        continue
                # Check M3 vertical segment + end vias
                if not self.is_free("Metal3", vx - 0.16, ylo - 0.16,
                                    vx + 0.16, yhi + 0.16, net, clr=clr):
                    continue
                # Avoid same-net via notches on Metal3/Metal4/Metal5
                if not self.via_clear("Metal3", vx, ey, 0.28):
                    continue
                if m_top in ("Metal4", "Metal5"):
                    if not self.is_free("Metal4", vx - 0.16, target_y - 0.16,
                                        vx + 0.16, target_y + 0.16, net, clr=clr):
                        continue
                    vy_chk = ey if (m_top == "Metal5" and abs(ey - target_y) <= 0.55) else target_y
                    if not self.via_clear(m_top, vx, vy_chk, 0.28):
                        continue
                    if abs(ey - target_y) >= 0.50 and not self.via_clear("Metal3", vx, target_y, 0.28):
                        continue
                return vx, ey
        raise RuntimeError(f"No free M3 column for {net} at ({px},{py}) -> y={target_y}")

    def route_all_nets(self):
        # 0. Pre-reserve Metal2 via landing pads for every Metal1 port so no net blocks another's escape
        for net, pts in self.net_ports.items():
            for ml, px, py in pts:
                if ml == "Metal1":
                    self.occ["Metal2"].append((round(px - 0.16, 3), round(py - 0.16, 3),
                                               round(px + 0.16, 3), round(py + 0.16, 3), net))

        # 1. Connect all power ports (M1 -> M2 escape -> M3 vertical -> M5 rail)
        for pnet in ("VSS", "VDD", "VDDA_1V8", "VREG_1V2"):
            rail_ys = self.power_rails[pnet]
            for ml, px, py in self.net_ports.get(pnet, []):
                ry = min(rail_ys, key=lambda y: abs(y - py))
                if pnet == "VDDA_1V8" and ry == 83.0 and px < 66.5:
                    ry = 40.0
                if pnet == "VREG_1V2" and ry == 33.0 and px > 75.0:
                    ry = 3.0
                vx, ey = self.find_free_route(pnet, px, py, ry, ml, "Metal5")
                if ml == "Metal1":
                    self.drop_via(pnet, "Metal1", "Metal2", px, py)
                    if abs(ey - py) > 1e-3:
                        self.seg(pnet, "Metal2", px, py, px, ey, w=0.22)
                    if abs(vx - px) > 1e-3:
                        self.seg(pnet, "Metal2", px, ey, vx, ey, w=0.22)
                    if abs(ey - ry) <= 0.55:
                        # Already inside the 1.6 um-wide M5 rail: drop M2->M5 at (vx, ey) with no M2 vertical jog
                        self.drop_via(pnet, "Metal2", "Metal5", vx, ey)
                    else:
                        self.drop_via(pnet, "Metal2", "Metal3", vx, ey)
                        self.seg(pnet, "Metal3", vx, ey, vx, ry, w=0.22)
                        self.drop_via(pnet, "Metal3", "Metal5", vx, ry)
                else:
                    self.seg(pnet, "Metal3", vx, ey, vx, ry, w=0.22)
                    self.drop_via(pnet, "Metal3", "Metal5", vx, ry)

        # 2. Pool of clear horizontal Metal4 tracks at 0.72 um pitch (y = 45.2 .. 127.0)
        free_m4_tracks = []
        y = 45.20
        while y <= 127.00:
            if abs(y - 83.0) > 1.3 and abs(y - 88.5) > 1.3:
                free_m4_tracks.append(round(y, 2))
            y = round(y + 0.72, 2)

        sig_nets = sorted([n for n in self.net_ports if n not in self.power_rails and len(self.net_ports[n]) >= 2])
        assert len(sig_nets) <= len(free_m4_tracks), f"Need {len(sig_nets)} M4 tracks, have {len(free_m4_tracks)}"

        sig_nets.sort(key=lambda n: sum(p[2] for p in self.net_ports[n]) / len(self.net_ports[n]))
        used_tracks = set()

        for net in sig_nets:
            pts = self.net_ports[net]
            mean_y = sum(p[2] for p in pts) / len(pts)
            ty = min((t for t in free_m4_tracks if t not in used_tracks), key=lambda t: abs(t - mean_y))
            used_tracks.add(ty)

            vxs = []
            for ml, px, py in pts:
                if ml == "Metal3" and self.is_free("Metal3", px - 0.16, min(py, ty) - 0.16,
                                                   px + 0.16, max(py, ty) + 0.16, net, clr=0.23)                                   and self.is_free("Metal4", px - 0.16, ty - 0.16,
                                                   px + 0.16, ty + 0.16, net, clr=0.24):
                    vx, ey = px, py
                else:
                    vx, ey = self.find_free_route(net, px, py, ty, ml, "Metal4")
                    if ml == "Metal1":
                        self.drop_via(net, "Metal1", "Metal2", px, py)
                    elif ml == "Metal3":
                        self.drop_via(net, "Metal2", "Metal3", px, py)
                    if abs(ey - py) > 1e-3:
                        self.seg(net, "Metal2", px, py, px, ey, w=0.22)
                    if abs(vx - px) > 1e-3:
                        self.seg(net, "Metal2", px, ey, vx, ey, w=0.22)
                    if abs(ey - ty) <= 0.005:
                        self.drop_via(net, "Metal2", "Metal4", vx, ty)
                        vxs.append(vx)
                        continue
                    self.drop_via(net, "Metal2", "Metal3", vx, ey)
                self.seg(net, "Metal3", vx, ey, vx, ty, w=0.22)
                self.drop_via(net, "Metal3", "Metal4", vx, ty)
                vxs.append(vx)

            if len(vxs) >= 2:
                self.seg(net, "Metal4", min(vxs), ty, max(vxs), ty, w=0.22)

    def check_no_shorts(self):
        shorts = 0
        for lyr, rects in self.occ.items():
            rs = sorted(rects)
            for i in range(len(rs)):
                ax1, ay1, ax2, ay2, anet = rs[i]
                for j in range(i + 1, len(rs)):
                    bx1, by1, bx2, by2, bnet = rs[j]
                    if bx1 > ax2 + 0.001:
                        break
                    if anet == bnet:
                        continue
                    if not (ay2 < by1 - 0.001 or by2 < ay1 - 0.001):
                        shorts += 1
                        if shorts <= 10:
                            print(f"[SHORT] {lyr}: {anet} ({ax1},{ay1}..{ax2},{ay2}) vs {bnet} ({bx1},{by1}..{bx2},{by2})")
        print(f"[PRE-CHECK] Device counts: {dict(sorted(self.dev_counts.items()))}")
        print(f"[PRE-CHECK] Routed segment shorts = {shorts}")

if __name__ == "__main__":
    gen = AMSAnaGenerator()
    gen.build()
    out_gds = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../layout/neelshin_ams_ana.gds"))
    import pya as _pya
    _ly, _top = gen.ly, gen.top
    _dbu = _ly.dbu

    # A. TGO.e: merge ThickGateOx (44/0) gaps < 0.90 um
    _l_tgo = _ly.find_layer(44, 0)
    if _l_tgo is not None and _l_tgo >= 0:
        _r = _pya.Region(_top.begin_shapes_rec(_l_tgo))
        _r = _r.sized(int(round(0.45 / _dbu))).sized(-int(round(0.45 / _dbu)))
        _r.merge()
        _top.clear(_l_tgo)
        _top.shapes(_l_tgo).insert(_r)

    # B. NBL.a: extend top-right LV ntap1 nBuLay (32/0) inward into NWell so overlap with nBuLayGen >= 1.22 um
    _l_nbl = _ly.find_layer(32, 0)
    if _l_nbl is not None and _l_nbl >= 0:
        _r = _pya.Region(_top.begin_shapes_rec(_l_nbl))
        _r.insert(_pya.Box(
            int(round(107.00 / _dbu)), int(round(123.50 / _dbu)),
            int(round(109.24 / _dbu)), int(round(125.52 / _dbu))
        ))
        _r.merge()
        _top.clear(_l_nbl)
        _top.shapes(_l_nbl).insert(_r)

    # C. M2.d / M3.d / M4.d: pad isolated via islands < 0.145 um^2 to >= 0.155 um^2
    _min_a = int(round(0.145 / (_dbu * _dbu)))
    _clr   = int(round(0.22 / _dbu))
    for _ln, _ld in (("Metal2", (10, 0)), ("Metal3", (30, 0)), ("Metal4", (50, 0))):
        _li = _ly.find_layer(*_ld)
        if _li is None or _li < 0:
            continue
        _all = _pya.Region(_top.begin_shapes_rec(_li))
        _all.merge()
        _small = [p for p in _all.each() if p.area() < _min_a]
        _added = 0
        for _p in _small:
            _bb = _p.bbox()
            _g = int(round(0.005 / _dbu))
            _cx = int(round(((_bb.left + _bb.right) / 2.0) / _g)) * _g
            _cy = int(round(((_bb.bottom + _bb.top) / 2.0) / _g)) * _g
            _other = _all - _pya.Region(_p)
            for _hw, _hh in ((200, 200), (280, 140), (140, 280), (320, 125), (125, 320)):
                _cand = _pya.Box(_cx - _hw, _cy - _hh, _cx + _hw, _cy + _hh)
                if (_other & _pya.Region(_cand.enlarged(_clr, _clr))).is_empty():
                    _top.shapes(_li).insert(_cand)
                    _all.insert(_cand)
                    _added += 1
                    break
        print(f"[DRC-FIX] {_ln}: padded {_added}/{len(_small)} min-area islands")

    gen.ly.write(out_gds)
    print(f"[PASS] Wrote {out_gds} ({W_UM} x {H_UM} um)")
