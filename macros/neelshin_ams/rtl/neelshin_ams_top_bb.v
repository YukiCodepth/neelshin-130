// SPDX-FileCopyrightText: 2026 Aman Kumar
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
