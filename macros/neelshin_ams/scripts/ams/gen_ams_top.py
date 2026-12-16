import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pya
from rf_layout_lib import (
    SG13Builder, L_M2, L_M3, L_M4, L_TM1, L_PRBOUND
)

W_DIG = 86.40
GAP_X = 2.88
X_ANA = round(W_DIG + GAP_X, 2)   # 89.28 um
W_TOP = round(X_ANA + 123.84, 2)  # 213.12 um (<= 215 um)
H_TOP = 136.08                    # 136.08 um (<= 145 um)

class AMSTopAssembler(SG13Builder):
    def __init__(self):
        super().__init__("neelshin_ams_top")
        self.top_pins = []  # (name, direction, use, layer, x1, y1, x2, y2)

    def add_top_pin(self, name, direction, use, layer, x1, y1, x2, y2):
        cx, cy = 0.5 * (x1 + x2), 0.5 * (y1 + y2)
        ld = {"Metal2": L_M2, "Metal3": L_M3, "Metal4": L_M4, "TopMetal1": L_TM1}[layer]
        self.box(ld, x1, y1, x2, y2)
        self.pin(layer, name, cx, cy, min(x2 - x1, y2 - y1))
        self.top_pins.append((name, direction, use, layer, x1, y1, x2, y2))

    def build(self):
        root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
        dig_gds = os.path.join(root, "flow/final/gds/neelshin_ams_dig.gds")
        ana_gds = os.path.join(root, "layout/neelshin_ams_ana.gds")

        self.box(L_PRBOUND, 0.0, 0.0, W_TOP, H_TOP)

        # Instantiate hardened digital and custom analog macros side-by-side
        self.import_gds_cell(dig_gds, "neelshin_ams_dig", 0.0, 0.0)
        self.import_gds_cell(ana_gds, "neelshin_ams_ana", X_ANA, 0.0)

        # ---------------------------------------------------------------------
        # 1. Power Stitching on TopMetal1 (zero crossings, >2.8 um clearance)
        # ---------------------------------------------------------------------
        # VDD North bridge (y = 132.0..134.0) connecting dig stripes (17.76, 47.76, 77.76) -> ana (107.28)
        for dx1, dx2 in ((16.66, 18.86), (46.66, 48.86), (76.66, 78.86)):
            self.box(L_TM1, dx1, 128.50, dx2, 134.00)
        self.box(L_TM1, 16.66, 132.00, X_ANA + 19.00, 134.00)

        # VSS South bridge (y = 1.5..3.5) connecting dig stripes (23.96, 53.96) -> ana (113.28)
        for dx1, dx2 in ((22.86, 25.06), (52.86, 55.06)):
            self.box(L_TM1, dx1, 1.50, dx2, 7.20)
        self.box(L_TM1, X_ANA + 23.00, 1.50, X_ANA + 25.00, 42.50)
        self.box(L_TM1, 22.86, 1.50, X_ANA + 25.00, 3.50)

        # ---------------------------------------------------------------------
        # 2. Internal Interconnects (rosc_raw, ams_rosc_en_i, clk_div4_i)
        # ---------------------------------------------------------------------
        # rosc_raw: direct Metal3 bridge across center channel (y = 102.06)
        self.box(L_M3, 86.00, 101.86, X_ANA + 0.80, 102.26)

        # ams_rosc_en_i: dig West (0.20, 118.02) -> M4 North halo (y = 134.80) -> center channel -> ana (89.78, 122.00)
        self.via("Metal3", "Metal4", 0.20, 118.02, cols=1, rows=1)
        self.wire("Metal4", [
            (0.20, 118.02), (1.20, 118.02), (1.20, 134.80),
            (87.84, 134.80), (87.84, 122.00)
        ], 0.24)
        self.via("Metal3", "Metal4", 87.84, 122.00, cols=1, rows=1)
        self.wire("Metal3", [(87.84, 122.00), (X_ANA + 0.50, 122.00)], 0.24)

        # clk_div4_i: dig East (86.20, 34.02) -> South boundary pin at (87.84, 0.30) on Metal3
        self.wire("Metal3", [(86.00, 34.02), (87.84, 34.02), (87.84, 0.30)], 0.36)

        # ---------------------------------------------------------------------
        # 3. Promote External Top-Level Pins
        # ---------------------------------------------------------------------
        # Power / Ground pins (TopMetal1)
        self.add_top_pin("VDD",      "INOUT", "POWER",  "TopMetal1", X_ANA + 17.00, 134.08, X_ANA + 19.00, 136.08)
        self.add_top_pin("VSS",      "INOUT", "GROUND", "TopMetal1", X_ANA + 23.00, 134.08, X_ANA + 25.00, 136.08)
        self.add_top_pin("VDDA_1V8", "INOUT", "POWER",  "TopMetal1", X_ANA + 121.50, 54.00, X_ANA + 123.50, 56.00)
        self.add_top_pin("VREG_1V2", "INOUT", "POWER",  "TopMetal1", X_ANA + 121.50, 32.00, X_ANA + 123.50, 34.00)

        # West digital control/clock inputs (Metal3)
        for nm, yc in [("clk_ref_i", 17.22), ("rst_n_i", 50.82),
                       ("ams_tdc_en_i", 84.42), ("ams_rosc_en_i", 118.02)]:
            self.add_top_pin(nm, "INPUT", "SIGNAL", "Metal3", 0.00, yc - 0.20, 0.40, yc + 0.20)

        # South inputs (clk_div4_i + analog enables, Metal3)
        self.add_top_pin("clk_div4_i",     "INPUT", "SIGNAL", "Metal3", 87.64, 0.00, 88.04, 0.60)
        self.add_top_pin("ams_ldo_en_i",   "INPUT", "SIGNAL", "Metal3", X_ANA + 13.70, 0.20, X_ANA + 14.30, 0.80)
        self.add_top_pin("ams_sens_mux_i", "INPUT", "SIGNAL", "Metal3", X_ANA + 25.70, 0.20, X_ANA + 26.30, 0.80)

        # East analog I/O (Metal3)
        self.add_top_pin("sens_ain_i",  "INPUT",  "ANALOG", "Metal3", X_ANA + 123.04, 109.70, X_ANA + 123.64, 110.30)
        self.add_top_pin("vref_test_o", "OUTPUT", "ANALOG", "Metal3", X_ANA + 123.04,  74.70, X_ANA + 123.64,  75.30)

        # North digital outputs (Metal2, aligned with neelshin_ams_dig)
        north_outs = [
            ("dco_cnt_gray_o[0]",  5.28), ("dco_cnt_gray_o[1]", 11.04),
            ("dco_cnt_gray_o[2]", 16.80), ("dco_cnt_gray_o[3]", 22.56),
            ("dco_cnt_gray_o[4]", 28.32), ("dco_cnt_gray_o[5]", 34.08),
            ("dco_cnt_gray_o[6]", 39.84), ("dco_cnt_gray_o[7]", 45.60),
            ("tdc_code_o[0]",     51.36), ("tdc_code_o[1]",     57.12),
            ("tdc_code_o[2]",     62.88), ("tdc_code_o[3]",     68.64),
            ("tdc_code_o[4]",     74.40), ("rosc_clk_o",        80.16),
        ]
        for nm, xc in north_outs:
            self.add_top_pin(nm, "OUTPUT", "SIGNAL", "Metal2", xc - 0.20, 135.68, xc + 0.20, 136.08)

        out_gds = os.path.join(root, "layout/neelshin_ams_top.gds")
        self.ly.write(out_gds)
        print(f"[PASS] Wrote {out_gds} ({W_TOP:.2f} x {H_TOP:.2f} um)")

        self.write_lef(os.path.join(root, "layout/neelshin_ams_top.lef"))
        self.write_verilog_bb(os.path.join(root, "rtl/neelshin_ams_top_bb.v"))

    def write_lef(self, path):
        lines = [
            "VERSION 5.8 ;",
            "BUSBITCHARS \"[]\" ;",
            "DIVIDERCHAR \"/\" ;",
            "",
            "MACRO neelshin_ams_top",
            "  CLASS BLOCK ;",
            f"  FOREIGN neelshin_ams_top 0.000 0.000 ;",
            "  ORIGIN 0.000 0.000 ;",
            f"  SIZE {W_TOP:.3f} BY {H_TOP:.3f} ;",
            "  SYMMETRY X Y ;",
        ]
        for nm, direc, use, lyr, x1, y1, x2, y2 in self.top_pins:
            lines += [
                f"  PIN {nm}",
                f"    DIRECTION {direc} ;",
                f"    USE {use} ;",
                "    PORT",
                f"      LAYER {lyr} ;",
                f"        RECT {x1:.3f} {y1:.3f} {x2:.3f} {y2:.3f} ;",
                "    END",
                f"  END {nm}",
            ]
        lines += ["  OBS"]
        for lyr in ("Metal1", "Metal2", "Metal3", "Metal4", "Metal5", "TopMetal1"):
            lines += [
                f"    LAYER {lyr} ;",
                f"      RECT 0.500 0.500 {W_TOP - 0.500:.3f} {H_TOP - 0.500:.3f} ;",
            ]
        lines += ["  END", "END neelshin_ams_top", "", "END LIBRARY", ""]
        open(path, "w").write("\n".join(lines))
        print(f"[PASS] Wrote {path}")

    def write_verilog_bb(self, path):
        open(path, "w").write("""// SPDX-FileCopyrightText: 2026 Aman Kumar
// Blackbox Verilog wrapper for hardened neelshin_ams_top macro (213.12 x 136.08 um)
(* blackbox *)
module neelshin_ams_top (
`ifdef USE_POWER_PINS
    inout  wire       VDD,
    inout  wire       VSS,
    inout  wire       VDDA_1V8,
    inout  wire       VREG_1V2,
`endif
    input  wire       clk_ref_i,
    input  wire       rst_n_i,
    input  wire       clk_div4_i,
    input  wire       ams_tdc_en_i,
    input  wire       ams_rosc_en_i,
    input  wire       ams_ldo_en_i,
    input  wire       ams_sens_mux_i,
    input  wire       sens_ain_i,
    output wire       vref_test_o,
    output wire [7:0] dco_cnt_gray_o,
    output wire [4:0] tdc_code_o,
    output wire       rosc_clk_o
);
endmodule
""")
        print(f"[PASS] Wrote {path}")

if __name__ == "__main__":
    AMSTopAssembler().build()
