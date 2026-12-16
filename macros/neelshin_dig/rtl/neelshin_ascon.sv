// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: 320-bit Ascon-p permutation core supporting Ascon-Hash (PUF KDF) and Ascon-128a AEAD.

`ifndef __NEELSHIN_ASCON__
`define __NEELSHIN_ASCON__

`default_nettype none

module neelshin_ascon (
    input  logic         clk_i,
    input  logic         rst_n_i,

    // Ascon-Hash interface (for SRAM-PUF root key conditioning)
    input  logic         hash_init_i,
    input  logic         hash_absorb_i,
    input  logic         hash_squeeze_i,
    input  logic [63:0]  hash_din_i,
    output logic [63:0]  hash_dout_o,

    // Ascon-128a AEAD interface (for BLE telemetry packet encryption + auth)
    input  logic         aead_start_i,
    input  logic [127:0] key_i,
    input  logic [127:0] nonce_i,
    input  logic [63:0]  ad_i,
    input  logic [127:0] pt_i,
    output logic [127:0] ct_o,
    output logic [63:0]  tag_o,

    output logic         busy_o,
    output logic         done_o
);

    // Ascon IV constants (Ascon v1.2 / SP 800-232 compatible)
    localparam logic [63:0] IV_ASCON_HASH = 64'h0040_0C00_0000_0000;
    localparam logic [63:0] IV_ASCON_128A = 64'h8080_0C08_0000_0000;

    typedef enum logic [2:0] {
        ST_IDLE       = 3'd0,
        ST_HASH_PERM  = 3'd1,
        ST_AEAD_INIT  = 3'd2,
        ST_AEAD_AD    = 3'd3,
        ST_AEAD_PT    = 3'd4,
        ST_AEAD_FINAL = 3'd5
    } ascon_state_t;

    ascon_state_t state;
    logic [3:0]   rnd_idx;

    // 320-bit sponge state
    logic [63:0]  x0, x1, x2, x3, x4;
    logic [127:0] key_lat;
    logic [63:0]  ad_lat;
    logic [127:0] pt_lat;

    // Combinational single Ascon-p round (p_C -> p_S -> p_L)
    logic [7:0]  rc;
    logic [63:0] c2;
    logic [63:0] a0, a1, a2, a3, a4;
    logic [63:0] t0, t1, t2, t3, t4;
    logic [63:0] b0, b1, b2, b3, b4;
    logic [63:0] m0, m1, m2, m3, m4;
    logic [63:0] n0, n1, n2, n3, n4;

    always_comb begin
        rc = {(4'd15 - rnd_idx), rnd_idx};
        c2 = x2 ^ {56'd0, rc};

        // Substitution layer p_S (5-bit bit-sliced S-box)
        a0 = x0 ^ x4;
        a1 = x1;
        a2 = c2 ^ x1;
        a3 = x3;
        a4 = x4 ^ x3;

        t0 = (~a0) & a1;
        t1 = (~a1) & a2;
        t2 = (~a2) & a3;
        t3 = (~a3) & a4;
        t4 = (~a4) & a0;

        b0 = a0 ^ t1;
        b1 = a1 ^ t2;
        b2 = a2 ^ t3;
        b3 = a3 ^ t4;
        b4 = a4 ^ t0;

        m1 = b1 ^ b0;
        m0 = b0 ^ b4;
        m3 = b3 ^ b2;
        m2 = ~b2;
        m4 = b4;

        // Linear diffusion layer p_L
        n0 = m0 ^ {m0[18:0], m0[63:19]} ^ {m0[27:0], m0[63:28]};
        n1 = m1 ^ {m1[60:0], m1[63:61]} ^ {m1[38:0], m1[63:39]};
        n2 = m2 ^ {m2[0],    m2[63:1]}  ^ {m2[5:0],  m2[63:6]};
        n3 = m3 ^ {m3[9:0],  m3[63:10]} ^ {m3[16:0], m3[63:17]};
        n4 = m4 ^ {m4[6:0],  m4[63:7]}  ^ {m4[40:0], m4[63:41]};
    end

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            state   <= ST_IDLE;
            rnd_idx <= 4'd0;
            x0      <= 64'd0;
            x1      <= 64'd0;
            x2      <= 64'd0;
            x3      <= 64'd0;
            x4      <= 64'd0;
            key_lat <= 128'd0;
            ad_lat  <= 64'd0;
            pt_lat  <= 128'd0;
            ct_o    <= 128'd0;
            tag_o   <= 64'd0;
            done_o  <= 1'b0;
        end else begin
            done_o <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (hash_init_i) begin
                        x0      <= IV_ASCON_HASH;
                        x1      <= 64'd0;
                        x2      <= 64'd0;
                        x3      <= 64'd0;
                        x4      <= 64'd0;
                        rnd_idx <= 4'd0;
                        state   <= ST_HASH_PERM;
                    end else if (hash_absorb_i) begin
                        x0      <= x0 ^ hash_din_i;
                        rnd_idx <= 4'd0;
                        state   <= ST_HASH_PERM;
                    end else if (hash_squeeze_i) begin
                        rnd_idx <= 4'd0;
                        state   <= ST_HASH_PERM;
                    end else if (aead_start_i) begin
                        key_lat <= key_i;
                        ad_lat  <= ad_i;
                        pt_lat  <= pt_i;
                        x0      <= IV_ASCON_128A;
                        x1      <= key_i[127:64];
                        x2      <= key_i[63:0];
                        x3      <= nonce_i[127:64];
                        x4      <= nonce_i[63:0];
                        rnd_idx <= 4'd0;
                        state   <= ST_AEAD_INIT;
                    end
                end

                ST_HASH_PERM: begin
                    x0 <= n0;
                    x1 <= n1;
                    x2 <= n2;
                    x3 <= n3;
                    x4 <= n4;
                    if (rnd_idx == 4'd11) begin
                        state  <= ST_IDLE;
                        done_o <= 1'b1;
                    end else begin
                        rnd_idx <= rnd_idx + 4'd1;
                    end
                end

                ST_AEAD_INIT: begin
                    if (rnd_idx == 4'd11) begin
                        // Complete init key XOR, then absorb 64-bit AD + 0x80 padding into x0, x1
                        x0      <= n0 ^ ad_lat;
                        x1      <= n1 ^ 64'h8000_0000_0000_0000;
                        x2      <= n2;
                        x3      <= n3 ^ key_lat[127:64];
                        x4      <= n4 ^ key_lat[63:0];
                        rnd_idx <= 4'd4; // 8 rounds (p^8) for Ascon-128a
                        state   <= ST_AEAD_AD;
                    end else begin
                        x0      <= n0;
                        x1      <= n1;
                        x2      <= n2;
                        x3      <= n3;
                        x4      <= n4;
                        rnd_idx <= rnd_idx + 4'd1;
                    end
                end

                ST_AEAD_AD: begin
                    if (rnd_idx == 4'd11) begin
                        // Domain separation bit (x4 ^= 1) and encrypt 128-bit plaintext block
                        ct_o    <= {n0 ^ pt_lat[127:64], n1 ^ pt_lat[63:0]};
                        x0      <= n0 ^ pt_lat[127:64];
                        x1      <= n1 ^ pt_lat[63:0];
                        x2      <= n2;
                        x3      <= n3;
                        x4      <= n4 ^ 64'd1;
                        rnd_idx <= 4'd4; // p^8 after full 128-bit plaintext block
                        state   <= ST_AEAD_PT;
                    end else begin
                        x0      <= n0;
                        x1      <= n1;
                        x2      <= n2;
                        x3      <= n3;
                        x4      <= n4;
                        rnd_idx <= rnd_idx + 4'd1;
                    end
                end

                ST_AEAD_PT: begin
                    if (rnd_idx == 4'd11) begin
                        // Final empty padded block (0x80...) and finalization key XOR into x2, x3
                        x0      <= n0 ^ 64'h8000_0000_0000_0000;
                        x1      <= n1;
                        x2      <= n2 ^ key_lat[127:64];
                        x3      <= n3 ^ key_lat[63:0];
                        x4      <= n4;
                        rnd_idx <= 4'd0; // p^12 finalization
                        state   <= ST_AEAD_FINAL;
                    end else begin
                        x0      <= n0;
                        x1      <= n1;
                        x2      <= n2;
                        x3      <= n3;
                        x4      <= n4;
                        rnd_idx <= rnd_idx + 4'd1;
                    end
                end

                ST_AEAD_FINAL: begin
                    x0 <= n0;
                    x1 <= n1;
                    x2 <= n2;
                    x3 <= n3;
                    x4 <= n4;
                    if (rnd_idx == 4'd11) begin
                        tag_o  <= n3 ^ key_lat[127:64];
                        state  <= ST_IDLE;
                        done_o <= 1'b1;
                    end else begin
                        rnd_idx <= rnd_idx + 4'd1;
                    end
                end

                default: begin
                    state <= ST_IDLE;
                end
            endcase
        end
    end

    assign hash_dout_o = x0;
    assign busy_o      = (state != ST_IDLE);

endmodule

`default_nettype wire

`endif
