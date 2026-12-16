// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: Synchronized SPI Mode-0 slave and configuration register file for NEELSHIN V1.

`ifndef __NEELSHIN_SPI_REGS__
`define __NEELSHIN_SPI_REGS__

`include "constants.sv"

`default_nettype none

module neelshin_spi_regs (
    input  logic        clk_i,
    input  logic        rst_n_i,

    // SPI Mode-0 external pins (sampled in clk_i 16 MHz domain, supports SCLK up to 4 MHz)
    input  logic        spi_sclk_i,
    input  logic        spi_cs_n_i,
    input  logic        spi_mosi_i,
    output logic        spi_miso_o,

    // Live hardware status inputs
    input  logic        pll_lock_i,
    input  logic        tx_busy_i,
    input  logic        puf_ready_i,
    input  logic        tamper_latch_i,
    input  logic        temp_alarm_i,
    input  logic        ascon_done_i,
    input  logic [7:0]  temp_val_i,
    input  logic [4:0]  tdc_sample_i,
    input  logic [2:0]  adpll_state_i,

    // Configuration register outputs
    output logic [6:0]  reg_sys_ctrl_o,
    output logic [5:0]  reg_ble_ch_o,
    output logic [7:0]  reg_cte_cfg_o,
    output logic [7:0]  reg_adpll_ctrl_o,
    output logic [7:0]  reg_adpll_kp_o,
    output logic [7:0]  reg_adpll_ki_o,
    output logic [5:0]  reg_dco_ovr_pvt_o,
    output logic [5:0]  reg_dco_ovr_acq_o,
    output logic [7:0]  reg_dco_ovr_trk_o,
    output logic [7:0]  reg_dco_k_mod_o,
    output logic [15:0] reg_aon_period_o,
    output logic [7:0]  reg_temp_lo_o,
    output logic [7:0]  reg_temp_hi_o,
    output logic [3:0]  reg_sens_cfg_o,
    output logic [7:0]  reg_dbg_mux_o,

    // Single-cycle command strobes
    output logic        tx_trig_pulse_o,
    output logic        tamper_clr_pulse_o,
    output logic        sw_rst_pulse_o
);

    // 3-stage CDC synchronizers for asynchronous SPI pins
    logic [2:0] sclk_sync;
    logic [1:0] csn_sync;
    logic [1:0] mosi_sync;

    logic sclk_rise;
    logic sclk_fall;
    logic csn_active;

    assign sclk_rise  = (sclk_sync[2:1] == 2'b01);
    assign sclk_fall  = (sclk_sync[2:1] == 2'b10);
    assign csn_active = ~csn_sync[1];

    // SPI frame shift state
    logic [4:0] bit_cnt;
    logic [6:0] rx_shift;
    logic [7:0] tx_shift;
    logic       cmd_wr;
    logic [6:0] cmd_addr;

    // Register storage
    logic [6:0] r_sys_ctrl;
    logic [5:0] r_ble_ch;
    logic [7:0] r_cte_cfg;
    logic [7:0] r_adpll_ctrl;
    logic [7:0] r_adpll_kp;
    logic [7:0] r_adpll_ki;
    logic [5:0] r_dco_ovr_pvt;
    logic [5:0] r_dco_ovr_acq;
    logic [7:0] r_dco_ovr_trk;
    logic [7:0] r_dco_k_mod;
    logic [7:0] r_aon_period_l;
    logic [7:0] r_aon_period_h;
    logic [7:0] r_temp_lo;
    logic [7:0] r_temp_hi;
    logic [3:0] r_sens_cfg;
    logic [7:0] r_dbg_mux;

    logic [6:0] next_addr;
    logic [7:0] rdata_mux;
    logic [7:0] next_wdata;

    assign next_addr  = {rx_shift[5:0], mosi_sync[1]};
    assign next_wdata = {rx_shift[6:0], mosi_sync[1]};

    // Readback multiplexer
    always_comb begin
        case (next_addr)
            `REG_CHIP_ID:      rdata_mux = `NEELSHIN_CHIP_ID;
            `REG_SYS_CTRL:     rdata_mux = {1'b0, r_sys_ctrl};
            `REG_BLE_CH:       rdata_mux = {2'b00, r_ble_ch};
            `REG_CTE_CFG:      rdata_mux = r_cte_cfg;
            `REG_ADPLL_CTRL:   rdata_mux = r_adpll_ctrl;
            `REG_ADPLL_KP:     rdata_mux = r_adpll_kp;
            `REG_ADPLL_KI:     rdata_mux = r_adpll_ki;
            `REG_DCO_OVR_PVT:  rdata_mux = {2'b00, r_dco_ovr_pvt};
            `REG_DCO_OVR_ACQ:  rdata_mux = {2'b00, r_dco_ovr_acq};
            `REG_DCO_OVR_TRK:  rdata_mux = r_dco_ovr_trk;
            `REG_DCO_K_MOD:    rdata_mux = r_dco_k_mod;
            `REG_AON_PERIOD_L: rdata_mux = r_aon_period_l;
            `REG_AON_PERIOD_H: rdata_mux = r_aon_period_h;
            `REG_TEMP_LO:      rdata_mux = r_temp_lo;
            `REG_TEMP_HI:      rdata_mux = r_temp_hi;
            `REG_SENS_CFG:     rdata_mux = {4'b0000, r_sens_cfg};
            `REG_STATUS:       rdata_mux = {2'b00, ascon_done_i, temp_alarm_i, tamper_latch_i, puf_ready_i, tx_busy_i, pll_lock_i};
            `REG_TEMP_VAL:     rdata_mux = temp_val_i;
            `REG_TDC_MON:      rdata_mux = {adpll_state_i, tdc_sample_i};
            `REG_DBG_MUX:      rdata_mux = r_dbg_mux;
            default:           rdata_mux = 8'h00;
        endcase
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            sclk_sync          <= 3'b000;
            csn_sync           <= 2'b11;
            mosi_sync          <= 2'b00;
            bit_cnt            <= 5'd0;
            rx_shift           <= 7'd0;
            tx_shift           <= 8'd0;
            spi_miso_o         <= 1'b0;
            cmd_wr             <= 1'b0;
            cmd_addr           <= 7'd0;

            r_sys_ctrl         <= 7'h00;
            r_ble_ch           <= 6'd37;
            r_cte_cfg          <= 8'h14;
            r_adpll_ctrl       <= 8'h03;
            r_adpll_kp         <= 8'h20;
            r_adpll_ki         <= 8'h04;
            r_dco_ovr_pvt      <= 6'd32;
            r_dco_ovr_acq      <= 6'd32;
            r_dco_ovr_trk      <= 8'd128;
            r_dco_k_mod        <= 8'h40;
            r_aon_period_l     <= 8'h00;
            r_aon_period_h     <= 8'h04;
            r_temp_lo          <= 8'h20;
            r_temp_hi          <= 8'hE0;
            r_sens_cfg         <= 4'h1;
            r_dbg_mux          <= 8'h00;

            tx_trig_pulse_o    <= 1'b0;
            tamper_clr_pulse_o <= 1'b0;
            sw_rst_pulse_o     <= 1'b0;
        end else begin
            // Synchronize external SPI lines
            sclk_sync <= {sclk_sync[1:0], spi_sclk_i};
            csn_sync  <= {csn_sync[0], spi_cs_n_i};
            mosi_sync <= {mosi_sync[0], spi_mosi_i};

            // Auto-clear single-cycle strobes
            tx_trig_pulse_o    <= 1'b0;
            tamper_clr_pulse_o <= 1'b0;
            sw_rst_pulse_o     <= 1'b0;

            if (!csn_active) begin
                bit_cnt    <= 5'd0;
                rx_shift   <= 7'd0;
                tx_shift   <= 8'd0;
                spi_miso_o <= 1'b0;
                cmd_wr     <= 1'b0;
            end else begin
                if (sclk_rise) begin
                    rx_shift <= {rx_shift[5:0], mosi_sync[1]};

                    if (bit_cnt == 5'd7) begin
                        cmd_wr   <= rx_shift[6];
                        cmd_addr <= next_addr;
                        tx_shift <= rdata_mux;
                    end

                    if (bit_cnt == 5'd15) begin
                        bit_cnt <= 5'd0;
                        if (cmd_wr) begin
                            case (cmd_addr)
                                `REG_SYS_CTRL: begin
                                    r_sys_ctrl     <= next_wdata[6:0];
                                    sw_rst_pulse_o <= next_wdata[7];
                                end
                                `REG_BLE_CH: begin
                                    if (next_wdata[5:0] <= 6'd39) begin
                                        r_ble_ch <= next_wdata[5:0];
                                    end
                                end
                                `REG_CTE_CFG:      r_cte_cfg      <= next_wdata;
                                `REG_ADPLL_CTRL:   r_adpll_ctrl   <= next_wdata;
                                `REG_ADPLL_KP:     r_adpll_kp     <= next_wdata;
                                `REG_ADPLL_KI:     r_adpll_ki     <= next_wdata;
                                `REG_DCO_OVR_PVT:  r_dco_ovr_pvt  <= next_wdata[5:0];
                                `REG_DCO_OVR_ACQ:  r_dco_ovr_acq  <= next_wdata[5:0];
                                `REG_DCO_OVR_TRK:  r_dco_ovr_trk  <= next_wdata;
                                `REG_DCO_K_MOD:    r_dco_k_mod    <= next_wdata;
                                `REG_AON_PERIOD_L: r_aon_period_l <= next_wdata;
                                `REG_AON_PERIOD_H: r_aon_period_h <= next_wdata;
                                `REG_TEMP_LO:      r_temp_lo      <= next_wdata;
                                `REG_TEMP_HI:      r_temp_hi      <= next_wdata;
                                `REG_SENS_CFG:     r_sens_cfg     <= next_wdata[3:0];
                                `REG_DBG_MUX:      r_dbg_mux      <= next_wdata;
                                `REG_TX_TRIG: begin
                                    if (next_wdata[0]) begin
                                        tx_trig_pulse_o <= 1'b1;
                                    end
                                end
                                `REG_TAMPER_CLR: begin
                                    if (next_wdata == 8'hA5) begin
                                        tamper_clr_pulse_o <= 1'b1;
                                    end
                                end
                                default: ;
                            endcase
                        end
                    end else begin
                        bit_cnt <= bit_cnt + 5'd1;
                    end
                end else if (sclk_fall && (bit_cnt >= 5'd8)) begin
                    spi_miso_o <= tx_shift[7];
                    tx_shift   <= {tx_shift[6:0], 1'b0};
                end
            end
        end
    end

    assign reg_sys_ctrl_o    = r_sys_ctrl;
    assign reg_ble_ch_o      = r_ble_ch;
    assign reg_cte_cfg_o     = r_cte_cfg;
    assign reg_adpll_ctrl_o  = r_adpll_ctrl;
    assign reg_adpll_kp_o    = r_adpll_kp;
    assign reg_adpll_ki_o    = r_adpll_ki;
    assign reg_dco_ovr_pvt_o = r_dco_ovr_pvt;
    assign reg_dco_ovr_acq_o = r_dco_ovr_acq;
    assign reg_dco_ovr_trk_o = r_dco_ovr_trk;
    assign reg_dco_k_mod_o   = r_dco_k_mod;
    assign reg_aon_period_o  = {r_aon_period_h, r_aon_period_l};
    assign reg_temp_lo_o     = r_temp_lo;
    assign reg_temp_hi_o     = r_temp_hi;
    assign reg_sens_cfg_o    = r_sens_cfg;
    assign reg_dbg_mux_o     = r_dbg_mux;

endmodule

`default_nettype wire

`endif
