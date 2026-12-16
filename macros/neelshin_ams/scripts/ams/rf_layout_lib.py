# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Reusable IHP SG13G2 parametric PCell placement, multi-finger strapping, and routing library.

import os
import xml.etree.ElementTree as ET
import pya

# IHP SG13G2 GDS Layer/Datatype Map
L_ACTIV     = (1, 0)
L_GATPOLY   = (5, 0)
L_CONT      = (6, 0)
L_M1        = (8, 0)
L_M1_PIN    = (8, 2)
L_M1_TXT    = (8, 25)
L_M2        = (10, 0)
L_M2_PIN    = (10, 2)
L_M2_TXT    = (10, 25)
L_VIA1      = (19, 0)
L_VIA2      = (29, 0)
L_M3        = (30, 0)
L_M3_PIN    = (30, 2)
L_M3_TXT    = (30, 25)
L_NWELL     = (31, 0)
L_VIA3      = (49, 0)
L_M4        = (50, 0)
L_M4_PIN    = (50, 2)
L_M4_TXT    = (50, 25)
L_VIA4      = (66, 0)
L_M5        = (67, 0)
L_M5_PIN    = (67, 2)
L_M5_TXT    = (67, 25)
L_TVIA1     = (125, 0)
L_TM1       = (126, 0)
L_TM1_PIN   = (126, 2)
L_TM1_TXT   = (126, 25)
L_TVIA2     = (133, 0)
L_TM2       = (134, 0)
L_TM2_PIN   = (134, 2)
L_TM2_TXT   = (134, 25)
L_PRBOUND   = (189, 0)

METAL_MAP = {
    "Metal1": L_M1, "Metal2": L_M2, "Metal3": L_M3,
    "Metal4": L_M4, "Metal5": L_M5,
    "TopMetal1": L_TM1, "TopMetal2": L_TM2,
}
PIN_MAP = {
    "Metal1": (L_M1_PIN, L_M1_TXT),
    "Metal2": (L_M2_PIN, L_M2_TXT),
    "Metal3": (L_M3_PIN, L_M3_TXT),
    "Metal4": (L_M4_PIN, L_M4_TXT),
    "Metal5": (L_M5_PIN, L_M5_TXT),
    "TopMetal1": (L_TM1_PIN, L_TM1_TXT),
    "TopMetal2": (L_TM2_PIN, L_TM2_TXT),
}


def snap(val_um, grid_um=0.005):
    return int(round(round(val_um / grid_um) * grid_um * 1000.0))


def load_sg13_lib():
    pdk_root = os.environ.get("PDK_ROOT", "/foss/pdks")
    pdk = os.environ.get("PDK", "ihp-sg13g2")
    autorun_lym = os.path.join(pdk_root, pdk, "libs.tech", "klayout", "tech", "pymacros", "autorun.lym")
    lib = pya.Library.library_by_name("SG13_dev", "sg13g2")
    if lib is None or not list(lib.layout().pcell_names()):
        tree = ET.parse(autorun_lym)
        exec(compile(tree.getroot().find("text").text, autorun_lym, "exec"),
             {"__name__": "__main__", "__file__": autorun_lym})
        lib = pya.Library.library_by_name("SG13_dev", "sg13g2")
    if lib is None:
        raise RuntimeError("Failed to load SG13_dev(sg13g2) PCell library.")
    return lib


class SG13Builder:
    def __init__(self, top_name):
        self.lib = load_sg13_lib()
        self.ly = pya.Layout()
        self.ly.dbu = 0.001
        self.top = self.ly.create_cell(top_name)
        self._layers = {}

    def layer(self, ld):
        if ld not in self._layers:
            self._layers[ld] = self.ly.layer(ld[0], ld[1])
        return self._layers[ld]

    def box(self, ld, x1_um, y1_um, x2_um, y2_um, cell=None):
        c = cell or self.top
        x1, x2 = sorted((snap(x1_um), snap(x2_um)))
        y1, y2 = sorted((snap(y1_um), snap(y2_um)))
        b = pya.Box(x1, y1, x2, y2)
        c.shapes(self.layer(ld)).insert(b)
        return b

    def wire(self, metal_name, pts_um, width_um, cell=None):
        """Draw orthogonal Manhattan metal path from a list of (x, y) tuples in um."""
        ld = METAL_MAP[metal_name]
        hw = width_um / 2.0
        for (x1, y1), (x2, y2) in zip(pts_um[:-1], pts_um[1:]):
            if abs(x1 - x2) < 1e-6:
                self.box(ld, x1 - hw, min(y1, y2) - hw, x1 + hw, max(y1, y2) + hw, cell=cell)
            elif abs(y1 - y2) < 1e-6:
                self.box(ld, min(x1, x2) - hw, y1 - hw, max(x1, x2) + hw, y1 + hw, cell=cell)
            else:
                # L-bend: horizontal then vertical
                self.box(ld, min(x1, x2) - hw, y1 - hw, max(x1, x2) + hw, y1 + hw, cell=cell)
                self.box(ld, x2 - hw, min(y1, y2) - hw, x2 + hw, max(y1, y2) + hw, cell=cell)

    def pin(self, metal_name, name, x_um, y_um, size_um=0.8, cell=None):
        c = cell or self.top
        ld_m = METAL_MAP[metal_name]
        ld_p, ld_t = PIN_MAP[metal_name]
        hs = size_um / 2.0
        self.box(ld_m, x_um - hs, y_um - hs, x_um + hs, y_um + hs, cell=c)
        self.box(ld_p, x_um - hs, y_um - hs, x_um + hs, y_um + hs, cell=c)
        c.shapes(self.layer(ld_t)).insert(pya.Text(name, pya.Trans(snap(x_um), snap(y_um))))

    def add_pcell_flat(self, pcell_name, params, ox_um, oy_um, cell=None):
        """Instantiate an SG13_dev PCell into a temp cell, flatten it, and copy shapes at (ox, oy)."""
        c = cell or self.top
        decl = self.lib.layout().pcell_declaration(pcell_name)
        if decl is None:
            raise RuntimeError(f"Unknown SG13_dev PCell: {pcell_name}")
        tmp_ly = pya.Layout()
        tmp_ly.dbu = 0.001
        tmp_top = tmp_ly.create_cell("tmp")
        pid = tmp_ly.add_pcell_variant(self.lib, decl.id(), params)
        tmp_top.insert(pya.CellInstArray(pid, pya.Trans(0, 0)))
        tmp_top.flatten(True)

        tx = pya.Trans(snap(ox_um), snap(oy_um))
        layer_boxes = {}
        for li in tmp_ly.layer_indices():
            info = tmp_ly.get_info(li)
            ld = (info.layer, info.datatype)
            dst_li = self.layer(ld)
            boxes = []
            for s in tmp_top.shapes(li).each():
                s_tr = s.polygon.transformed(tx) if s.is_polygon() else (
                    s.box.transformed(tx) if s.is_box() else (
                    s.path.transformed(tx) if s.is_path() else None))
                if s_tr is not None:
                    c.shapes(dst_li).insert(s_tr)
                    boxes.append(s_tr.bbox())
                elif s.is_text():
                    c.shapes(dst_li).insert(s.text.transformed(tx))
            if boxes:
                layer_boxes[ld] = boxes
        return layer_boxes

    def via(self, b_layer, t_layer, x_um, y_um, cols=2, rows=2, vt1=1, vt2=1, cell=None):
        if b_layer == t_layer:
            return
        params = {
            "b_layer": b_layer, "t_layer": t_layer,
            "vn_columns": cols, "vn_rows": rows,
            "vt1_columns": vt1, "vt1_rows": vt1,
            "vt2_columns": vt2, "vt2_rows": vt2,
        }
        self.add_pcell_flat("via_stack", params, x_um, y_um, cell=cell)

    def place_mos(self, kind, w_um, l_um, ng, ox_um, oy_um, gate_side="bot", cell=None):
        """Place nmos/pmos PCell and add DRC-clean Source (even), Drain (odd), and Gate straps.
        Returns dict with terminal center coordinates (um): S, D, G, bbox, nwell_bbox."""
        c = cell or self.top
        params = {"w": f"{w_um:.3f}u", "l": f"{l_um:.3f}u", "ng": str(ng), "m": "1"}
        lboxes = self.add_pcell_flat(kind, params, ox_um, oy_um, cell=c)
        dbu = self.ly.dbu

        # Extract unique Metal1 S/D bars (sorted by X) and GatPoly fingers (sorted by X)
        m1_raw = sorted(lboxes.get(L_M1, []), key=lambda b: (b.left, b.right))
        m1_bars = []
        for b in m1_raw:
            if not m1_bars or abs(b.left - m1_bars[-1].left) > 50:
                m1_bars.append(b)

        gp_raw = sorted(lboxes.get(L_GATPOLY, []), key=lambda b: (b.left, b.right))
        gp_bars = []
        for b in gp_raw:
            if not gp_bars or abs(b.left - gp_bars[-1].left) > 50:
                gp_bars.append(b)

        act_boxes = lboxes.get(L_ACTIV, [])
        act_y0 = min(b.bottom for b in act_boxes) * dbu
        act_y1 = max(b.top for b in act_boxes) * dbu
        act_x0 = min(b.left for b in act_boxes) * dbu
        act_x1 = max(b.right for b in act_boxes) * dbu

        # Source strap (even bars: 0, 2, ...) at bottom; Drain strap (odd bars: 1, 3, ...) at top
        s_bars = m1_bars[0::2]
        d_bars = m1_bars[1::2]
        assert len(s_bars) >= 1 and len(d_bars) >= 1, f"MOS {kind} missing S/D bars"

        s_y_top = act_y0 - 0.30
        s_y_bot = act_y0 - 0.96
        for b in s_bars:
            self.box(L_M1, b.left * dbu, s_y_bot, b.right * dbu, b.top * dbu, cell=c)
        self.box(L_M1, s_bars[0].left * dbu, s_y_bot, s_bars[-1].right * dbu, s_y_top, cell=c)
        s_pt = (0.5 * (s_bars[0].left + s_bars[-1].right) * dbu, 0.5 * (s_y_bot + s_y_top))

        d_y_bot = act_y1 + 0.30
        d_y_top = act_y1 + 0.96
        for b in d_bars:
            self.box(L_M1, b.left * dbu, b.bottom * dbu, b.right * dbu, d_y_top, cell=c)
        self.box(L_M1, d_bars[0].left * dbu, d_y_bot, d_bars[-1].right * dbu, d_y_top, cell=c)
        d_pt = (0.5 * (d_bars[0].left + d_bars[-1].right) * dbu, 0.5 * (d_y_bot + d_y_top))

        # Gate strap on GatPoly + Cont + M1 pad clear of S/D straps (2x2 via safe)
        gx_mid = 0.5 * (gp_bars[0].left + gp_bars[-1].right) * dbu
        if gate_side == "bot":
            gy_bus_top = s_y_bot - 0.55
            gy_bus_bot = gy_bus_top - 0.34
            for b in gp_bars:
                self.box(L_GATPOLY, b.left * dbu, gy_bus_bot, b.right * dbu, b.bottom * dbu, cell=c)
        else:
            gy_bus_bot = d_y_top + 0.55
            gy_bus_top = gy_bus_bot + 0.34
            for b in gp_bars:
                self.box(L_GATPOLY, b.left * dbu, b.top * dbu, b.right * dbu, gy_bus_top, cell=c)

        gx_l = min(gp_bars[0].left * dbu, gx_mid - 0.20)
        gx_r = max(gp_bars[-1].right * dbu, gx_mid + 0.20)
        self.box(L_GATPOLY, gx_l, gy_bus_bot, gx_r, gy_bus_top, cell=c)
        gy_c = 0.5 * (gy_bus_bot + gy_bus_top)
        # Poly contact (0.16x0.16) with 0.09 um poly enclosure & 0.08 um M1 enclosure
        self.box(L_CONT, gx_mid - 0.08, gy_c - 0.08, gx_mid + 0.08, gy_c + 0.08, cell=c)
        self.box(L_M1, gx_mid - 0.17, gy_c - 0.17, gx_mid + 0.17, gy_c + 0.17, cell=c)
        g_pt = (gx_mid, gy_c)

        nw_boxes = lboxes.get(L_NWELL, [])
        nw_bb = None
        if nw_boxes:
            nw_bb = (
                min(b.left for b in nw_boxes) * dbu,
                min(b.bottom for b in nw_boxes) * dbu,
                max(b.right for b in nw_boxes) * dbu,
                max(b.top for b in nw_boxes) * dbu,
            )

        return {
            "S": s_pt, "D": d_pt, "G": g_pt,
            "bbox": (act_x0, min(s_y_bot, gy_bus_bot), act_x1, max(d_y_top, gy_bus_top)),
            "nwell": nw_bb,
        }

    def place_cmim(self, w_um, l_um, ox_um, oy_um, cell=None):
        """Place cap_cmim PCell with Calculate='C' so w and l are respected exactly.
        Returns TOP (TopMetal1) and BOT (Metal5) terminal coordinates (um)."""
        c = cell or self.top
        params = {"Calculate": "C", "w": f"{w_um:.3f}u", "l": f"{l_um:.3f}u", "m": "1"}
        lboxes = self.add_pcell_flat("cmim", params, ox_um, oy_um, cell=c)
        dbu = self.ly.dbu
        tm1_b = lboxes[L_TM1][0]
        m5_b = lboxes[L_M5][0]
        return {
            "TOP": (tm1_b.center().x * dbu, tm1_b.center().y * dbu),
            "BOT_S": (m5_b.center().x * dbu, m5_b.bottom * dbu + 0.30),
            "BOT_N": (m5_b.center().x * dbu, m5_b.top * dbu - 0.30),
            "BOT_W": (m5_b.left * dbu + 0.30, m5_b.center().y * dbu),
            "BOT_E": (m5_b.right * dbu - 0.30, m5_b.center().y * dbu),
            "bbox": (m5_b.left * dbu, m5_b.bottom * dbu, m5_b.right * dbu, m5_b.top * dbu),
        }

    def place_rppd(self, w_um, l_um, ox_um, oy_um, cell=None):
        """Place rppd PCell with Calculate='R' so w and l are respected exactly."""
        c = cell or self.top
        params = {"Calculate": "R", "w": f"{w_um:.3f}u", "l": f"{l_um:.3f}u", "b": "0", "m": "1"}
        lboxes = self.add_pcell_flat("rppd", params, ox_um, oy_um, cell=c)
        dbu = self.ly.dbu
        m1s = sorted(lboxes[L_M1], key=lambda b: b.center().y)
        return {
            "A": (m1s[0].center().x * dbu, m1s[0].center().y * dbu),
            "B": (m1s[-1].center().x * dbu, m1s[-1].center().y * dbu),
            "bbox": (
                min(b.left for b in m1s) * dbu,
                min(b.bottom for b in m1s) * dbu,
                max(b.right for b in m1s) * dbu,
                max(b.top for b in m1s) * dbu,
            ),
        }

    def place_tap(self, kind, ox_um, oy_um, w_um=1.0, l_um=0.78, cell=None):
        c = cell or self.top
        params = {"w": f"{w_um:.2f}u", "l": f"{l_um:.2f}u"}
        lboxes = self.add_pcell_flat(kind, params, ox_um, oy_um, cell=c)
        dbu = self.ly.dbu
        m1 = lboxes[L_M1][0]
        nw = lboxes.get(L_NWELL, [])
        nw_bb = (nw[0].left*dbu, nw[0].bottom*dbu, nw[0].right*dbu, nw[0].top*dbu) if nw else None
        return {"M1": (m1.center().x * dbu, m1.center().y * dbu), "nwell": nw_bb}

    def import_gds_cell(self, gds_path, cell_name, ox_um=0.0, oy_um=0.0, parent=None):
        """Read an existing DRC-clean GDS cell and instantiate it hierarchically."""
        p = parent or self.top
        tmp = pya.Layout()
        tmp.read(gds_path)
        src = tmp.cell(cell_name) or tmp.top_cell()
        dst = self.ly.create_cell(cell_name)
        dst.copy_tree(src)
        p.insert(pya.CellInstArray(dst.cell_index(), pya.Trans(snap(ox_um), snap(oy_um))))
        return dst
