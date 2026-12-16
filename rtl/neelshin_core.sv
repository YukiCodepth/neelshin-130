// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: NEELSHIN V1 top-level chip core wiring digital SoC, 64x16 SRAM-PUF,
//              AMS macro (Bandgap/LDO/ROSC/TDC), and 2.4 GHz RF TX macro.

`default_nettype none

module neelshin_core #(
    parameter int unsigned NUM_INPUT_PADS  = 5,
    parameter int unsigned NUM_OUTPUT_PADS = 9,
    parameter int unsigned NUM_BIDIR_PADS  = 4,
    parameter int unsigned NUM_ANALOG_PADS = 8
)(
`ifdef USE_POWER_PINS
    inout  wire VDD,
    inout  wire VSS,
`endif
    input  logic                       clk,
    input  logic                       rst_n,
    input  logic [NUM_INPUT_PADS-1 :0] input_in,
    output logic [NUM_OUTPUT_PADS-1:0] output_out,
    input  logic [NUM_BIDIR_PADS-1 :0] bidir_in,
    output logic [NUM_BIDIR_PADS-1 :0] bidir_out,
    output logic [NUM_BIDIR_PADS-1 :0] bidir_oe,
    inout  wire  [NUM_ANALOG_PADS-1:0] analog_padres,
    inout  wire  [NUM_ANALOG_PADS-1:0] analog_padbare
);
    // Pad-to-core signal mapping (matches doc/pinout.md)
    logic clk_aon, spi_sclk, spi_cs_n, spi_mosi, ext_tamper_n;
    assign clk_aon      = input_in[0];
    assign spi_sclk     = input_in[1];
    assign spi_cs_n     = input_in[2];
    assign spi_mosi     = input_in[3];
    assign ext_tamper_n = input_in[4];

    logic spi_miso, irq_alarm, pll_lock, tx_active, dbg_clk_div;
    logic [3:0] ant_sw;

    assign output_out[0]   = spi_miso;
    assign output_out[1]   = irq_alarm;
    assign output_out[2]   = pll_lock;
    assign output_out[3]   = tx_active;
    assign output_out[4]   = dbg_clk_div;
    assign output_out[8:5] = ant_sw;

    // Inter-macro buses
    logic [5:0]  sram_addr;
    logic [15:0] sram_din, sram_dout;
    logic        sram_men, sram_wen, sram_ren;

    logic [7:0]  dco_cnt_gray;
    logic        rf_dco_en, rf_pa_en, dco_dith;
    logic [1:0]  rf_pa_pwr;
    logic [5:0]  dco_pvt, dco_acq;
    logic [7:0]  dco_trk;

    logic [4:0]  tdc_code;
    logic        rosc_clk, clk_div4;
    logic        ams_ldo_en, ams_tdc_en, ams_rosc_en, ams_sens_mux;

    // 1. Digital SoC Macro (neelshin_dig_top)
    neelshin_dig_top i_neelshin_dig (
    `ifdef USE_POWER_PINS
        .VDD            (VDD),
        .VSS            (VSS),
    `endif
        .clk_i          (clk),
        .rst_n_i        (rst_n),
        .clk_aon_i      (clk_aon),
        .spi_sclk_i     (spi_sclk),
        .spi_cs_n_i     (spi_cs_n),
        .spi_mosi_i     (spi_mosi),
        .spi_miso_o     (spi_miso),
        .ext_tamper_n_i (ext_tamper_n),
        .irq_alarm_o    (irq_alarm),
        .pll_lock_o     (pll_lock),
        .tx_active_o    (tx_active),
        .dbg_clk_div_o  (dbg_clk_div),
        .ant_sw_o       (ant_sw),
        .dbg_in_i       (bidir_in),
        .dbg_out_o      (bidir_out),
        .dbg_oe_o       (bidir_oe),
        .sram_addr_o    (sram_addr),
        .sram_din_o     (sram_din),
        .sram_men_o     (sram_men),
        .sram_wen_o     (sram_wen),
        .sram_ren_o     (sram_ren),
        .sram_dout_i    (sram_dout),
        .dco_cnt_gray_i (dco_cnt_gray),
        .rf_dco_en_o    (rf_dco_en),
        .rf_pa_en_o     (rf_pa_en),
        .rf_pa_pwr_o    (rf_pa_pwr),
        .dco_pvt_o      (dco_pvt),
        .dco_acq_o      (dco_acq),
        .dco_trk_o      (dco_trk),
        .dco_dith_o     (dco_dith),
        .tdc_code_i     (tdc_code),
        .rosc_clk_i     (rosc_clk),
        .ams_ldo_en_o   (ams_ldo_en),
        .ams_tdc_en_o   (ams_tdc_en),
        .ams_rosc_en_o  (ams_rosc_en),
        .ams_sens_mux_o (ams_sens_mux)
    );

    // 2. 64x16 SRAM-PUF Macro
    RM_IHPSG13_1P_64x16_c2 i_sram_puf (
        .A_CLK  (clk),
        .A_MEN  (sram_men),
        .A_WEN  (sram_wen),
        .A_REN  (sram_ren),
        .A_ADDR (sram_addr),
        .A_DIN  (sram_din),
        .A_DLY  (1'b1),
        .A_DOUT (sram_dout)
    );

    // 3. Custom AMS Macro (Bandgap + LDO + ROSC + TDC + Gray Counter)
    neelshin_ams_top i_ams (
    `ifdef USE_POWER_PINS
        .VDD            (VDD),
        .VSS            (VSS),
    `endif
        .VDDA_1V8       (analog_padbare[1]),
        .VREG_1V2       (analog_padbare[2]),
        .clk_ref_i      (clk),
        .rst_n_i        (rst_n),
        .clk_div4_i     (clk_div4),
        .ams_tdc_en_i   (ams_tdc_en),
        .ams_rosc_en_i  (ams_rosc_en),
        .ams_ldo_en_i   (ams_ldo_en),
        .ams_sens_mux_i (ams_sens_mux),
        .sens_ain_i     (analog_padres[7]),
        .vref_test_o    (analog_padres[6]),
        .dco_cnt_gray_o (dco_cnt_gray),
        .tdc_code_o     (tdc_code),
        .rosc_clk_o     (rosc_clk)
    );

    // 4. 2.4 GHz RF TX Macro (LC-DCO + Div-4 Prescaler + Class-D PA)
    neelshin_rf_tx_top i_rf_tx (
        .VSS       (analog_padbare[0]), // VSSA_RF (Pin 17, isolated RF ground)
        .VDD_DCO   (analog_padbare[2]),
        .VDD_PA    (analog_padbare[2]),
        .RF_DCO_EN (rf_dco_en),
        .RF_PA_EN  (rf_pa_en),
        .PA_PWR0   (rf_pa_pwr[0]),
        .PA_PWR1   (rf_pa_pwr[1]),
        .PVT0      (dco_pvt[0]),
        .PVT1      (dco_pvt[1]),
        .PVT2      (dco_pvt[2]),
        .PVT3      (dco_pvt[3]),
        .PVT4      (dco_pvt[4]),
        .PVT5      (dco_pvt[5]),
        .ACQ0      (dco_acq[0]),
        .ACQ1      (dco_acq[1]),
        .ACQ2      (dco_acq[2]),
        .ACQ3      (dco_acq[3]),
        .ACQ4      (dco_acq[4]),
        .ACQ5      (dco_acq[5]),
        .TRK0      (dco_trk[0]),
        .TRK1      (dco_trk[1]),
        .TRK2      (dco_trk[2]),
        .TRK3      (dco_trk[3]),
        .TRK4      (dco_trk[4]),
        .TRK5      (dco_trk[5]),
        .TRK6      (dco_trk[6]),
        .TRK7      (dco_trk[7]),
        .DCO_DITH  (dco_dith),
        .CLK_DIV4  (clk_div4),
        .PA_OUT_P  (analog_padbare[3]),
        .PA_OUT_N  (analog_padbare[4]),
        /* verilator lint_off PINCONNECTEMPTY */
        .TANK_P    (),
        .TANK_N    ()
        /* verilator lint_on PINCONNECTEMPTY */
    );
endmodule

`default_nettype wire
