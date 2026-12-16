# NEELSHIN V1 Pinout

Padframe layout: 8 pads per side, 32 bondpads total, bonded 1-to-1 to QFN-32 (`OP_QFN32_A4_FIT`).

Order convention matching `flow/librelane/config.yaml`:
- `PAD_WEST` and `PAD_EAST`: bottom to top
- `PAD_NORTH` and `PAD_SOUTH`: left to right

## Pad Count Summary

| Category | Count | Top-Level Port |
| --- | --- | --- |
| Reference clock (`16 MHz`) | 1 | `clk_PAD` |
| Active-low reset | 1 | `rst_n_PAD` |
| I/O supply (`3.3 V`) and ground | 2 | `IOVDD`, `IOVSS` |
| Digital core supply (`1.2 V`) and ground | 2 | `VDD`, `VSS` |
| Digital inputs | 5 | `input_PAD[4:0]` |
| Digital outputs | 9 | `output_PAD[8:0]` |
| Digital bidirectional | 4 | `bidir_PAD[3:0]` |
| Analog and 2.4 GHz RF pads | 8 | `analog_PAD[7:0]` |
| **Total** | **32** | |

## West Side (bottom to top, QFN pins 8 down to 1)

| # | QFN Pin | Top-Level Port | Signal Name | Type | Role |
| --- | --- | --- | --- | --- | --- |
| 1 | 8 | `input_PAD[1]` | `SPI_SCLK` | Digital in | SPI serial clock (Mode 0, up to 4 MHz) |
| 2 | 7 | `VSS` | `VSS` | Power | Digital core ground |
| 3 | 6 | `VDD` | `VDD` | Power | Digital core supply (1.2 V) |
| 4 | 5 | `IOVSS` | `IOVSS` | Power | I/O ring ground |
| 5 | 4 | `IOVDD` | `IOVDD` | Power | I/O ring supply (3.3 V) |
| 6 | 3 | `input_PAD[0]` | `CLK_AON` | Digital in | Always-on 32.768 kHz wake-up clock |
| 7 | 2 | `rst_n_PAD` | `RST_N` | Digital in | Global active-low reset |
| 8 | 1 | `clk_PAD` | `CLK_REF` | Digital in | 16 MHz reference clock for ADPLL and digital core |

## South Side (left to right, QFN pins 9 to 16)

| # | QFN Pin | Top-Level Port | Signal Name | Type | Role |
| --- | --- | --- | --- | --- | --- |
| 1 | 9 | `input_PAD[2]` | `SPI_CS_N` | Digital in | SPI chip select (active low) |
| 2 | 10 | `input_PAD[3]` | `SPI_MOSI` | Digital in | SPI data input |
| 3 | 11 | `output_PAD[0]` | `SPI_MISO` | Digital out | SPI data output |
| 4 | 12 | `input_PAD[4]` | `EXT_TAMPER_N` | Digital in | External mechanical/case tamper input (active low) |
| 5 | 13 | `output_PAD[1]` | `IRQ_ALARM` | Digital out | Active-high tamper or temperature excursion interrupt |
| 6 | 14 | `output_PAD[2]` | `PLL_LOCK` | Digital out | ADPLL lock status indicator |
| 7 | 15 | `output_PAD[3]` | `TX_ACTIVE` | Digital out | High while 2.4 GHz PA is transmitting |
| 8 | 16 | `output_PAD[4]` | `DBG_CLK_DIV` | Digital out | Divided DCO or ROSC clock for lab bring-up |

## East Side (bottom to top, QFN pins 17 to 24, RF and Analog Domain)

| # | QFN Pin | Top-Level Port | Signal Name | Pad Path | Role |
| --- | --- | --- | --- | --- | --- |
| 1 | 17 | `analog_PAD[0]` | `VSSA_RF` | `padbare` | Isolated analog and RF ground return |
| 2 | 18 | `analog_PAD[1]` | `VDDA_1V8` | `padbare` | Analog/RF external supply (1.5 V to 1.8 V) to on-chip LDO |
| 3 | 19 | `analog_PAD[2]` | `VREG_CAP` | `padbare` | Internal 1.2 V LDO output and off-chip decoupling cap (AC GND) |
| 4 | 20 | `analog_PAD[3]` | `RF_OUT_P` | `padbare` | 2.4 GHz differential RF transmitter output (+) |
| 5 | 21 | `analog_PAD[4]` | `RF_OUT_N` | `padbare` | 2.4 GHz differential RF transmitter output (-) |
| 6 | 22 | `analog_PAD[5]` | `VSSA_SHIELD` | `padbare` | Dedicated RF ground shield (forms G-S-S-G launch on pins 19 to 22) |
| 7 | 23 | `analog_PAD[6]` | `VREF_TEST` | `padres` | Bandgap reference monitor and external bias override |
| 8 | 24 | `analog_PAD[7]` | `SENS_AIN` | `padres` | External analog sensor voltage input (ESD resistor protected) |

## North Side (left to right, QFN pins 32 down to 25)

| # | QFN Pin | Top-Level Port | Signal Name | Type | Role |
| --- | --- | --- | --- | --- | --- |
| 1 | 32 | `output_PAD[5]` | `ANT_SW[0]` | Digital out | BLE 5.1 AoD antenna switch control bit 0 |
| 2 | 31 | `output_PAD[6]` | `ANT_SW[1]` | Digital out | BLE 5.1 AoD antenna switch control bit 1 |
| 3 | 30 | `output_PAD[7]` | `ANT_SW[2]` | Digital out | BLE 5.1 AoD antenna switch control bit 2 |
| 4 | 29 | `output_PAD[8]` | `ANT_SW[3]` | Digital out | BLE 5.1 AoD antenna switch control bit 3 |
| 5 | 28 | `bidir_PAD[0]` | `DBG_IO[0]` | Digital bidir | Debug / BIST bus bit 0 |
| 6 | 27 | `bidir_PAD[1]` | `DBG_IO[1]` | Digital bidir | Debug / BIST bus bit 1 |
| 7 | 26 | `bidir_PAD[2]` | `DBG_IO[2]` | Digital bidir | Debug / BIST bus bit 2 |
| 8 | 25 | `bidir_PAD[3]` | `DBG_IO[3]` | Digital bidir | Debug / BIST bus bit 3 / CTE strobe |
