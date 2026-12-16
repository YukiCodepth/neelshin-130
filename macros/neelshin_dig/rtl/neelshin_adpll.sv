// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: Closed-loop 2.4 GHz ADPLL with SAR PVT/ACQ calibration, Type-II PI loop filter,
//              two-point GFSK/CTE modulation, 1st-order sigma-delta dither, and SPI open-loop override.
// Note: DCO tuning codes (pvt, acq, trk, dith) use frequency-increasing polarity.

`ifndef __NEELSHIN_ADPLL__
`define __NEELSHIN_ADPLL__

`include "constants.sv"

`default_nettype none

module neelshin_adpll (
    input  logic               clk_i,
    input  logic               rst_n_i,

    // Control and register configuration
    input  logic               pll_en_i,
    input  logic               two_pt_mod_en_i,
    input  logic               open_loop_ovr_i,
    input  logic               dith_en_i,
    input  logic [3:0]         lf_shift_i,
    input  logic [5:0]         ble_ch_i,
    input  logic [7:0]         kp_i,
    input  logic [7:0]         ki_i,
    input  logic [5:0]         ovr_pvt_i,
    input  logic [5:0]         ovr_acq_i,
    input  logic [7:0]         ovr_trk_i,
    input  logic [7:0]         dco_k_mod_i,

    // Baseband modulation input (+/-1024 = +/-250 kHz in full-rate U8.16 LSBs)
    input  logic signed [12:0] mod_fcw_delta_i,

    // Feedback from RF/AMS macros
    input  logic [7:0]         dco_cnt_gray_i,
    input  logic [4:0]         tdc_code_i,

    // DCO tuning outputs to neelshin_rf_tx
    output logic [5:0]         dco_pvt_o,
    output logic [5:0]         dco_acq_o,
    output logic [7:0]         dco_trk_o,
    output logic               dco_dith_o,

    // Status outputs
    output logic               pll_lock_o,
    output logic [2:0]         adpll_state_o,
    output logic [4:0]         tdc_mon_o
);

    // Map BLE logical channel (0..39) to physical RF channel index (0..39: 2402 + 2*rf_ch MHz)
    logic [5:0] rf_ch;
    always_comb begin
        if (ble_ch_i == 6'd37) begin
            rf_ch = 6'd0;                  // Adv Ch 37 -> 2402 MHz
        end else if (ble_ch_i == 6'd38) begin
            rf_ch = 6'd12;                 // Adv Ch 38 -> 2426 MHz
        end else if (ble_ch_i == 6'd39) begin
            rf_ch = 6'd39;                 // Adv Ch 39 -> 2480 MHz
        end else if (ble_ch_i <= 6'd10) begin
            rf_ch = ble_ch_i + 6'd1;       // Data Ch 0..10 -> 2404..2424 MHz
        end else begin
            rf_ch = ble_ch_i + 6'd2;       // Data Ch 11..36 -> 2428..2478 MHz
        end
    end

    // Target prescaled (/4) FCW in U8.16 format
    logic [23:0] fcw_cnt_base;
    logic signed [23:0] mod_delta_cnt_ext;
    logic [23:0] fcw_cnt_total;

    assign fcw_cnt_base      = `FCW_CNT_BASE_2402 + ({18'd0, rf_ch} * `FCW_CNT_STEP_2MHZ);
    // Divide full-rate modulation delta by 4 to match /4 prescaler counter rate
    assign mod_delta_cnt_ext = {{13{mod_fcw_delta_i[12]}}, mod_fcw_delta_i[12:2]};
    assign fcw_cnt_total     = fcw_cnt_base + $unsigned(mod_delta_cnt_ext);

    // 2-FF synchronizer for Gray-coded /4 DCO counter and TDC output
    logic [7:0] gray_s1, gray_s2;
    logic [4:0] tdc_s1, tdc_s2;
    logic [7:0] dco_cnt_bin;
    logic [7:0] dco_cnt_prev;

    function automatic logic [7:0] gray2bin8(input logic [7:0] g);
        logic [7:0] b;
        b[7] = g[7];
        b[6] = b[7] ^ g[6];
        b[5] = b[6] ^ g[5];
        b[4] = b[5] ^ g[4];
        b[3] = b[4] ^ g[3];
        b[2] = b[3] ^ g[2];
        b[1] = b[2] ^ g[1];
        b[0] = b[1] ^ g[0];
        return b;
    endfunction

    assign dco_cnt_bin = gray2bin8(gray_s2);
    assign tdc_mon_o   = tdc_s2;

    // Variable phase R_V (U8.16): integer count + 5-bit TDC fraction
    logic [23:0] var_phase;
    assign var_phase = {dco_cnt_bin, tdc_s2, 11'd0};

    // Reference phase accumulator R_R (U8.16)
    logic [23:0] ref_phase;

    // Signed phase error (modulo-256 wrap-around difference)
    logic signed [23:0] phe_raw;
    logic signed [15:0] phe_sat;
    assign phe_raw = $signed(ref_phase - var_phase);

    always_comb begin
        if (phe_raw > 24'sd32767) begin
            phe_sat = 16'sd32767;
        end else if (phe_raw < -24'sd32768) begin
            phe_sat = -16'sd32768;
        end else begin
            phe_sat = phe_raw[15:0];
        end
    end

    // Internal SAR calibration and tracking control state
    logic [2:0]  state;
    logic [2:0]  sar_bit;
    logic [4:0]  cal_cyc_cnt;
    logic [15:0] cal_dco_acc;
    logic [5:0]  cal_pvt;
    logic [5:0]  cal_acq;
    logic [5:0]  pvt_next;
    logic [5:0]  acq_next;

    // Type-II PI Loop Filter registers (Q16.8 fine code: integer [15:8], frac [7:0])
    logic signed [23:0] pi_integ;
    logic signed [23:0] pi_prop_term;
    logic signed [23:0] pi_ki_term;
    logic signed [23:0] pi_sum;
    logic signed [23:0] mod_ff_term;
    logic signed [23:0] trk_q16_8;
    logic [15:0]        trk_clamped_u8_8;

    // Lock detector counter
    logic [5:0]  lock_cnt;
    logic        phe_in_window;

    // 1st-order Sigma-Delta dither accumulator
    logic [7:0]  sd_acc;
    logic        sd_carry;

    // Frequency delta measured over 1 reference cycle (unsigned wrap-safe)
    logic [7:0]  dco_delta_1cyc;
    assign dco_delta_1cyc = dco_cnt_bin - dco_cnt_prev;

    // Expected counts over 8 ref cycles (PVT_CAL) and 16 ref cycles (ACQ_CAL)
    // fcw_cnt_base is U8.16 -> *8 is [23:13] (11-bit integer), *16 is [23:12] (12-bit integer)
    logic [15:0] exp_cnt_8cyc;
    logic [15:0] exp_cnt_16cyc;
    assign exp_cnt_8cyc  = {5'd0, fcw_cnt_base[23:13]};
    assign exp_cnt_16cyc = {4'd0, fcw_cnt_base[23:12]};

    // Proportional, integral, and two-point modulation feedforward arithmetic
    logic [3:0] shift_eff;
    assign shift_eff = (lf_shift_i > 4'd12) ? 4'd12 : lf_shift_i;

    always_comb begin
        pi_prop_term = ($signed({{8{phe_sat[15]}}, phe_sat}) * $signed({16'd0, kp_i})) >>> shift_eff;
        pi_ki_term   = ($signed({{8{phe_sat[15]}}, phe_sat}) * $signed({16'd0, ki_i})) >>> (shift_eff + 4'd4);

        // Two-point modulation feedforward into fine tracking bank (Q8.8 units)
        // mod_fcw_delta_i (+/-1024) * dco_k_mod_i (U8) >>> 6 -> programmable fine bank gain
        if (two_pt_mod_en_i) begin
            mod_ff_term = ($signed({{11{mod_fcw_delta_i[12]}}, mod_fcw_delta_i}) * $signed({16'd0, dco_k_mod_i})) >>> 5;
        end else begin
            mod_ff_term = 24'sd0;
        end

        pi_sum    = pi_integ + pi_prop_term;
        trk_q16_8 = pi_sum + mod_ff_term;

        if (trk_q16_8 < 24'sd0) begin
            trk_clamped_u8_8 = 16'h0000;
        end else if (trk_q16_8 > 24'sd65535) begin
            trk_clamped_u8_8 = 16'hFFFF;
        end else begin
            trk_clamped_u8_8 = trk_q16_8[15:0];
        end

        // Lock window: |phe| < 0.125 prescaled cycles (8192 in U8.16)
        phe_in_window = (phe_sat > -16'sd8192) && (phe_sat < 16'sd8192);
    end

    // Combinational next-SAR word computation (eliminates blocking assigns in always_ff)
    always_comb begin
        pvt_next = cal_pvt;
        if (cal_dco_acc > exp_cnt_8cyc) begin
            pvt_next[sar_bit] = 1'b0;
        end
        if (sar_bit != 3'd0) begin
            pvt_next[sar_bit - 3'd1] = 1'b1;
        end

        acq_next = cal_acq;
        if (cal_dco_acc > exp_cnt_16cyc) begin
            acq_next[sar_bit] = 1'b0;
        end
        if (sar_bit != 3'd0) begin
            acq_next[sar_bit - 3'd1] = 1'b1;
        end
    end

    // 1st-order Sigma-Delta carry calculation
    logic [8:0] sd_next;
    assign sd_next  = {1'b0, sd_acc} + {1'b0, trk_clamped_u8_8[7:0]};
    assign sd_carry = sd_next[8];

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            gray_s1      <= 8'd0;
            gray_s2      <= 8'd0;
            tdc_s1       <= 5'd0;
            tdc_s2       <= 5'd0;
            dco_cnt_prev <= 8'd0;
            ref_phase    <= 24'd0;
            state        <= `ADPLL_ST_IDLE;
            sar_bit      <= 3'd5;
            cal_cyc_cnt  <= 5'd0;
            cal_dco_acc  <= 16'd0;
            cal_pvt      <= 6'd32;
            cal_acq      <= 6'd32;
            pi_integ     <= 24'sd32768; // Mid-scale tracking (128.0 in Q8.8)
            lock_cnt     <= 6'd0;
            sd_acc       <= 8'd0;
        end else begin
            gray_s1      <= dco_cnt_gray_i;
            gray_s2      <= gray_s1;
            tdc_s1       <= tdc_code_i;
            tdc_s2       <= tdc_s1;
            dco_cnt_prev <= dco_cnt_bin;

            if (!pll_en_i || open_loop_ovr_i) begin
                state       <= `ADPLL_ST_IDLE;
                sar_bit     <= 3'd5;
                cal_cyc_cnt <= 5'd0;
                cal_dco_acc <= 16'd0;
                cal_pvt     <= 6'd32;
                cal_acq     <= 6'd32;
                pi_integ    <= 24'sd32768;
                lock_cnt    <= 6'd0;
                ref_phase   <= var_phase;
                sd_acc      <= 8'd0;
            end else begin
                case (state)
                    `ADPLL_ST_IDLE: begin
                        // Start PVT coarse binary search at MSB (bit 5)
                        state       <= `ADPLL_ST_PVT_CAL;
                        sar_bit     <= 3'd5;
                        cal_pvt     <= 6'b10_0000;
                        cal_acq     <= 6'd32;
                        cal_cyc_cnt <= 5'd0;
                        cal_dco_acc <= 16'd0;
                        pi_integ    <= 24'sd32768;
                        lock_cnt    <= 6'd0;
                    end

                    `ADPLL_ST_PVT_CAL: begin
                        // Wait 4 cycles for DCO + 2-FF Gray sync settling, then accumulate 8 cycles
                        if (cal_cyc_cnt < 5'd4) begin
                            cal_cyc_cnt <= cal_cyc_cnt + 5'd1;
                            cal_dco_acc <= 16'd0;
                        end else if (cal_cyc_cnt < 5'd12) begin
                            cal_cyc_cnt <= cal_cyc_cnt + 5'd1;
                            cal_dco_acc <= cal_dco_acc + {8'd0, dco_delta_1cyc};
                        end else begin
                            cal_cyc_cnt <= 5'd0;
                            cal_dco_acc <= 16'd0;
                            cal_pvt     <= pvt_next;
                            if (sar_bit == 3'd0) begin
                                cal_acq <= 6'b10_0000;
                                sar_bit <= 3'd5;
                                state   <= `ADPLL_ST_ACQ_CAL;
                            end else begin
                                sar_bit <= sar_bit - 3'd1;
                            end
                        end
                    end

                    `ADPLL_ST_ACQ_CAL: begin
                        // Wait 4 cycles for DCO + 2-FF Gray sync settling, then accumulate 16 cycles
                        if (cal_cyc_cnt < 5'd4) begin
                            cal_cyc_cnt <= cal_cyc_cnt + 5'd1;
                            cal_dco_acc <= 16'd0;
                        end else if (cal_cyc_cnt < 5'd20) begin
                            cal_cyc_cnt <= cal_cyc_cnt + 5'd1;
                            cal_dco_acc <= cal_dco_acc + {8'd0, dco_delta_1cyc};
                        end else begin
                            cal_cyc_cnt <= 5'd0;
                            cal_dco_acc <= 16'd0;
                            cal_acq     <= acq_next;
                            if (sar_bit == 3'd0) begin
                                // Bumpless phase alignment before closing Type-II tracking loop
                                ref_phase <= var_phase + fcw_cnt_total;
                                pi_integ  <= 24'sd32768;
                                lock_cnt  <= 6'd0;
                                state     <= `ADPLL_ST_TRACK;
                            end else begin
                                sar_bit <= sar_bit - 3'd1;
                            end
                        end
                    end

                    `ADPLL_ST_TRACK,
                    `ADPLL_ST_LOCKED: begin
                        ref_phase <= ref_phase + fcw_cnt_total;

                        // Saturating integral accumulator update (clamped to [0..65535])
                        if ((pi_integ + pi_ki_term) < 24'sd0) begin
                            pi_integ <= 24'sd0;
                        end else if ((pi_integ + pi_ki_term) > 24'sd65535) begin
                            pi_integ <= 24'sd65535;
                        end else begin
                            pi_integ <= pi_integ + pi_ki_term;
                        end

                        // Sigma-Delta fractional dither update
                        if (dith_en_i) begin
                            sd_acc <= sd_next[7:0];
                        end else begin
                            sd_acc <= 8'd0;
                        end

                        // Lock detector hysteresis
                        if (phe_in_window) begin
                            if (lock_cnt == 6'd31) begin
                                state <= `ADPLL_ST_LOCKED;
                            end else begin
                                lock_cnt <= lock_cnt + 6'd1;
                            end
                        end else begin
                            lock_cnt <= 6'd0;
                            state    <= `ADPLL_ST_TRACK;
                        end
                    end

                    default: begin
                        state <= `ADPLL_ST_IDLE;
                    end
                endcase
            end
        end
    end

    // Output mux with SPI open-loop override for first-silicon bring-up
    assign dco_pvt_o     = open_loop_ovr_i ? ovr_pvt_i : cal_pvt;
    assign dco_acq_o     = open_loop_ovr_i ? ovr_acq_i : cal_acq;
    assign dco_trk_o     = open_loop_ovr_i ? ovr_trk_i : trk_clamped_u8_8[15:8];
    assign dco_dith_o    = open_loop_ovr_i ? 1'b0      : (dith_en_i ? sd_carry : 1'b0);
    assign pll_lock_o    = (state == `ADPLL_ST_LOCKED);
    assign adpll_state_o = state;

endmodule

`default_nettype wire

`endif
