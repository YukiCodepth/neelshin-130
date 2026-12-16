// SPDX-FileCopyrightText: 2026 Aman Kumar
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
// Description: Shared compile-time constants for NEELSHIN V1 digital core.

`ifndef __NEELSHIN_CONSTANTS__
`define __NEELSHIN_CONSTANTS__

// Fixed silicon identifier (NEELSHIN V1)
`define NEELSHIN_CHIP_ID        8'hA1

// SPI Register Addresses (7-bit)
`define REG_CHIP_ID             7'h00
`define REG_SYS_CTRL            7'h01
`define REG_BLE_CH              7'h02
`define REG_CTE_CFG             7'h03
`define REG_ADPLL_CTRL          7'h04
`define REG_ADPLL_KP            7'h05
`define REG_ADPLL_KI            7'h06
`define REG_DCO_OVR_PVT         7'h07
`define REG_DCO_OVR_ACQ         7'h08
`define REG_DCO_OVR_TRK         7'h09
`define REG_DCO_K_MOD           7'h0A
`define REG_AON_PERIOD_L        7'h0B
`define REG_AON_PERIOD_H        7'h0C
`define REG_TEMP_LO             7'h0D
`define REG_TEMP_HI             7'h0E
`define REG_SENS_CFG            7'h0F
`define REG_STATUS              7'h10
`define REG_TEMP_VAL            7'h11
`define REG_TDC_MON             7'h12
`define REG_DBG_MUX             7'h13
`define REG_TX_TRIG             7'h14
`define REG_TAMPER_CLR          7'h15

// ADPLL Frequency Plan (f_ref = 16 MHz, prescaler = /4, format U8.16)
// RF Ch 0 (2402 MHz): f_cnt = 600.5 MHz -> FCW_cnt = 600.5 / 16 = 37.53125 = 24'h25_8800
// 2 MHz channel step: df_cnt = 0.5 MHz  -> dFCW    = 0.5   / 16 =  0.03125 = 24'h00_0800
`define FCW_CNT_BASE_2402       24'h25_8800
`define FCW_CNT_STEP_2MHZ       24'h00_0800

// ADPLL FSM States
`define ADPLL_ST_IDLE           3'd0
`define ADPLL_ST_PVT_CAL        3'd1
`define ADPLL_ST_ACQ_CAL        3'd2
`define ADPLL_ST_TRACK          3'd3
`define ADPLL_ST_LOCKED         3'd4

// BLE Core Constants
`define BLE_ADV_ACCESS_ADDR     32'h8E89BED6
`define BLE_CRC_INIT_ADV        24'h555555

// BLE PHY Modes (SYS_CTRL[4:3])
`define PHY_MODE_1M             2'd0
`define PHY_MODE_CODED_S2       2'd1
`define PHY_MODE_CODED_S8       2'd2

`endif
