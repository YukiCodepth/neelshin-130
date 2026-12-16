`timescale 1ns/1ps

module sg13g2_and2_1 (input wire A, input wire B, output wire X);
    assign #0.060 X = A & B;
endmodule

module sg13g2_buf_1 (input wire A, output wire X);
    assign #0.065 X = A;
endmodule

module tb_neelshin_ams_dig;
    reg        clk_ref = 0, rst_n = 0, clk_div4 = 0, tdc_en = 1, rosc_raw = 0, rosc_en = 1;
    wire [7:0] gray;
    wire [4:0] tdc_code;
    wire       rosc_clk;

    neelshin_ams_dig dut (
        .clk_ref_i      (clk_ref),
        .rst_n_i        (rst_n),
        .clk_div4_i     (clk_div4),
        .ams_tdc_en_i   (tdc_en),
        .rosc_raw_i     (rosc_raw),
        .ams_rosc_en_i  (rosc_en),
        .dco_cnt_gray_o (gray),
        .tdc_code_o     (tdc_code),
        .rosc_clk_o     (rosc_clk)
    );

    // 600 MHz clk_div4 (1.666 ns) & 32 MHz rosc_raw (31.25 ns)
    always #0.833 clk_div4 = ~clk_div4;
    always #15.625 rosc_raw = ~rosc_raw;

    reg [7:0] prev_gray;
    integer   gray_errs = 0, rosc_edges = 0, i, ph;
    reg [7:0] diff;
    integer   pop;

    always @(posedge rosc_clk) rosc_edges = rosc_edges + 1;

    initial begin
        #5 rst_n = 1;
        // Check 300 consecutive Gray transitions (single-bit Hamming distance)
        @(posedge clk_div4); #0.1; prev_gray = gray;
        for (i = 0; i < 300; i = i + 1) begin
            @(posedge clk_div4); #0.1;
            diff = gray ^ prev_gray;
            pop = diff[0]+diff[1]+diff[2]+diff[3]+diff[4]+diff[5]+diff[6]+diff[7];
            if (pop != 1) gray_errs = gray_errs + 1;
            prev_gray = gray;
        end

        // Sweep clk_ref sampling phase across one full clk_div4 cycle (10 steps)
        $display("=== TDC PHASE SWEEP (65ps/tap, T_div4=1.666ns) ===");
        for (ph = 0; ph < 10; ph = ph + 1) begin
            @(posedge clk_div4);
            #(0.12 + ph * 0.16);
            clk_ref = 1; #1.0;
            $display("  dt=%0.3fns -> tdc_code=%2d  tdc_q=%b", 0.12 + ph*0.16, tdc_code, dut.tdc_q);
            clk_ref = 0; #5.0;
        end

        // Verify ROSC /8 count (~16 edges in ~4us at 4MHz)
        rosc_edges = 0;
        #2000;
        $display("=== SUMMARY: gray_errs=%0d | rosc_div8_edges_in_2us=%0d (exp 8) ===", gray_errs, rosc_edges);
        if (gray_errs != 0 || rosc_edges < 7 || rosc_edges > 9) $fatal(1, "AMS_DIG TB FAILED");
        $display("[PASS] neelshin_ams_dig functional verification passed");
        $finish;
    end
endmodule
