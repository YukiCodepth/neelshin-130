# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Finalize SoC macro collateral (LEF pin metadata, Liberty .lib, Verilog .vh) for neelshin_rf_tx_top.

import os
import re

TOP = "neelshin_rf_tx_top"
LEF_PATH = f"final/lef/{TOP}.lef"
LIB_PATH = f"final/lib/{TOP}.lib"
VH_PATH  = f"final/vh/{TOP}.vh"

POWER_PINS  = ["VDD_DCO", "VDD_PA"]
GROUND_PINS = ["VSS"]
INPUT_PINS  = [
    "RF_DCO_EN", "RF_PA_EN", "PA_PWR0", "PA_PWR1",
    "PVT0", "PVT1", "PVT2", "PVT3", "PVT4", "PVT5",
    "ACQ0", "ACQ1", "ACQ2", "ACQ3", "ACQ4", "ACQ5",
    "TRK0", "TRK1", "TRK2", "TRK3", "TRK4", "TRK5", "TRK6", "TRK7", "DCO_DITH",
]
OUTPUT_PINS = ["CLK_DIV4", "PA_OUT_P", "PA_OUT_N"]
ANALOG_PINS = ["TANK_P", "TANK_N"]

PIN_META = {}
for p in POWER_PINS:  PIN_META[p] = ("INOUT",  "POWER")
for p in GROUND_PINS: PIN_META[p] = ("INOUT",  "GROUND")
for p in INPUT_PINS:  PIN_META[p] = ("INPUT",  "SIGNAL")
for p in OUTPUT_PINS: PIN_META[p] = ("OUTPUT", "SIGNAL" if p == "CLK_DIV4" else "ANALOG")
for p in ANALOG_PINS: PIN_META[p] = ("INOUT",  "ANALOG")

# --- 1. Annotate DIRECTION and USE on every PIN in final/lef/neelshin_rf_tx_top.lef ---
lef_lines = open(LEF_PATH).read().splitlines()
out_lines = []
cur_pin = None
seen_dir, seen_use = False, False
found_pins = set()

for ln in lef_lines:
    m = re.match(r"^(\s*)PIN\s+(\S+)\s*$", ln)
    if m:
        cur_pin = m.group(2)
        found_pins.add(cur_pin)
        seen_dir, seen_use = False, False
        out_lines.append(ln)
        continue
    if cur_pin:
        if re.match(r"^\s*DIRECTION\s+", ln):
            d, _ = PIN_META[cur_pin]
            out_lines.append(f"    DIRECTION {d} ;")
            seen_dir = True
            continue
        if re.match(r"^\s*USE\s+", ln):
            _, u = PIN_META[cur_pin]
            out_lines.append(f"    USE {u} ;")
            seen_use = True
            continue
        if re.match(r"^\s*PORT\s*$", ln):
            d, u = PIN_META[cur_pin]
            if not seen_dir:
                out_lines.append(f"    DIRECTION {d} ;")
                seen_dir = True
            if not seen_use:
                out_lines.append(f"    USE {u} ;")
                seen_use = True
            out_lines.append(ln)
            continue
        if re.match(rf"^\s*END\s+{re.escape(cur_pin)}\s*$", ln):
            cur_pin = None
    out_lines.append(ln)

assert found_pins == set(PIN_META.keys()), f"LEF pin mismatch: missing={set(PIN_META)-found_pins}, extra={found_pins-set(PIN_META)}"
open(LEF_PATH, "w").write("\n".join(out_lines) + "\n")
print(f"[PASS] Annotated all {len(found_pins)} pins in {LEF_PATH}")

# --- 2. Generate final/vh/neelshin_rf_tx_top.vh ---
os.makedirs(os.path.dirname(VH_PATH), exist_ok=True)
sig_decls = (
    [("input",  p) for p in INPUT_PINS] +
    [("output", p) for p in OUTPUT_PINS] +
    [("inout",  p) for p in ANALOG_PINS]
)
vh = [
    "// SPDX-FileCopyrightText: 2026 Aman Kumar",
    "// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1",
    f"// Blackbox Verilog stub for {TOP} (IHP SG13G2, 33 ports)",
    f"module {TOP} (",
    "`ifdef USE_POWER_PINS",
]
for p in POWER_PINS + GROUND_PINS:
    vh.append(f"    inout {p},")
vh.append("`endif")
for idx, (d, p) in enumerate(sig_decls):
    comma = "," if idx < len(sig_decls) - 1 else ""
    vh.append(f"    {d:6s} {p}{comma}")
vh += [");", "endmodule", ""]
open(VH_PATH, "w").write("\n".join(vh))
print(f"[PASS] Wrote {VH_PATH} (33 ports)")

# --- 3. Generate OpenSTA / LibreLane-compliant final/lib/neelshin_rf_tx_top.lib ---
os.makedirs(os.path.dirname(LIB_PATH), exist_ok=True)
lib = [
    f"library ({TOP}) {{",
    "  technology (cmos);",
    "  delay_model : table_lookup;",
    "  time_unit : \"1ns\";",
    "  voltage_unit : \"1V\";",
    "  current_unit : \"1mA\";",
    "  pulling_resistance_unit : \"1kohm\";",
    "  capacitive_load_unit (1, pf);",
    "  nom_process : 1.0;",
    "  nom_voltage : 1.2;",
    "  nom_temperature : 25.0;",
    "  operating_conditions (tt_1p2V_25C) {",
    "    process : 1.0;",
    "    voltage : 1.2;",
    "    temperature : 25.0;",
    "  }",
    "  default_operating_conditions : tt_1p2V_25C;",
    "  input_threshold_pct_fall : 50.0;",
    "  input_threshold_pct_rise : 50.0;",
    "  output_threshold_pct_fall : 50.0;",
    "  output_threshold_pct_rise : 50.0;",
    "  slew_lower_threshold_pct_fall : 20.0;",
    "  slew_lower_threshold_pct_rise : 20.0;",
    "  slew_upper_threshold_pct_fall : 80.0;",
    "  slew_upper_threshold_pct_rise : 80.0;",
    "",
    f"  cell ({TOP}) {{",
    "    dont_touch : true;",
    "    dont_use : true;",
    "    is_macro_cell : true;",
    "    area : 628015.795;",
    "    pg_pin (VDD_DCO) { pg_type : primary_power; voltage_name : VDD_DCO; }",
    "    pg_pin (VDD_PA)  { pg_type : primary_power; voltage_name : VDD_PA; }",
    "    pg_pin (VSS)     { pg_type : primary_ground; voltage_name : VSS; }",
]
for p in INPUT_PINS:
    pwr = "VDD_PA" if p in ("RF_PA_EN", "PA_PWR0", "PA_PWR1") else "VDD_DCO"
    lib.append(f"    pin ({p}) {{ direction : input; capacitance : 0.02; related_power_pin : {pwr}; related_ground_pin : VSS; }}")
lib.append("    pin (CLK_DIV4) { direction : output; max_capacitance : 0.25; related_power_pin : VDD_DCO; related_ground_pin : VSS; }")
for p in ("PA_OUT_P", "PA_OUT_N"):
    lib.append(f"    pin ({p}) {{ direction : output; max_capacitance : 2.0; related_power_pin : VDD_PA; related_ground_pin : VSS; }}")
for p in ANALOG_PINS:
    lib.append(f"    pin ({p}) {{ direction : inout; capacitance : 0.05; related_power_pin : VDD_DCO; related_ground_pin : VSS; }}")
lib += ["  }", "}", ""]
open(LIB_PATH, "w").write("\n".join(lib))
print(f"[PASS] Wrote {LIB_PATH} (3 pg_pins + 30 signal/RF pins)")
