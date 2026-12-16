# NEELSHIN V1 Floorplan

Die dimensions: `1600 um x 1600 um` (`DIE_AREA: [0, 0, 1600, 1600]`).
Core dimensions: `870 um x 870 um` (`CORE_AREA: [365, 365, 1235, 1235]`).

## Domain Partitioning

The core is split into a quiet East analog/RF half and a West digital/SRAM half separated by a substrate guard channel to minimize digital switching noise coupling into the 2.4 GHz LC-DCO.

                    NORTH: ANT_SW[3:0] (L) | DBG_IO[3:0] (R)
             +--------------------------------------------------+
             |  [NEELSHIN LOGO]               [SIGN-OFF MARK]   |
             |   +------------------------------------------+   |
      WEST:  |   |                 |                        |   | EAST:
      CLK    |   |                 |   neelshin_rf_tx       |   | SENS_AIN
      RST_N  |   |  neelshin_dig   |   (380 x 400 um)       |   | VREF_TEST
      AON    |   |  (410 x 560 um) |   TopMetal2 Inductor   |   | VSSA_SHLD
      IOVDD  |   |                 |   + DCO + PA           |   | RF_OUT_N
      IOVSS  |   |                 |   (RF no-fill halo)    |   | RF_OUT_P
      VDD    |   +-----------------+------------------------+   | VREG_CAP
      VSS    |   | RM_IHPSG13_1P_  |   neelshin_ams         |   | VDDA_1V8
      SCLK   |   | 64x16_c2 (PUF)  |   (380 x 260 um)       |   | VSSA_RF
             |   | (240 x 180 um)  |   TDC + BG + LDO + ROSC|   |
             |   +------------------------------------------+   |
             +--------------------------------------------------+
                  SOUTH: SPI + EXT_TAMPER_N + STATUS + DBG_CLK

## Planned Macro Coordinates (Core Origin: 365, 365)

| Instance | Macro | Target Size (W x H um) | Planned Origin (x, y um) | Placement Rationale |
| --- | --- | --- | --- | --- |
| `i_neelshin_dig` | `neelshin_dig_top` | 410 x 560 | `(385, 650)` | Close to West clocks/SPI and North AoD/debug pads |
| `i_sram_puf` | `RM_IHPSG13_1P_64x16_c2` | ~240 x 180 | `(385, 400)` | Directly below `neelshin_dig`, short bus, far from RF inductor |
| `i_rf_tx` | `neelshin_rf_tx_top` | 380 x 400 | `(835, 760)` | Adjacent to East `RF_OUT_P/N` pins 20 and 21, short RF traces |
| `i_ams` | `neelshin_ams_top` | 380 x 260 | `(835, 400)` | Adjacent to East `VDDA_1V8`, `VREG_CAP`, `VSSA_RF` pins 17 to 19 |

## RF Keepout and CMP Fill Rules

- Place explicit no-fill obstruction (`NoMetFiller`, `NoActivFiller`, `NoGatFiller` per SG13G2 DRC deck) over the LC-DCO octagonal inductor and its 50 um halo inside `neelshin_rf_tx_top` so CMP dummy fill does not degrade Q-factor or shift resonance.
- Route `RF_OUT_P` and `RF_OUT_N` symmetrically on `TopMetal2` directly from `i_rf_tx` to `analog_PAD[3:4]` (`padbare`) with `RSZ_DONT_TOUCH_LIST` and custom wide `NDR_rf` rules.
