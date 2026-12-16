// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: BLE 5.1 advertising transmitter MAC supporting LE 1M, Coded S=2/S=8 FEC,
//              hardware CRC-24, channel whitening, and Constant Tone Extension (CTE) handoff.

`ifndef __NEELSHIN_BLE_MAC__
`define __NEELSHIN_BLE_MAC__

`include "constants.sv"

`default_nettype none

module neelshin_ble_mac (
    input  logic         clk_i,
    input  logic         rst_n_i,

    // Packet trigger and configuration
    input  logic         tx_start_i,
    input  logic [5:0]   ble_ch_i,
    input  logic [1:0]   phy_mode_i,
    input  logic         cte_en_i,

    // Authenticated telemetry payload fields
    input  logic [47:0]  adv_addr_i,
    input  logic [23:0]  nonce_cnt_i,
    input  logic [127:0] ct_i,
    input  logic [63:0]  tag_i,

    // Handshake with GFSK/CTE modulator
    input  logic         sym_req_i,
    input  logic         cte_done_i,
    output logic         tx_mod_en_o,
    output logic         sym_bit_o,
    output logic         cte_start_o,

    output logic         tx_busy_o,
    output logic         tx_done_o
);

    // 39-byte ADV_NONCONN_IND PDU: 2B Header + 6B AdvA + 31B AdvData = 312 bits
    // AdvData: Len(0x1E), Type(0xFF), CoID("NS"=0x4E,0x53), Nonce(3B), CT(16B), Tag(8B)
    logic [7:0] pdu_byte;
    logic [5:0] byte_idx;
    logic [2:0] bit_in_byte;

    always_comb begin
        case (byte_idx)
            6'd0:    pdu_byte = 8'h02;                // ADV_NONCONN_IND, TxAdd=0
            6'd1:    pdu_byte = 8'd37;                // Payload length = 37 bytes
            6'd2:    pdu_byte = adv_addr_i[7:0];
            6'd3:    pdu_byte = adv_addr_i[15:8];
            6'd4:    pdu_byte = adv_addr_i[23:16];
            6'd5:    pdu_byte = adv_addr_i[31:24];
            6'd6:    pdu_byte = adv_addr_i[39:32];
            6'd7:    pdu_byte = adv_addr_i[47:40];
            6'd8:    pdu_byte = 8'd30;                // AD element length = 30
            6'd9:    pdu_byte = 8'hFF;                // Manufacturer Specific Data
            6'd10:   pdu_byte = 8'h4E;                // 'N'
            6'd11:   pdu_byte = 8'h53;                // 'S'
            6'd12:   pdu_byte = nonce_cnt_i[7:0];
            6'd13:   pdu_byte = nonce_cnt_i[15:8];
            6'd14:   pdu_byte = nonce_cnt_i[23:16];
            6'd15:   pdu_byte = ct_i[7:0];
            6'd16:   pdu_byte = ct_i[15:8];
            6'd17:   pdu_byte = ct_i[23:16];
            6'd18:   pdu_byte = ct_i[31:24];
            6'd19:   pdu_byte = ct_i[39:32];
            6'd20:   pdu_byte = ct_i[47:40];
            6'd21:   pdu_byte = ct_i[55:48];
            6'd22:   pdu_byte = ct_i[63:56];
            6'd23:   pdu_byte = ct_i[71:64];
            6'd24:   pdu_byte = ct_i[79:72];
            6'd25:   pdu_byte = ct_i[87:80];
            6'd26:   pdu_byte = ct_i[95:88];
            6'd27:   pdu_byte = ct_i[103:96];
            6'd28:   pdu_byte = ct_i[111:104];
            6'd29:   pdu_byte = ct_i[119:112];
            6'd30:   pdu_byte = ct_i[127:120];
            6'd31:   pdu_byte = tag_i[7:0];
            6'd32:   pdu_byte = tag_i[15:8];
            6'd33:   pdu_byte = tag_i[23:16];
            6'd34:   pdu_byte = tag_i[31:24];
            6'd35:   pdu_byte = tag_i[39:32];
            6'd36:   pdu_byte = tag_i[47:40];
            6'd37:   pdu_byte = tag_i[55:48];
            6'd38:   pdu_byte = tag_i[63:56];
            default: pdu_byte = 8'h00;
        endcase
    end

    typedef enum logic [2:0] {
        MAC_IDLE     = 3'd0,
        MAC_PREAMBLE = 3'd1,
        MAC_AA       = 3'd2,
        MAC_PDU      = 3'd3,
        MAC_CRC      = 3'd4,
        MAC_TERM     = 3'd5,
        MAC_CTE_WAIT = 3'd6
    } mac_state_t;

    mac_state_t  state;
    logic [1:0]  phy_lat;
    logic        cte_lat;
    logic [6:0]  bit_idx;
    logic [23:0] crc_reg;
    logic [6:0]  whit_reg;
    logic [2:0]  fec_reg;

    // Symbol expansion sub-counter for Coded PHY (S=2 -> 2 syms/bit, S=8 -> 8 syms/bit)
    logic [2:0]  sub_sym_cnt;
    logic [2:0]  sub_sym_max;
    logic        coded_mode;

    assign coded_mode  = (phy_lat != `PHY_MODE_1M);
    assign sub_sym_max = (phy_lat == `PHY_MODE_CODED_S8) ? 3'd7 :
                         (phy_lat == `PHY_MODE_CODED_S2) ? 3'd1 : 3'd0;

    // Access Address bit selection (LSB-first)
    localparam logic [31:0] AA_VAL = `BLE_ADV_ACCESS_ADDR;
    localparam logic [7:0]  PRE_1M = 8'hAA;
    localparam logic [7:0]  PRE_CD = 8'h3C;

    logic raw_bit;
    logic whit_bit;
    logic fec_a0;
    logic fec_a1;
    logic fec_sel_bit;
    logic coded_sym;

    always_comb begin
        case (state)
            MAC_PREAMBLE: raw_bit = coded_mode ? PRE_CD[bit_idx[2:0]] : PRE_1M[bit_idx[2:0]];
            MAC_AA:       raw_bit = AA_VAL[bit_idx[4:0]];
            MAC_PDU:      raw_bit = pdu_byte[bit_in_byte];
            MAC_CRC:      raw_bit = crc_reg[23];
            default:      raw_bit = 1'b0; // TERM bits are 0
        endcase

        // Whitening applies only to PDU and CRC fields per BLE Core Spec
        if ((state == MAC_PDU) || (state == MAC_CRC)) begin
            whit_bit = raw_bit ^ whit_reg[6];
        end else begin
            whit_bit = raw_bit;
        end

        // BLE Convolutional FEC (K=4): G0=1111, G1=1101
        fec_a0 = whit_bit ^ fec_reg[0] ^ fec_reg[1] ^ fec_reg[2];
        fec_a1 = whit_bit ^ fec_reg[1] ^ fec_reg[2];

        // Select FEC bit and optional S=8 pattern mapper (0 -> 0011, 1 -> 1100)
        fec_sel_bit = 1'b0;
        if (phy_lat == `PHY_MODE_CODED_S8) begin
            fec_sel_bit = sub_sym_cnt[2] ? fec_a1 : fec_a0;
            coded_sym   = fec_sel_bit ? (~sub_sym_cnt[1]) : sub_sym_cnt[1];
        end else begin
            coded_sym   = sub_sym_cnt[0] ? fec_a1 : fec_a0;
        end

        // Final over-the-air symbol (preamble is never FEC-encoded)
        if (state == MAC_PREAMBLE) begin
            sym_bit_o = raw_bit;
        end else if (coded_mode) begin
            sym_bit_o = coded_sym;
        end else begin
            sym_bit_o = whit_bit;
        end
    end

    // Next-state helper for BLE CRC-24 (x^24 + x^10 + x^9 + x^6 + x^4 + x^3 + x + 1)
    logic        crc_fb;
    logic [23:0] crc_next;
    assign crc_fb   = raw_bit ^ crc_reg[23];
    assign crc_next = {crc_reg[22:0], 1'b0} ^ (crc_fb ? 24'h00065B : 24'h000000);

    // Next-state helper for 7-bit BLE Whitening LFSR (x^7 + x^4 + 1)
    logic [6:0] whit_next;
    assign whit_next = {whit_reg[5:4], (whit_reg[3] ^ whit_reg[6]), whit_reg[2:0], whit_reg[6]};

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i) begin
            state       <= MAC_IDLE;
            phy_lat     <= `PHY_MODE_1M;
            cte_lat     <= 1'b0;
            bit_idx     <= 7'd0;
            byte_idx    <= 6'd0;
            bit_in_byte <= 3'd0;
            crc_reg     <= `BLE_CRC_INIT_ADV;
            whit_reg    <= 7'h7F;
            fec_reg     <= 3'd0;
            sub_sym_cnt <= 3'd0;
            cte_start_o <= 1'b0;
            tx_done_o   <= 1'b0;
        end else begin
            cte_start_o <= 1'b0;
            tx_done_o   <= 1'b0;

            case (state)
                MAC_IDLE: begin
                    if (tx_start_i) begin
                        phy_lat     <= phy_mode_i;
                        cte_lat     <= cte_en_i;
                        bit_idx     <= 7'd0;
                        byte_idx    <= 6'd0;
                        bit_in_byte <= 3'd0;
                        crc_reg     <= `BLE_CRC_INIT_ADV;
                        whit_reg    <= {1'b1, ble_ch_i};
                        fec_reg     <= 3'd0;
                        sub_sym_cnt <= 3'd0;
                        state       <= MAC_PREAMBLE;
                    end
                end

                MAC_PREAMBLE: begin
                    if (sym_req_i) begin
                        if ((coded_mode && (bit_idx == 7'd79)) || (!coded_mode && (bit_idx == 7'd7))) begin
                            bit_idx     <= 7'd0;
                            sub_sym_cnt <= 3'd0;
                            state       <= MAC_AA;
                        end else begin
                            bit_idx <= bit_idx + 7'd1;
                        end
                    end
                end

                MAC_AA: begin
                    if (sym_req_i) begin
                        if (sub_sym_cnt == sub_sym_max) begin
                            sub_sym_cnt <= 3'd0;
                            fec_reg     <= {fec_reg[1:0], whit_bit};
                            if (bit_idx == 7'd31) begin
                                bit_idx     <= 7'd0;
                                byte_idx    <= 6'd0;
                                bit_in_byte <= 3'd0;
                                state       <= MAC_PDU;
                            end else begin
                                bit_idx <= bit_idx + 7'd1;
                            end
                        end else begin
                            sub_sym_cnt <= sub_sym_cnt + 3'd1;
                        end
                    end
                end

                MAC_PDU: begin
                    if (sym_req_i) begin
                        if (sub_sym_cnt == sub_sym_max) begin
                            sub_sym_cnt <= 3'd0;
                            crc_reg     <= crc_next;
                            whit_reg    <= whit_next;
                            fec_reg     <= {fec_reg[1:0], whit_bit};
                            if ((byte_idx == 6'd38) && (bit_in_byte == 3'd7)) begin
                                bit_idx <= 7'd0;
                                state   <= MAC_CRC;
                            end else if (bit_in_byte == 3'd7) begin
                                bit_in_byte <= 3'd0;
                                byte_idx    <= byte_idx + 6'd1;
                            end else begin
                                bit_in_byte <= bit_in_byte + 3'd1;
                            end
                        end else begin
                            sub_sym_cnt <= sub_sym_cnt + 3'd1;
                        end
                    end
                end

                MAC_CRC: begin
                    if (sym_req_i) begin
                        if (sub_sym_cnt == sub_sym_max) begin
                            sub_sym_cnt <= 3'd0;
                            crc_reg     <= {crc_reg[22:0], 1'b0};
                            whit_reg    <= whit_next;
                            fec_reg     <= {fec_reg[1:0], whit_bit};
                            if (bit_idx == 7'd23) begin
                                bit_idx <= 7'd0;
                                if (coded_mode) begin
                                    state <= MAC_TERM;
                                end else if (cte_lat) begin
                                    cte_start_o <= 1'b1;
                                    state       <= MAC_CTE_WAIT;
                                end else begin
                                    tx_done_o <= 1'b1;
                                    state     <= MAC_IDLE;
                                end
                            end else begin
                                bit_idx <= bit_idx + 7'd1;
                            end
                        end else begin
                            sub_sym_cnt <= sub_sym_cnt + 3'd1;
                        end
                    end
                end

                MAC_TERM: begin
                    if (sym_req_i) begin
                        if (sub_sym_cnt == sub_sym_max) begin
                            sub_sym_cnt <= 3'd0;
                            fec_reg     <= {fec_reg[1:0], 1'b0};
                            if (bit_idx == 7'd2) begin
                                if (cte_lat) begin
                                    cte_start_o <= 1'b1;
                                    state       <= MAC_CTE_WAIT;
                                end else begin
                                    tx_done_o <= 1'b1;
                                    state     <= MAC_IDLE;
                                end
                            end else begin
                                bit_idx <= bit_idx + 7'd1;
                            end
                        end else begin
                            sub_sym_cnt <= sub_sym_cnt + 3'd1;
                        end
                    end
                end

                MAC_CTE_WAIT: begin
                    if (cte_done_i) begin
                        tx_done_o <= 1'b1;
                        state     <= MAC_IDLE;
                    end
                end

                default: begin
                    state <= MAC_IDLE;
                end
            endcase
        end
    end

    assign tx_mod_en_o = (state != MAC_IDLE) && (state != MAC_CTE_WAIT);
    assign tx_busy_o   = (state != MAC_IDLE);

endmodule

`default_nettype wire

`endif
