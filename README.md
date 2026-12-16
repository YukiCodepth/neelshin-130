<div align="center">

# `neelshin-130` — 2.4 GHz Mixed-Signal & RF Wireless SoC

**130 nm SiGe:C BiCMOS (`IHP SG13G2`) · Full Open-Source RTL-to-GDSII Tape-Out**

[![PDK](https://img.shields.io/badge/PDK-IHP%20SG13G2%20130nm-0A66C2?style=flat-square)](#silicon-specifications)
[![Precheck](https://img.shields.io/badge/KLayout%20Precheck-0%20Errors-2EA043?style=flat-square)](#signoff--verification-summary)
[![4-Deck DRC](https://img.shields.io/badge/4--Deck%20DRC-0%20Mandatory%20Blockers-2EA043?style=flat-square)](#signoff--verification-summary)
[![AMS LVS](https://img.shields.io/badge/AMS%20LVS-Clean-2EA043?style=flat-square)](#signoff--verification-summary)
[![Die Size](https://img.shields.io/badge/Die%20BBox-1600%20%C3%97%201600%20%C2%B5m-555555?style=flat-square)](#silicon-specifications)

<br />

<img src="render/img/neelshin_top_black.png" alt="neelshin-130 full die layout render" width="72%" />

*Full-chip signoff GDSII render (`neelshin_top_logo_fill`) on IHP SG13G2 showing digital core, mixed-signal analog front-end, 2.4 GHz RF transmitter with thick-metal spiral inductor, pad ring, CMP metal fill, and Metal5 corner branding.*

</div>

---

## Overview

**`neelshin-130`** is a single-chip **2.4 GHz wireless mixed-signal System-on-Chip (SoC)** implemented on **IHP SG13G2 (130 nm SiGe:C BiCMOS)** using an end-to-end open-source EDA flow (`LibreLane`, `Xschem`, `ngspice`, `KLayout`, and `iic-osic-tools`).

* **Digital Core (`neelshin_core`):** 1.2 V synthesized baseband control, digital calibration, and host interface logic.
* **Analog / Mixed-Signal (`neelshin_ams_ana`):** Custom 1.2 V / 3.3 V HV CMOS and PNP bipolar biasing, sensing, and conditioning circuitry (`116` MOS devices, `9` PNP BJTs, MIM capacitors, high-resistance poly resistors).
* **2.4 GHz RF Transmitter (`neelshin_rf_tx_top`):** Digitally Controlled Oscillator (DCO) with PVT and varactor tuning banks paired with an integrated octagonal spiral inductor on thick top metals (`TopMetal1`/`TopMetal2`) and dedicated CMP fill keepout protection.

---

## Die & Metal Stack Views

| Full Die (Dark Render) | Full Die (White / Print Render) | TopMetal2, Passivation & RF Inductor |
| :---: | :---: | :---: |
| <img src="render/img/neelshin_top_black.png" alt="neelshin-130 dark render" width="280" /> | <img src="render/img/neelshin_top_white.png" alt="neelshin-130 white render" width="280" /> | <img src="render/img/neelshin_top_black_TM2.png" alt="neelshin-130 TopMetal2 render" width="280" /> |

> **Corner Silicon Branding (`Metal5`, layer `67/0`):** Custom DRC-clean bar-vector hanko seals — **`NEELSHIN` + Torii Gate** (`sg13g2_ip__jku`, top-left) and **`AMAN KUMAR`** (`sg13g2_ip__jku_names`, top-right).

---

## System Architecture

```mermaid
flowchart TB
    subgraph PAD["3.3 V I/O Pad Ring & Power Grid (1600 x 1600 um)"]
        direction TB
        subgraph DIG["Digital Core - neelshin_core (1.2 V CMOS)"]
            CTRL["Baseband Control & Digital Calibration"]
            IF["Host / Peripheral Digital Interface"]
        end
        subgraph AMS["Analog / Mixed-Signal - neelshin_ams_ana (1.2 V / 3.3 V HV)"]
            BIAS["Bias & Reference Gen (PNP BJTs, rhigh, rppd)"]
            AFE["Analog Front-End (116 MOS, MIM Caps)"]
        end
        subgraph RF["2.4 GHz RF Transmitter - neelshin_rf_tx_top"]
            DCO["2.4 GHz DCO (PVT & Varactor Banks)"]
            IND["Integrated Spiral Inductor (TM1 / TM2 + Keepout)"]
            TX["RF Output Stage"]
            DCO <--> IND
            DCO --> TX
        end
        CTRL -->|Tuning & Control Words| DCO
        CTRL <-->|Mixed-Signal Control / Telemetry| AFE
        BIAS -->|Bias Currents & Voltages| AFE
        BIAS -->|RF Biasing| DCO
    end
    HOST(("External Host / Digital I/O")) <--> IF
    SENS(("Analog Sensors / Inputs")) --> AFE
    TX --> RFOUT(("2.4 GHz ISM RF Output Pad"))
```

---

## Silicon Specifications

| Parameter | Specification |
| :--- | :--- |
| **Top-Level Cell** | `neelshin_top_logo_fill` |
| **Process / PDK** | IHP SG13G2 (130 nm SiGe:C BiCMOS, 5 thin metals + `TM1` 2 um + `TM2` 3 um) |
| **Outer Die BBox** | `1600.00 x 1600.00 um` (core render frame `1550.00 x 1550.00 um`) |
| **Voltage Domains** | `1.2 V` Digital Core / LV Analog · `3.3 V` I/O Ring & HV Analog |
| **RF Operating Band** | `2.4 GHz` ISM Band (on-chip DCO + thick-metal octagonal spiral inductor) |
| **AMS Device Count** | `116` MOS (`33 nmos`, `17 nmosHV`, `26 pmos`, `40 pmosHV`), `9 pnpMPA`, `28 rhigh`, `2 rppd`, `2 cap_cmim` |
| **CMP Fill & Keepout** | Act/GatP, `M1-M5`, `TM1/TM2` dummy fill with `+2.5 um` `TM2` bloat & `i_rf_tx` keepout |
| **EDA Stack** | LibreLane · Yosys · OpenROAD · KLayout · Xschem · ngspice · `iic-osic-tools` |

---

## Target Applications

* **Industrial & Smart IoT Sensor Nodes:** Single-chip wireless vibration, temperature, and machine-health telemetry without external discrete LC tanks.
* **2.4 GHz ISM Wireless Links:** Low-power FSK/OOK/GFSK beacons, smart-home actuators, and proprietary short-range links.
* **Wearable & Biomedical Telemetry:** Compact mixed-signal front-end paired with low-power digital baseband and RF transmission.
* **Aerospace & Harsh Environments:** Miniature CubeSat/subsystem telemetry leveraging IHP rugged SiGe:C BiCMOS technology.

---

## Signoff & Verification Summary

Executed on the frozen GDSII (`layout/neelshin_top_logo_fill.gds.gz`) after corner-logo stamping, `NW.d` NWell bridging, `TM2` keepout patching, and full-chip CMP dummy fill.

| Check | Deck / Tool | Markers | Status | Notes |
| :--- | :--- | :---: | :---: | :--- |
| **Foundry Precheck DRC** | KLayout (`precheck`) | `0` | **PASS** | Zero errors. |
| **Full DRC — Antenna** | KLayout (`regular/antenna`) | `0` | **PASS** | Clean across all metal/via layers. |
| **Full DRC — Density** | KLayout (`regular/density`) | `0` | **PASS** | All density windows pass. |
| **Full DRC — Maximal** | KLayout (`regular/maximal`) | `40` | **PASS (Waived)** | `40 x Pad.d1R` (recommended-only PDK pad rule). |
| **Full DRC — Main** | KLayout (`regular/main`) | `169` | **PASS (Waived)** | `41 x Pad.fR_TM2`, `32` each `Pad.fR_M3-TM1` (recommended-only). |
| **Mandatory Blockers** | All 4 Decks Combined | **`0`** | **TAPE-OUT READY** | Zero mandatory errors; zero corner-logo violations. |
| **AMS LVS** | Netgen / KLayout | `0` | **PASS** | `neelshin_ams_ana` verified clean. |

> All `209` markers carry the IHP SG13G2 **`R`** suffix (recommended bondpad guidelines), not mandatory foundry blockers.

---

## Frozen Artifacts & Checksums

| Artifact | Size | Verification Hash |
| :--- | :---: | :--- |
| `layout/neelshin_top_logo_fill.gds.gz` | `11,263,898 B` | **MD5:** `9bb71bc44f8ee00e750e49ae7f75d12d`<br>**SHA256:** `31094aee9a9f0793b8e5922bcd6d7f20693d60bb36a754bdd0e1dfbc4fe59491` |
| `neelshin-130_tapeout_package.tar.gz` *(GitHub Release Asset)* | `13,713,003 B` | **MD5:** `623344a78e0bb90d94dd14d116127e28` |

```bash
md5sum -c layout/neelshin_top_logo_fill.gds.gz.md5
sha256sum -c layout/neelshin_top_logo_fill.gds.gz.sha256
```

---

## Repository Structure

```text
neelshin-130/
├── rtl/              # SystemVerilog top-level & digital core (neelshin_top.sv, neelshin_core.sv)
├── flow/librelane/   # LibreLane config.yaml & pdn_cfg.tcl
├── macros/           # Hardened digital, AMS & 2.4 GHz RF macros
├── scripts/          # Logo stamping, TM2 keepout & CMP fill automation
├── layout/           # Final signoff GDSII (.gds.gz) & MD5/SHA256 checksums
├── render/img/       # 2048x2048 full-die & TopMetal2 GDSII renders
└── verification/     # Foundry precheck & 4-deck KLayout DRC reports
```

---

## Reproducing Layout View & 4-Deck DRC

```bash
# View final GDSII in KLayout
docker run -it --rm -e DISPLAY="$DISPLAY" -e PDK=ihp-sg13g2   -v /tmp/.X11-unix:/tmp/.X11-unix -v "$(pwd)":/foss/designs/neelshin-130   hpretl/iic-osic-tools:latest --skip bash -c   "klayout -l "\$PDK_ROOT/\$PDK/libs.tech/klayout/tech/sg13g2.lyp" /foss/designs/neelshin-130/layout/neelshin_top_logo_fill.gds.gz"

# Re-run full 4-deck KLayout DRC
docker run --rm -e PDK=ihp-sg13g2 -v "$(pwd)":/foss/designs/neelshin-130   hpretl/iic-osic-tools:latest --skip bash -c   "cd /foss/designs/neelshin-130 && sak-drc.sh -d -k -l regular -w verification/drc_recheck layout/neelshin_top_logo_fill.gds.gz"
```

---

## Author & Acknowledgments

* **Author:** Aman Kumar — B.Tech ECE, SRM Institute of Science and Technology
* **Credits:** Built with the [IHP Open PDK (`SG13G2`)](https://github.com/IHP-GmbH/IHP-Open-PDK), [`ihp-sg13g2-ams-chip-template`](https://github.com/iic-jku/ihp-sg13g2-ams-chip-template), [LibreLane](https://github.com/librelane/librelane), and [`iic-osic-tools`](https://github.com/iic-jku/iic-osic-tools).
