// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: NEELSHIN V1 AMS digital sub-macro (600 MHz 8-bit Gray counter,
//              31-tap delay-line TDC with majority-vote bubble filter, ROSC /8 divider).

`timescale 1ns/1ps

module neelshin_ams_dig (
`ifdef USE_POWER_PINS
    inout  wire       VDD,
    inout  wire       VSS,
`endif
    input  wire       clk_ref_i,
    input  wire       rst_n_i,
    input  wire       clk_div4_i,
    input  wire       ams_tdc_en_i,
    input  wire       rosc_raw_i,
    input  wire       ams_rosc_en_i,
    output reg  [7:0] dco_cnt_gray_o,
    output wire [4:0] tdc_code_o,
    output wire       rosc_clk_o
);

    // 1. 600 MHz Synchronous 8-bit Gray Counter (glitch-free registered output)
    reg [7:0] cnt_bin;
    always @(posedge clk_div4_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            cnt_bin        <= 8'd0;
            dco_cnt_gray_o <= 8'd0;
        end else begin
            cnt_bin        <= cnt_bin + 8'd1;
            dco_cnt_gray_o <= cnt_bin ^ {1'b0, cnt_bin[7:1]};
        end
    end

    // 2. 5-bit Delay-Line TDC (31x sg13g2_buf_1 taps + 32 sampler FFs)
    (* keep = "true" *) wire [31:0] tdc_tap;

    (* keep = "true" *) sg13g2_and2_1 u_tdc_gate (
        .A (clk_div4_i),
        .B (ams_tdc_en_i),
        .X (tdc_tap[0])
    );

    genvar i;
    generate
        for (i = 0; i < 31; i = i + 1) begin : gen_tdc_dly
            (* keep = "true" *) sg13g2_buf_1 u_tdc_dly (
                .A (tdc_tap[i]),
                .X (tdc_tap[i+1])
            );
        end
    endgenerate

    reg [31:0] tdc_q;
    always @(posedge clk_ref_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            tdc_q <= 32'd0;
        end else if (ams_tdc_en_i) begin
            tdc_q <= tdc_tap;
        end else begin
            tdc_q <= 32'd0;
        end
    end

    // 3-tap majority-vote bubble filter + single-pass 1->0 rising-edge encoder
    wire [31:0] tdc_m;
    assign tdc_m[0]  = tdc_q[0];
    assign tdc_m[31] = tdc_q[31];
    generate
        for (i = 1; i < 31; i = i + 1) begin : gen_maj3
            assign tdc_m[i] = (tdc_q[i-1] & tdc_q[i]) |
                              (tdc_q[i]   & tdc_q[i+1]) |
                              (tdc_q[i-1] & tdc_q[i+1]);
        end
    endgenerate

    reg [4:0] tdc_enc;
    integer   k;
    always @(*) begin
        tdc_enc = tdc_m[31] ? 5'd31 : 5'd0;
        for (k = 30; k >= 0; k = k - 1) begin
            if (tdc_m[k] && !tdc_m[k+1]) begin
                tdc_enc = k[4:0];
            end
        end
    end
    assign tdc_code_o = tdc_enc;

    // 3. ROSC /8 Divider (~24-42 MHz raw -> ~3.0-5.3 MHz rosc_clk_o)
    reg [2:0] rosc_div;
    always @(posedge rosc_raw_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            rosc_div <= 3'd0;
        end else if (ams_rosc_en_i) begin
            rosc_div <= rosc_div + 3'd1;
        end else begin
            rosc_div <= 3'd0;
        end
    end
    assign rosc_clk_o = rosc_div[2];

endmodule
