# NEELSHIN V1 Specifications

This document is the single source of truth for NEELSHIN V1, a hardware-authenticated BLE 5.1 Direction-Finding and Cold-Chain Tamper Telemetry Transmitter SoC on the IHP SG13G2 130 nm Open-PDK. Any change to die size, pinout, macro ports, or register map must be mirrored here.

Related documents:
- Pinout: [pinout.md](pinout.md)
- Floorplan: [floorplan.md](floorplan.md)

## Overview

| Parameter | Target Value |
| --- | --- |
| Chip name | NEELSHIN V1 (`neelshin_top`) |
| Process / PDK | IHP SG13G2 (130 nm BiCMOS/CMOS Open-PDK) |
| Die area | 1.6 mm x 1.6 mm (2.56 mm2): `DIE_AREA: [0, 0, 1600, 1600]` |
| Core area | 0.87 mm x 0.87 mm: `CORE_AREA: [365, 365, 1235, 1235]` |
| Package | QFN-32 (`OP_QFN32_A4_FIT`), 32 bondpads (8 per side) |
| Digital core supply (`VDD`) | 1.2 V nominal (1.08 V to 1.32 V) |
| I/O ring supply (`IOVDD`) | 3.3 V nominal (3.0 V to 3.6 V) |
| Analog/RF supply (`VDDA_1V8`) | 1.5 V to 1.8 V external input feeding internal 1.2 V low-noise LDO |
| Reference clock (`CLK_REF`) | 16 MHz external XTAL/TCXO input |
| Always-on clock (`CLK_AON`) | 32.768 kHz sleep and wake-up scheduler clock |
| RF frequency band | 2400 MHz to 2483.5 MHz (BLE channels 0 to 39, 2 MHz spacing) |
| Modulation | GFSK (BT = 0.5, deviation +/-250 kHz) and BLE 5.1 CTE (+250 kHz unmodulated) |
| Supported BLE PHYs | LE 1M (1 Mbps), LE Coded S=2 (500 kbps), LE Coded S=8 (125 kbps) |
| Target TX output power | -10 dBm to 0 dBm differential (2-bit programmable PA steps) |
| Temperature range | -40 C to +85 C industrial/cold-chain (signoff corners -40 C to +125 C) |
| Default STA corner | `nom_typ_1p20V_25C` |

## Architecture and Macros

| Macro | Directory / Cell | Domain | Function |
| --- | --- | --- | --- |
| Digital SoC Core | `macros/neelshin_dig` (`neelshin_dig_top`) | Digital 1.2 V | SPI slave and regs, SRAM-PUF controller, Ascon-128a AEAD/Hash, BLE 5.1 1M/Coded/CTE MAC, 4-pin AoD switch controller, ADPLL digital loop filter, AON wake-up and ROSC counter |
| SRAM PUF and Log | `RM_IHPSG13_1P_64x16_c2` | Digital 1.2 V | 1024-bit foundry SRAM read raw at cold boot for PUF root key generation, then reused as 128-byte telemetry/tamper ring buffer |
| RF Transmitter | `macros/neelshin_rf_tx` (`neelshin_rf_tx_top`) | Analog/RF 1.2 V LDO | 2.4 GHz differential LC-DCO (TopMetal2 octagonal spiral inductor, 6-bit coarse, 6-bit acquisition, 8-bit fine + dither cap banks), /2 and /4 prescaler, differential switching PA |
| AMS Support and Sensing | `macros/neelshin_ams` (`neelshin_ams_top`) | Analog 1.2 V / 1.8 V | Delay-line TDC (25 ps to 35 ps step, 5-bit output), Bandgap/PTAT reference, 1.2 V RF/analog LDO, dual-mode ROSC temperature and external `SENS_AIN` frequency converter |

## ADPLL Frequency Plan

- Reference clock `f_ref` = 16.0 MHz (`T_ref` = 62.5 ns).
- Channel frequency `f_ch` = `2402 + 2 * CH` MHz (`CH` in 0..39), giving fractional channel word `FCW = f_ch / f_ref` from `150.125` (2402 MHz) to `155.000` (2480 MHz) in `0.125` steps.
- Modulation deviation `+/-250 kHz` equals `+/-0.015625` in `FCW` units (exact binary fraction `+/- 2^-6`).
- `FCW` fixed-point format: `U8.16` (24-bit unsigned, frequency resolution `16 MHz / 2^16 = 244.14 Hz`).
- DCO tuning word: 6-bit PVT coarse (`dco_pvt[5:0]`), 6-bit acquisition (`dco_acq[5:0]`), 8-bit fine tracking (`dco_trk[7:0]`), plus 1-bit sigma-delta dither (`dco_dith`).
- Bring-up safety: SPI register `REG_DCO_OVR` bypasses the closed-loop filter and directly drives `dco_pvt`, `dco_acq`, `dco_trk`, and PA power bits for open-loop silicon characterization.

## Security and Telemetry Packet Flow

1. Cold boot reads all 64 words (1024 bits) of `RM_IHPSG13_1P_64x16_c2` before any write and absorbs them into Ascon-Hash to derive a 128-bit volatile `root_key` held only in internal registers.
2. An internal 32-bit monotonic packet counter plus chip ID forms a 128-bit unique nonce for each advertisement event.
3. On periodic wake-up (from `CLK_AON`) or immediate tamper/temperature excursion (`EXT_TAMPER_N` low or ROSC count outside `[TEMP_LO, TEMP_HI]`), the FSM packs status, temperature count, external sensor count, tamper flags, and monotonic counter, authenticates and encrypts the payload with Ascon-128a, and transmits an authenticated BLE 5.1 advertising PDU with optional CTE and 4-pin AoD antenna switching.

## SPI Register Map (Mode 0, 16-bit Frames: `[15]=W/R_n, [14:8]=ADDR, [7:0]=DATA`)

| Addr | Name | Access | Reset | Description |
| --- | --- | --- | --- | --- |
| `0x00` | `CHIP_ID` | R | `0xA1` | Fixed silicon ID for NEELSHIN V1 |
| `0x01` | `SYS_CTRL` | R/W | `0x00` | `[0]=TX_EN, [1]=AON_AUTO, [2]=CTE_EN, [4:3]=PHY_MODE (0:1M,1:S2,2:S8), [6:5]=PA_PWR, [7]=SW_RST` |
| `0x02` | `BLE_CH` | R/W | `0x25` | `[5:0]=BLE channel 0..39 (default 37 = 2402 MHz)` |
| `0x03` | `CTE_CFG` | R/W | `0x14` | `[4:0]=CTE length (8 us units, 2..20), [5]=SLOT_2US (0:1us,1:2us), [7:6]=ANT_PAT_LEN` |
| `0x04` | `ADPLL_CTRL` | R/W | `0x03` | `[0]=PLL_EN, [1]=TWO_PT_MOD_EN, [2]=OPEN_LOOP_OVR, [3]=DITH_EN, [7:4]=LF_SHIFT` |
| `0x05` | `ADPLL_KP` | R/W | `0x20` | Proportional loop gain `alpha` |
| `0x06` | `ADPLL_KI` | R/W | `0x04` | Integral loop gain `rho` |
| `0x07` | `DCO_OVR_PVT` | R/W | `0x20` | `[5:0]=Manual coarse PVT bank override` |
| `0x08` | `DCO_OVR_ACQ` | R/W | `0x20` | `[5:0]=Manual acquisition bank override` |
| `0x09` | `DCO_OVR_TRK` | R/W | `0x80` | `[7:0]=Manual fine tracking bank override` |
| `0x0A` | `DCO_K_MOD` | R/W | `0x40` | Normalized fine DCO gain calibration for two-point GFSK/CTE modulation |
| `0x0B` | `AON_PERIOD_L` | R/W | `0x00` | Wake-up interval LSB (in 32.768 kHz / 32 = 1.024 kHz ticks) |
| `0x0C` | `AON_PERIOD_H` | R/W | `0x04` | Wake-up interval MSB |
| `0x0D` | `TEMP_LO` | R/W | `0x20` | Low temperature ROSC count alarm threshold |
| `0x0E` | `TEMP_HI` | R/W | `0xE0` | High temperature ROSC count alarm threshold |
| `0x0F` | `SENS_CFG` | R/W | `0x01` | `[0]=ROSC_EN, [1]=SENS_MUX (0:Temp, 1:EXT_AIN), [3:2]=GATE_WIN` |
| `0x10` | `STATUS` | R | `0x00` | `[0]=PLL_LOCK, [1]=TX_BUSY, [2]=PUF_READY, [3]=TAMPER_LATCH, [4]=TEMP_ALARM, [5]=ASCON_DONE` |
| `0x11` | `TEMP_VAL` | R | `0x00` | Latest 8-bit quantized ROSC temperature/sensor reading |
| `0x12` | `TDC_MON` | R | `0x00` | `[4:0]=Latest TDC sample, [7:5]=ADPLL state` |
| `0x13` | `DBG_MUX` | R/W | `0x00` | Selects signals routed to `DBG_IO[3:0]` and `DBG_CLK_DIV` |
| `0x14` | `TX_TRIG` | W | `0x00` | Write `0x01` to trigger single authenticated BLE packet transmission |
| `0x15` | `TAMPER_CLR` | W | `0x00` | Write `0xA5` to clear latched tamper/alarm flags |
