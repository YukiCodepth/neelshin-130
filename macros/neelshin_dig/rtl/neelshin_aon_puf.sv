// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: Cold-boot RM_IHPSG13_1P_64x16_c2 SRAM-PUF key extractor, event ring-buffer logger,
//              32.768 kHz wake-up scheduler, ROSC temperature/sensor frequency counter, and tamper latch.

`ifndef __NEELSHIN_AON_PUF__
`define __NEELSHIN_AON_PUF__

`default_nettype none

module neelshin_aon_puf (
    input  logic         clk_i,
    input  logic         rst_n_i,

    // External AON / sensor inputs
    input  logic         clk_aon_i,
    input  logic         ext_tamper_n_i,
    input  logic         rosc_clk_i,

    // Configuration from SPI registers
    input  logic         aon_auto_en_i,
    input  logic [15:0]  aon_period_i,
    input  logic [7:0]   temp_lo_i,
    input  logic [7:0]   temp_hi_i,
    input  logic         rosc_en_i,
    input  logic [1:0]   gate_win_i,
    input  logic         tamper_clr_pulse_i,

    // Telemetry log write request after TX
    input  logic         log_wr_req_i,
    input  logic [15:0]  log_wr_data_i,

    // Interface to RM_IHPSG13_1P_64x16_c2 foundry SRAM
    output logic [5:0]   sram_addr_o,
    output logic [15:0]  sram_din_o,
    output logic         sram_men_o,
    output logic         sram_wen_o,
    output logic         sram_ren_o,
    input  logic [15:0]  sram_dout_i,

    // Interface to shared Ascon-Hash sponge during boot
    output logic         ascon_hash_init_o,
    output logic         ascon_hash_absorb_o,
    output logic         ascon_hash_squeeze_o,
    output logic [63:0]  ascon_hash_din_o,
    input  logic [63:0]  ascon_hash_dout_i,
    input  logic         ascon_done_i,

    // Security and wake-up outputs
    output logic         puf_ready_o,
    output logic [127:0] puf_root_key_o,
    output logic [47:0]  ble_adv_addr_o,
    output logic [7:0]   temp_val_o,
    output logic         tamper_latch_o,
    output logic         temp_alarm_o,
    output logic         irq_alarm_o,
    output logic         auto_tx_req_o
);

    // -------------------------------------------------------------------------
    // 1. Cold-Boot SRAM-PUF Extraction (Reads all 64 x 16b = 1024 raw SRAM bits)
    // -------------------------------------------------------------------------
    typedef enum logic [3:0] {
        PUF_INIT        = 4'd0,
        PUF_INIT_WAIT   = 4'd1,
        PUF_SRAM_RD     = 4'd2,
        PUF_SRAM_WAIT   = 4'd3,
        PUF_SRAM_CAP    = 4'd4,
        PUF_ABSORB_WAIT = 4'd5,
        PUF_PAD_ABSORB  = 4'd6,
        PUF_PAD_WAIT    = 4'd7,
        PUF_SQUEEZE_LO  = 4'd8,
        PUF_DONE        = 4'd9
    } puf_state_t;

    puf_state_t  puf_st;
    logic [5:0]  sram_rd_idx;
    logic [1:0]  word_in_blk;
    logic [47:0] blk_buf;
    logic [5:0]  log_wr_ptr;

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            puf_st               <= PUF_INIT;
            sram_rd_idx          <= 6'd0;
            word_in_blk          <= 2'd0;
            blk_buf              <= 48'd0;
            log_wr_ptr           <= 6'd0;
            sram_addr_o          <= 6'd0;
            sram_din_o           <= 16'd0;
            sram_men_o           <= 1'b0;
            sram_wen_o           <= 1'b0;
            sram_ren_o           <= 1'b0;
            ascon_hash_init_o    <= 1'b0;
            ascon_hash_absorb_o  <= 1'b0;
            ascon_hash_squeeze_o <= 1'b0;
            ascon_hash_din_o     <= 64'd0;
            puf_ready_o          <= 1'b0;
            puf_root_key_o       <= 128'd0;
        end else begin
            ascon_hash_init_o    <= 1'b0;
            ascon_hash_absorb_o  <= 1'b0;
            ascon_hash_squeeze_o <= 1'b0;
            sram_men_o           <= 1'b0;
            sram_wen_o           <= 1'b0;
            sram_ren_o           <= 1'b0;

            case (puf_st)
                PUF_INIT: begin
                    ascon_hash_init_o <= 1'b1;
                    puf_st            <= PUF_INIT_WAIT;
                end

                PUF_INIT_WAIT: begin
                    if (ascon_done_i) begin
                        sram_rd_idx <= 6'd0;
                        word_in_blk <= 2'd0;
                        puf_st      <= PUF_SRAM_RD;
                    end
                end

                PUF_SRAM_RD: begin
                    sram_addr_o <= sram_rd_idx;
                    sram_men_o  <= 1'b1;
                    sram_ren_o  <= 1'b1;
                    puf_st      <= PUF_SRAM_WAIT;
                end

                PUF_SRAM_WAIT: begin
                    // Wait 1 clock edge for synchronous RM_IHPSG13_1P_64x16_c2 A_DOUT
                    puf_st <= PUF_SRAM_CAP;
                end

                PUF_SRAM_CAP: begin
                    // Pack 4 x 16-bit SRAM words into one 64-bit Ascon-Hash block
                    blk_buf <= {blk_buf[31:0], sram_dout_i};
                    if (word_in_blk == 2'd3) begin
                        ascon_hash_din_o    <= {blk_buf[47:0], sram_dout_i};
                        ascon_hash_absorb_o <= 1'b1;
                        word_in_blk         <= 2'd0;
                        puf_st              <= PUF_ABSORB_WAIT;
                    end else begin
                        word_in_blk <= word_in_blk + 2'd1;
                        sram_rd_idx <= sram_rd_idx + 6'd1;
                        puf_st      <= PUF_SRAM_RD;
                    end
                end

                PUF_ABSORB_WAIT: begin
                    if (ascon_done_i) begin
                        if (sram_rd_idx == 6'd63) begin
                            puf_st <= PUF_PAD_ABSORB;
                        end else begin
                            sram_rd_idx <= sram_rd_idx + 6'd1;
                            puf_st      <= PUF_SRAM_RD;
                        end
                    end
                end

                PUF_PAD_ABSORB: begin
                    // Final 10* padding block for Ascon-Hash
                    ascon_hash_din_o    <= 64'h8000_0000_0000_0000;
                    ascon_hash_absorb_o <= 1'b1;
                    puf_st              <= PUF_PAD_WAIT;
                end

                PUF_PAD_WAIT: begin
                    if (ascon_done_i) begin
                        puf_root_key_o[127:64] <= ascon_hash_dout_i;
                        ascon_hash_squeeze_o   <= 1'b1;
                        puf_st                 <= PUF_SQUEEZE_LO;
                    end
                end

                PUF_SQUEEZE_LO: begin
                    if (ascon_done_i) begin
                        puf_root_key_o[63:0] <= ascon_hash_dout_i;
                        puf_ready_o          <= 1'b1;
                        puf_st               <= PUF_DONE;
                    end
                end

                PUF_DONE: begin
                    // Reuse SRAM as 64-entry telemetry and tamper ring buffer
                    if (log_wr_req_i) begin
                        sram_addr_o <= log_wr_ptr;
                        sram_din_o  <= log_wr_data_i;
                        sram_men_o  <= 1'b1;
                        sram_wen_o  <= 1'b1;
                        log_wr_ptr  <= log_wr_ptr + 6'd1;
                    end
                end

                default: begin
                    puf_st <= PUF_INIT;
                end
            endcase
        end
    end

    // Derive deterministic BLE Static Random Address from volatile PUF key (MSBs = 2'b11)
    assign ble_adv_addr_o = {2'b11, puf_root_key_o[45:0]};

    // -------------------------------------------------------------------------
    // 2. Always-On Wake-Up Scheduler, Tamper Latch, and ROSC Sensor Counter
    // -------------------------------------------------------------------------
    logic [2:0] aon_clk_sync;
    logic [2:0] rosc_sync;
    logic [1:0] tamper_n_sync;

    logic aon_rise;
    logic rosc_rise;
    logic ext_tamper_active;

    assign aon_rise          = (aon_clk_sync[2:1] == 2'b01);
    assign rosc_rise         = (rosc_sync[2:1] == 2'b01);
    assign ext_tamper_active = ~tamper_n_sync[1];

    logic [4:0]  aon_div32;
    logic [15:0] aon_tick_cnt;
    logic [8:0]  gate_cyc_cnt;
    logic [8:0]  gate_limit;
    logic [7:0]  rosc_edge_cnt;
    logic        prev_alarm_any;

    always_comb begin
        case (gate_win_i)
            2'd0:    gate_limit = 9'd63;
            2'd1:    gate_limit = 9'd127;
            2'd2:    gate_limit = 9'd255;
            default: gate_limit = 9'd511;
        endcase
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            aon_clk_sync   <= 3'b000;
            rosc_sync      <= 3'b000;
            tamper_n_sync  <= 2'b11;
            aon_div32      <= 5'd0;
            aon_tick_cnt   <= 16'd0;
            gate_cyc_cnt   <= 9'd0;
            rosc_edge_cnt  <= 8'd0;
            temp_val_o     <= 8'h80;
            tamper_latch_o <= 1'b0;
            temp_alarm_o   <= 1'b0;
            prev_alarm_any <= 1'b0;
            auto_tx_req_o  <= 1'b0;
        end else begin
            aon_clk_sync  <= {aon_clk_sync[1:0], clk_aon_i};
            rosc_sync     <= {rosc_sync[1:0], rosc_clk_i};
            tamper_n_sync <= {tamper_n_sync[0], ext_tamper_n_i};
            auto_tx_req_o <= 1'b0;

            // Tamper latch (external active-low case/seal open)
            if (tamper_clr_pulse_i) begin
                tamper_latch_o <= 1'b0;
                temp_alarm_o   <= 1'b0;
            end else if (ext_tamper_active) begin
                tamper_latch_o <= 1'b1;
            end

            // ROSC temperature / external analog voltage frequency measurement
            if (rosc_en_i) begin
                if (gate_cyc_cnt == gate_limit) begin
                    gate_cyc_cnt  <= 9'd0;
                    rosc_edge_cnt <= 8'd0;
                    temp_val_o    <= rosc_edge_cnt;
                    if (!tamper_clr_pulse_i && ((rosc_edge_cnt < temp_lo_i) || (rosc_edge_cnt > temp_hi_i))) begin
                        temp_alarm_o <= 1'b1;
                    end
                end else begin
                    gate_cyc_cnt <= gate_cyc_cnt + 9'd1;
                    if (rosc_rise && (rosc_edge_cnt != 8'hFF)) begin
                        rosc_edge_cnt <= rosc_edge_cnt + 8'd1;
                    end
                end
            end else begin
                gate_cyc_cnt  <= 9'd0;
                rosc_edge_cnt <= 8'd0;
            end

            // Periodic 1.024 kHz wake-up scheduler
            if (aon_auto_en_i && puf_ready_o) begin
                if (aon_rise) begin
                    aon_div32 <= aon_div32 + 5'd1;
                    if (aon_div32 == 5'd31) begin
                        if ((aon_period_i != 16'd0) && (aon_tick_cnt + 16'd1 >= aon_period_i)) begin
                            aon_tick_cnt  <= 16'd0;
                            auto_tx_req_o <= 1'b1;
                        end else begin
                            aon_tick_cnt <= aon_tick_cnt + 16'd1;
                        end
                    end
                end
            end else begin
                aon_div32    <= 5'd0;
                aon_tick_cnt <= 16'd0;
            end

            // Immediate alarm-driven TX burst on rising edge of tamper or temp excursion
            prev_alarm_any <= (tamper_latch_o | temp_alarm_o);
            if (aon_auto_en_i && puf_ready_o && (tamper_latch_o || temp_alarm_o) && !prev_alarm_any) begin
                auto_tx_req_o <= 1'b1;
            end
        end
    end

    assign irq_alarm_o = tamper_latch_o | temp_alarm_o;

endmodule

`default_nettype wire

`endif
