// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: 16x-oversampled BLE GFSK (BT=0.5) pulse shaper and BLE 5.1 CTE / 4-pin AoD antenna switch controller.

`ifndef __NEELSHIN_GFSK_CTE__
`define __NEELSHIN_GFSK_CTE__

`default_nettype none

module neelshin_gfsk_cte (
    input  logic               clk_i,
    input  logic               rst_n_i,

    // Modulator control from BLE MAC
    input  logic               tx_mod_en_i,
    input  logic               sym_bit_i,
    output logic               sym_req_o,

    // BLE 5.1 CTE and AoD antenna switch control
    input  logic               cte_start_i,
    input  logic [4:0]         cte_len_8us_i,
    input  logic               cte_slot_2us_i,
    input  logic [1:0]         ant_pat_len_i,
    output logic               cte_active_o,
    output logic               cte_done_o,
    output logic [3:0]         ant_sw_o,

    // Signed frequency deviation in full-rate U8.16 FCW LSBs (+/-1024 = +/-250 kHz)
    output logic signed [12:0] mod_fcw_delta_o
);

    // 16x oversampling phase counter (1 Mbps symbol = 16 cycles at 16 MHz)
    logic [3:0] ph_cnt;

    // 3-symbol shift window for causal BT=0.5 Gaussian transition
    logic sym_prev;
    logic sym_curr;
    logic sym_next;

    // Exact BT=0.5 Gaussian step-response weights scaled so W_prev + W_curr + W_next = 1024
    logic [10:0] w_prev;
    logic [10:0] w_next;
    logic [10:0] w_curr;

    function automatic logic [10:0] gauss_tail_lut(input logic [3:0] idx);
        case (idx)
            4'd0:    gauss_tail_lut = 11'd464;
            4'd1:    gauss_tail_lut = 11'd370;
            4'd2:    gauss_tail_lut = 11'd284;
            4'd3:    gauss_tail_lut = 11'd209;
            4'd4:    gauss_tail_lut = 11'd148;
            4'd5:    gauss_tail_lut = 11'd100;
            4'd6:    gauss_tail_lut = 11'd64;
            4'd7:    gauss_tail_lut = 11'd39;
            4'd8:    gauss_tail_lut = 11'd23;
            4'd9:    gauss_tail_lut = 11'd13;
            4'd10:   gauss_tail_lut = 11'd7;
            4'd11:   gauss_tail_lut = 11'd3;
            4'd12:   gauss_tail_lut = 11'd2;
            4'd13:   gauss_tail_lut = 11'd1;
            4'd14:   gauss_tail_lut = 11'd0;
            default: gauss_tail_lut = 11'd0;
        endcase
    endfunction

    always_comb begin
        w_prev = gauss_tail_lut(ph_cnt);
        w_next = gauss_tail_lut(4'd15 - ph_cnt);
        w_curr = 11'd1024 - w_prev - w_next;
    end

    logic signed [12:0] term_prev;
    logic signed [12:0] term_curr;
    logic signed [12:0] term_next;
    logic signed [12:0] gfsk_sum;

    assign term_prev = sym_prev ? $signed({2'b00, w_prev}) : -$signed({2'b00, w_prev});
    assign term_curr = sym_curr ? $signed({2'b00, w_curr}) : -$signed({2'b00, w_curr});
    assign term_next = sym_next ? $signed({2'b00, w_next}) : -$signed({2'b00, w_next});
    assign gfsk_sum  = term_prev + term_curr + term_next;

    // BLE 5.1 CTE timing state (4 us guard + 8 us ref + remaining AoD switch/sample slots)
    localparam logic [11:0] CTE_GUARD_REF_CYC = 12'd192; // 12 us * 16 MHz

    logic        cte_run;
    logic [11:0] cte_cyc_cnt;
    logic [11:0] cte_total_cyc;
    logic [5:0]  slot_cyc_cnt;
    logic [5:0]  slot_period_cyc;
    logic [1:0]  ant_idx;
    logic [1:0]  ant_max_idx;
    logic [4:0]  cte_len_clamped;

    always_comb begin
        // Clamp CTE length per BLE 5.1 spec to [2..20] units of 8 us (16 us .. 160 us)
        if (cte_len_8us_i < 5'd2) begin
            cte_len_clamped = 5'd2;
        end else if (cte_len_8us_i > 5'd20) begin
            cte_len_clamped = 5'd20;
        end else begin
            cte_len_clamped = cte_len_8us_i;
        end

        // 8 us = 128 cycles at 16 MHz -> cte_len_clamped << 7
        cte_total_cyc   = {cte_len_clamped, 7'd0};
        // 1 us slots switch every 2 us (32 cycles), 2 us slots switch every 4 us (64 cycles)
        slot_period_cyc = cte_slot_2us_i ? 6'd63 : 6'd31;

        case (ant_pat_len_i)
            2'd0:    ant_max_idx = 2'd1; // 2 antennas
            2'd1:    ant_max_idx = 2'd2; // 3 antennas
            default: ant_max_idx = 2'd3; // 4 antennas
        endcase
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            ph_cnt          <= 4'd0;
            sym_prev        <= 1'b0;
            sym_curr        <= 1'b0;
            sym_next        <= 1'b0;
            sym_req_o       <= 1'b0;
            mod_fcw_delta_o <= 13'sd0;
            cte_run         <= 1'b0;
            cte_cyc_cnt     <= 12'd0;
            slot_cyc_cnt    <= 6'd0;
            ant_idx         <= 2'd0;
            cte_done_o      <= 1'b0;
        end else begin
            sym_req_o  <= 1'b0;
            cte_done_o <= 1'b0;

            if (cte_start_i && !cte_run) begin
                cte_run      <= 1'b1;
                cte_cyc_cnt  <= 12'd0;
                slot_cyc_cnt <= 6'd0;
                ant_idx      <= 2'd0;
            end

            if (tx_mod_en_i || cte_run) begin
                mod_fcw_delta_o <= gfsk_sum;

                if (ph_cnt == 4'd15) begin
                    ph_cnt   <= 4'd0;
                    sym_prev <= sym_curr;
                    sym_curr <= sym_next;
                    // Constant +1 symbol during CTE gives exact +250 kHz unmodulated carrier
                    sym_next <= cte_run ? 1'b1 : sym_bit_i;
                    if (!cte_run) begin
                        sym_req_o <= 1'b1;
                    end
                end else begin
                    ph_cnt <= ph_cnt + 4'd1;
                end
            end else begin
                ph_cnt          <= 4'd0;
                sym_prev        <= 1'b0;
                sym_curr        <= 1'b0;
                sym_next        <= 1'b0;
                mod_fcw_delta_o <= 13'sd0;
            end

            // CTE duration and AoD switch timing
            if (cte_run) begin
                if (cte_cyc_cnt + 12'd1 >= cte_total_cyc) begin
                    cte_run      <= 1'b0;
                    cte_cyc_cnt  <= 12'd0;
                    slot_cyc_cnt <= 6'd0;
                    ant_idx      <= 2'd0;
                    cte_done_o   <= 1'b1;
                end else begin
                    cte_cyc_cnt <= cte_cyc_cnt + 12'd1;
                    if (cte_cyc_cnt >= CTE_GUARD_REF_CYC) begin
                        if (slot_cyc_cnt == slot_period_cyc) begin
                            slot_cyc_cnt <= 6'd0;
                            if (ant_idx == ant_max_idx) begin
                                ant_idx <= 2'd0;
                            end else begin
                                ant_idx <= ant_idx + 2'd1;
                            end
                        end else begin
                            slot_cyc_cnt <= slot_cyc_cnt + 6'd1;
                        end
                    end else begin
                        slot_cyc_cnt <= 6'd0;
                        ant_idx      <= 2'd0;
                    end
                end
            end else begin
                ant_idx <= 2'd0;
            end
        end
    end

    assign cte_active_o = cte_run;

    // One-hot deterministic antenna switch driver (defaults to antenna 0)
    always_comb begin
        case (ant_idx)
            2'd0:    ant_sw_o = 4'b0001;
            2'd1:    ant_sw_o = 4'b0010;
            2'd2:    ant_sw_o = 4'b0100;
            default: ant_sw_o = 4'b1000;
        endcase
    end

endmodule

`default_nettype wire

`endif
