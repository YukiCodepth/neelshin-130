// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: Top-level digital SoC macro for NEELSHIN V1 integrating SPI, SRAM-PUF, Ascon-128a,
//              BLE 5.1 1M/Coded/CTE MAC, 4-pin AoD switch controller, ADPLL, and AON tamper monitor.

`ifndef __NEELSHIN_DIG_TOP__
`define __NEELSHIN_DIG_TOP__

`include "constants.sv"

`default_nettype none

module neelshin_dig_top (
`ifdef USE_POWER_PINS
    inout  wire         VDD,
    inout  wire         VSS,
`endif
    input  logic        clk_i,
    input  logic        rst_n_i,
    input  logic        clk_aon_i,

    // SPI Mode-0 Slave
    input  logic        spi_sclk_i,
    input  logic        spi_cs_n_i,
    input  logic        spi_mosi_i,
    output logic        spi_miso_o,

    // Tamper, Status, AoD Antenna Switch, and Debug IOs
    input  logic        ext_tamper_n_i,
    output logic        irq_alarm_o,
    output logic        pll_lock_o,
    output logic        tx_active_o,
    output logic        dbg_clk_div_o,
    output logic [3:0]  ant_sw_o,
    input  logic [3:0]  dbg_in_i,
    output logic [3:0]  dbg_out_o,
    output logic [3:0]  dbg_oe_o,

    // RM_IHPSG13_1P_64x16_c2 SRAM Interface
    output logic [5:0]  sram_addr_o,
    output logic [15:0] sram_din_o,
    output logic        sram_men_o,
    output logic        sram_wen_o,
    output logic        sram_ren_o,
    input  logic [15:0] sram_dout_i,

    // Interface to neelshin_rf_tx (2.4 GHz LC-DCO + PA)
    input  logic [7:0]  dco_cnt_gray_i,
    output logic        rf_dco_en_o,
    output logic        rf_pa_en_o,
    output logic [1:0]  rf_pa_pwr_o,
    output logic [5:0]  dco_pvt_o,
    output logic [5:0]  dco_acq_o,
    output logic [7:0]  dco_trk_o,
    output logic        dco_dith_o,

    // Interface to neelshin_ams (TDC + Bandgap/LDO + ROSC Temp/Sensor)
    input  logic [4:0]  tdc_code_i,
    input  logic        rosc_clk_i,
    output logic        ams_ldo_en_o,
    output logic        ams_tdc_en_o,
    output logic        ams_rosc_en_o,
    output logic        ams_sens_mux_o
);

    // Register file wires
    logic [6:0]  reg_sys_ctrl;
    logic [5:0]  reg_ble_ch;
    logic [7:0]  reg_cte_cfg;
    logic [7:0]  reg_adpll_ctrl;
    logic [7:0]  reg_adpll_kp;
    logic [7:0]  reg_adpll_ki;
    logic [5:0]  reg_dco_ovr_pvt;
    logic [5:0]  reg_dco_ovr_acq;
    logic [7:0]  reg_dco_ovr_trk;
    logic [7:0]  reg_dco_k_mod;
    logic [15:0] reg_aon_period;
    logic [7:0]  reg_temp_lo;
    logic [7:0]  reg_temp_hi;
    logic [3:0]  reg_sens_cfg;
    logic [7:0]  reg_dbg_mux;
    logic        tx_trig_pulse;
    logic        tamper_clr_pulse;
    logic        sw_rst_pulse;

    // Effective synchronous-capable active-low reset for datapath blocks
    logic        core_rst_n;
    assign core_rst_n = rst_n_i & ~sw_rst_pulse;

    // Inter-module signals
    logic        puf_ready;
    logic [127:0] puf_root_key;
    logic [47:0] ble_adv_addr;
    logic [7:0]  temp_val;
    logic        tamper_latch;
    logic        temp_alarm;
    logic        auto_tx_req;

    logic        ascon_hash_init;
    logic        ascon_hash_absorb;
    logic        ascon_hash_squeeze;
    logic [63:0] ascon_hash_din;
    logic [63:0] ascon_hash_dout;
    logic        ascon_aead_start;
    logic        ascon_busy;
    logic        ascon_done;
    logic [127:0] ascon_ct;
    logic [63:0] ascon_tag;

    logic        mac_tx_start;
    logic        mac_tx_mod_en;
    logic        mac_sym_bit;
    logic        mac_cte_start;
    logic        mac_tx_busy;
    logic        mac_tx_done;

    logic        gfsk_sym_req;
    logic        cte_active;
    logic        cte_done;
    logic signed [12:0] mod_fcw_delta;

    logic        pll_lock;
    logic [2:0]  adpll_state;
    logic [4:0]  tdc_mon;

    // Top-level Telemetry / TX Sequencer FSM
    typedef enum logic [2:0] {
        SEQ_IDLE       = 3'd0,
        SEQ_ASCON_WAIT = 3'd1,
        SEQ_PLL_WAIT   = 3'd2,
        SEQ_TX_RUN     = 3'd3,
        SEQ_LOG_SRAM   = 3'd4
    } seq_state_t;

    seq_state_t  seq_st;
    logic [23:0] pkt_nonce_cnt;
    logic [127:0] aead_nonce;
    logic [63:0] aead_ad;
    logic [127:0] aead_pt;
    logic        log_wr_req;
    logic [15:0] log_wr_data;
    logic        seq_pll_req;
    logic        seq_pa_req;
    logic        ascon_done_sticky;

    // Nonce = {AdvAddr(48), ChipID(8), 48'h0, pkt_nonce_cnt(24)}
    assign aead_nonce = {ble_adv_addr, `NEELSHIN_CHIP_ID, 48'd0, pkt_nonce_cnt};
    // Associated Data = {ChipID(8), BleCh(6), Phy(2), AdvAddr[23:0], pkt_nonce_cnt(24)}
    assign aead_ad    = {`NEELSHIN_CHIP_ID, reg_ble_ch, reg_sys_ctrl[4:3], ble_adv_addr[23:0], pkt_nonce_cnt};
    // 128-bit Telemetry Plaintext: {Temp(8), StatusFlags(8), SensCfg(4), 4'h0, PktCnt(24), KeySalt(80)}
    assign aead_pt    = {temp_val, {4'd0, temp_alarm, tamper_latch, puf_ready, pll_lock},
                         reg_sens_cfg, 4'h5, pkt_nonce_cnt, puf_root_key[79:0]};

    wire tx_launch_req = puf_ready && (tx_trig_pulse || auto_tx_req);

    always_ff @(posedge clk_i or negedge core_rst_n) begin
        if (!core_rst_n) begin
            seq_st            <= SEQ_IDLE;
            pkt_nonce_cnt     <= 24'd1;
            ascon_aead_start  <= 1'b0;
            mac_tx_start      <= 1'b0;
            log_wr_req        <= 1'b0;
            log_wr_data       <= 16'd0;
            ascon_done_sticky <= 1'b0;
        end else begin
            ascon_aead_start <= 1'b0;
            mac_tx_start     <= 1'b0;
            log_wr_req       <= 1'b0;

            if (ascon_done) begin
                ascon_done_sticky <= 1'b1;
            end

            case (seq_st)
                SEQ_IDLE: begin
                    if (tx_launch_req && !ascon_busy) begin
                        ascon_aead_start  <= 1'b1;
                        ascon_done_sticky <= 1'b0;
                        seq_st            <= SEQ_ASCON_WAIT;
                    end
                end

                SEQ_ASCON_WAIT: begin
                    if (ascon_done) begin
                        // If open-loop override is set, skip waiting for PLL lock
                        if (reg_adpll_ctrl[2] || pll_lock) begin
                            mac_tx_start <= 1'b1;
                            seq_st       <= SEQ_TX_RUN;
                        end else begin
                            seq_st <= SEQ_PLL_WAIT;
                        end
                    end
                end

                SEQ_PLL_WAIT: begin
                    if (pll_lock || reg_adpll_ctrl[2]) begin
                        mac_tx_start <= 1'b1;
                        seq_st       <= SEQ_TX_RUN;
                    end
                end

                SEQ_TX_RUN: begin
                    if (mac_tx_done) begin
                        log_wr_req  <= 1'b1;
                        log_wr_data <= {temp_val, 6'd0, temp_alarm, tamper_latch};
                        seq_st      <= SEQ_LOG_SRAM;
                    end
                end

                SEQ_LOG_SRAM: begin
                    pkt_nonce_cnt <= pkt_nonce_cnt + 24'd1;
                    seq_st        <= SEQ_IDLE;
                end

                default: begin
                    seq_st <= SEQ_IDLE;
                end
            endcase
        end
    end

    assign seq_pll_req = (seq_st == SEQ_PLL_WAIT) || (seq_st == SEQ_TX_RUN) || reg_sys_ctrl[0];
    assign seq_pa_req  = (seq_st == SEQ_TX_RUN) || (reg_sys_ctrl[0] && reg_adpll_ctrl[2]);

    // -------------------------------------------------------------------------
    // Submodule Instantiations
    // -------------------------------------------------------------------------
    neelshin_spi_regs u_spi_regs (
        .clk_i              (clk_i),
        .rst_n_i            (rst_n_i),
        .spi_sclk_i         (spi_sclk_i),
        .spi_cs_n_i         (spi_cs_n_i),
        .spi_mosi_i         (spi_mosi_i),
        .spi_miso_o         (spi_miso_o),
        .pll_lock_i         (pll_lock),
        .tx_busy_i          (seq_st != SEQ_IDLE),
        .puf_ready_i        (puf_ready),
        .tamper_latch_i     (tamper_latch),
        .temp_alarm_i       (temp_alarm),
        .ascon_done_i       (ascon_done_sticky),
        .temp_val_i         (temp_val),
        .tdc_sample_i       (tdc_mon),
        .adpll_state_i      (adpll_state),
        .reg_sys_ctrl_o     (reg_sys_ctrl),
        .reg_ble_ch_o       (reg_ble_ch),
        .reg_cte_cfg_o      (reg_cte_cfg),
        .reg_adpll_ctrl_o   (reg_adpll_ctrl),
        .reg_adpll_kp_o     (reg_adpll_kp),
        .reg_adpll_ki_o     (reg_adpll_ki),
        .reg_dco_ovr_pvt_o  (reg_dco_ovr_pvt),
        .reg_dco_ovr_acq_o  (reg_dco_ovr_acq),
        .reg_dco_ovr_trk_o  (reg_dco_ovr_trk),
        .reg_dco_k_mod_o    (reg_dco_k_mod),
        .reg_aon_period_o   (reg_aon_period),
        .reg_temp_lo_o      (reg_temp_lo),
        .reg_temp_hi_o      (reg_temp_hi),
        .reg_sens_cfg_o     (reg_sens_cfg),
        .reg_dbg_mux_o      (reg_dbg_mux),
        .tx_trig_pulse_o    (tx_trig_pulse),
        .tamper_clr_pulse_o (tamper_clr_pulse),
        .sw_rst_pulse_o     (sw_rst_pulse)
    );

    neelshin_ascon u_ascon (
        .clk_i          (clk_i),
        .rst_n_i        (core_rst_n),
        .hash_init_i    (ascon_hash_init),
        .hash_absorb_i  (ascon_hash_absorb),
        .hash_squeeze_i (ascon_hash_squeeze),
        .hash_din_i     (ascon_hash_din),
        .hash_dout_o    (ascon_hash_dout),
        .aead_start_i   (ascon_aead_start),
        .key_i          (puf_root_key),
        .nonce_i        (aead_nonce),
        .ad_i           (aead_ad),
        .pt_i           (aead_pt),
        .ct_o           (ascon_ct),
        .tag_o          (ascon_tag),
        .busy_o         (ascon_busy),
        .done_o         (ascon_done)
    );

    neelshin_aon_puf u_aon_puf (
        .clk_i                (clk_i),
        .rst_n_i              (core_rst_n),
        .clk_aon_i            (clk_aon_i),
        .ext_tamper_n_i       (ext_tamper_n_i),
        .rosc_clk_i           (rosc_clk_i),
        .aon_auto_en_i        (reg_sys_ctrl[1]),
        .aon_period_i         (reg_aon_period),
        .temp_lo_i            (reg_temp_lo),
        .temp_hi_i            (reg_temp_hi),
        .rosc_en_i            (reg_sens_cfg[0]),
        .gate_win_i           (reg_sens_cfg[3:2]),
        .tamper_clr_pulse_i   (tamper_clr_pulse),
        .log_wr_req_i         (log_wr_req),
        .log_wr_data_i        (log_wr_data),
        .sram_addr_o          (sram_addr_o),
        .sram_din_o           (sram_din_o),
        .sram_men_o           (sram_men_o),
        .sram_wen_o           (sram_wen_o),
        .sram_ren_o           (sram_ren_o),
        .sram_dout_i          (sram_dout_i),
        .ascon_hash_init_o    (ascon_hash_init),
        .ascon_hash_absorb_o  (ascon_hash_absorb),
        .ascon_hash_squeeze_o (ascon_hash_squeeze),
        .ascon_hash_din_o     (ascon_hash_din),
        .ascon_hash_dout_i    (ascon_hash_dout),
        .ascon_done_i         (ascon_done),
        .puf_ready_o          (puf_ready),
        .puf_root_key_o       (puf_root_key),
        .ble_adv_addr_o       (ble_adv_addr),
        .temp_val_o           (temp_val),
        .tamper_latch_o       (tamper_latch),
        .temp_alarm_o         (temp_alarm),
        .irq_alarm_o          (irq_alarm_o),
        .auto_tx_req_o        (auto_tx_req)
    );

    neelshin_ble_mac u_ble_mac (
        .clk_i       (clk_i),
        .rst_n_i     (core_rst_n),
        .tx_start_i  (mac_tx_start),
        .ble_ch_i    (reg_ble_ch),
        .phy_mode_i  (reg_sys_ctrl[4:3]),
        .cte_en_i    (reg_sys_ctrl[2]),
        .adv_addr_i  (ble_adv_addr),
        .nonce_cnt_i (pkt_nonce_cnt),
        .ct_i        (ascon_ct),
        .tag_i       (ascon_tag),
        .sym_req_i   (gfsk_sym_req),
        .cte_done_i  (cte_done),
        .tx_mod_en_o (mac_tx_mod_en),
        .sym_bit_o   (mac_sym_bit),
        .cte_start_o (mac_cte_start),
        .tx_busy_o   (mac_tx_busy),
        .tx_done_o   (mac_tx_done)
    );

    neelshin_gfsk_cte u_gfsk_cte (
        .clk_i           (clk_i),
        .rst_n_i         (core_rst_n),
        .tx_mod_en_i     (mac_tx_mod_en),
        .sym_bit_i       (mac_sym_bit),
        .sym_req_o       (gfsk_sym_req),
        .cte_start_i     (mac_cte_start),
        .cte_len_8us_i   (reg_cte_cfg[4:0]),
        .cte_slot_2us_i  (reg_cte_cfg[5]),
        .ant_pat_len_i   (reg_cte_cfg[7:6]),
        .cte_active_o    (cte_active),
        .cte_done_o      (cte_done),
        .ant_sw_o        (ant_sw_o),
        .mod_fcw_delta_o (mod_fcw_delta)
    );

    neelshin_adpll u_adpll (
        .clk_i           (clk_i),
        .rst_n_i         (core_rst_n),
        .pll_en_i        (reg_adpll_ctrl[0] && seq_pll_req),
        .two_pt_mod_en_i (reg_adpll_ctrl[1]),
        .open_loop_ovr_i (reg_adpll_ctrl[2]),
        .dith_en_i       (reg_adpll_ctrl[3]),
        .lf_shift_i      (reg_adpll_ctrl[7:4]),
        .ble_ch_i        (reg_ble_ch),
        .kp_i            (reg_adpll_kp),
        .ki_i            (reg_adpll_ki),
        .ovr_pvt_i       (reg_dco_ovr_pvt),
        .ovr_acq_i       (reg_dco_ovr_acq),
        .ovr_trk_i       (reg_dco_ovr_trk),
        .dco_k_mod_i     (reg_dco_k_mod),
        .mod_fcw_delta_i (mod_fcw_delta),
        .dco_cnt_gray_i  (dco_cnt_gray_i),
        .tdc_code_i      (tdc_code_i),
        .dco_pvt_o       (dco_pvt_o),
        .dco_acq_o       (dco_acq_o),
        .dco_trk_o       (dco_trk_o),
        .dco_dith_o      (dco_dith_o),
        .pll_lock_o      (pll_lock),
        .adpll_state_o   (adpll_state),
        .tdc_mon_o       (tdc_mon)
    );

    // RF / AMS control outputs
    assign pll_lock_o     = pll_lock;
    assign tx_active_o    = seq_pa_req;
    assign rf_dco_en_o    = seq_pll_req;
    assign rf_pa_en_o     = seq_pa_req;
    assign rf_pa_pwr_o    = reg_sys_ctrl[6:5];
    assign ams_ldo_en_o   = seq_pll_req || reg_sens_cfg[0];
    assign ams_tdc_en_o   = seq_pll_req && !reg_adpll_ctrl[2];
    assign ams_rosc_en_o  = reg_sens_cfg[0];
    assign ams_sens_mux_o = reg_sens_cfg[1];

    // Programmable lab bring-up debug mux (DBG_IO[3:0] and DBG_CLK_DIV)
    assign dbg_oe_o = reg_dbg_mux[7:4];
    always_comb begin
        case (reg_dbg_mux[2:0])
            3'd0:    dbg_out_o = {cte_active, mac_tx_busy, pll_lock, puf_ready};
            3'd1:    dbg_out_o = {1'b0, adpll_state};
            3'd2:    dbg_out_o = tdc_mon[3:0];
            3'd3:    dbg_out_o = dco_trk_o[7:4];
            3'd4:    dbg_out_o = temp_val[7:4];
            3'd5:    dbg_out_o = dbg_in_i; // Loopback BIST mode
            default: dbg_out_o = {dco_dith_o, mac_sym_bit, mac_tx_mod_en, seq_pa_req};
        endcase

        dbg_clk_div_o = reg_dbg_mux[3] ? rosc_clk_i : dco_cnt_gray_i[7];
    end

endmodule

`default_nettype wire

`endif
