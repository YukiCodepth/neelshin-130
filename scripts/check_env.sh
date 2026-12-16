#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
set -u

PASS=0; WARN=0; FAIL=0
ok()   { printf "[PASS] %-28s : %s\n" "$1" "$2"; PASS=$((PASS+1)); }
warn() { printf "[WARN] %-28s : %s\n" "$1" "$2"; WARN=$((WARN+1)); }
fail() { printf "[FAIL] %-28s : %s\n" "$1" "$2"; FAIL=$((FAIL+1)); }

echo "============================================================"
echo "  NEELSHIN V1 — Phase 0 Environment & PDK Signoff Check"
echo "============================================================"

# 1. Host / Container Resources
echo "--- System Resources ---"
printf "Host/Kernel : %s\n" "$(uname -srm)"
printf "CPU Cores   : %s\n" "$(nproc 2>/dev/null || echo unknown)"
printf "Memory      : %s\n" "$(free -h 2>/dev/null | awk '/Mem:/ {print $2 " total, " $7 " avail"}')"
printf "Disk Free   : %s\n" "$(df -h . | awk 'NR==2 {print $4 " free on " $6}')"

# 2. PDK Environment
echo ""
echo "--- PDK & Library Verification ---"
PDK_NAME="${PDK:-ihp-sg13g2}"
PDK_DIR="${PDK_ROOT:-/foss/pdks}/${PDK_NAME}"

if [ -d "$PDK_DIR" ]; then
    ok "PDK directory" "$PDK_DIR"
else
    fail "PDK directory" "NOT FOUND at $PDK_DIR (PDK_ROOT=${PDK_ROOT:-unset}, PDK=${PDK:-unset})"
fi

for sub in \
    "libs.tech/ngspice/models" \
    "libs.tech/xschem" \
    "libs.tech/klayout/tech" \
    "libs.tech/magic" \
    "libs.tech/netgen" \
    "libs.tech/openroad" \
    "libs.ref/sg13g2_stdcell" \
    "libs.ref/sg13g2_io" \
    "libs.ref/sg13g2_sram"
do
    if [ -d "$PDK_DIR/$sub" ]; then
        ok "$sub" "present"
    else
        fail "$sub" "MISSING"
    fi
done

# Check OSDI compiled models (critical for IHP PSP103 transistors in ngspice)
OSDI_COUNT=$(find "$PDK_DIR/libs.tech/ngspice" -name "*.osdi" 2>/dev/null | wc -l)
if [ "$OSDI_COUNT" -gt 0 ]; then
    ok "ngspice OSDI models" "$OSDI_COUNT .osdi files found"
else
    fail "ngspice OSDI models" "0 .osdi files found (PSP103 sim will fail without OSDI)"
fi

# Check KLayout DRC & Fill scripts
DRC_COUNT=$(find "$PDK_DIR/libs.tech/klayout" -name "*drc*" -o -name "*fill*" 2>/dev/null | wc -l)
if [ "$DRC_COUNT" -gt 0 ]; then
    ok "KLayout DRC/Fill decks" "$DRC_COUNT matching files found"
else
    fail "KLayout DRC/Fill decks" "MISSING"
fi

# 3. Core EDA Tools
echo ""
echo "--- Analog / Physical / Signoff Tools ---"
check_bin() {
    local name="$1" bin="$2" ver_cmd="$3" req="$4"
    if command -v "$bin" >/dev/null 2>&1; then
        local ver
        ver=$(eval "$ver_cmd" 2>&1 | head -n 1 | tr -d '\r')
        ok "$name" "${ver:-installed ($(command -v "$bin"))}"
    else
        if [ "$req" = "REQ" ]; then
            fail "$name" "NOT FOUND ($bin)"
        else
            warn "$name" "optional/alternative not found ($bin)"
        fi
    fi
}

check_bin "xschem"       "xschem"    "xschem --version"             "REQ"
check_bin "ngspice"      "ngspice"   "ngspice -v | grep -m1 ngspice" "REQ"
check_bin "magic"        "magic"     "magic --version"              "REQ"
check_bin "klayout"      "klayout"   "klayout -v"                   "REQ"
check_bin "netgen"       "netgen"    "netgen -batch quit | grep -i netgen" "REQ"
check_bin "xyce"         "Xyce"      "Xyce -v"                      "OPT"

echo ""
echo "--- Digital RTL / Verification / PnR Tools ---"
check_bin "yosys"        "yosys"     "yosys -V"                     "REQ"
check_bin "openroad"     "openroad"  "openroad -version"            "REQ"
check_bin "librelane"    "librelane" "librelane --version"          "OPT"
check_bin "openlane"     "openlane"  "openlane --version"           "OPT"
check_bin "verilator"    "verilator" "verilator --version"          "REQ"
check_bin "iverilog"     "iverilog"  "iverilog -V | head -n 1"      "REQ"
check_bin "gtkwave"      "gtkwave"   "gtkwave --version | head -n 1" "OPT"
check_bin "python3"      "python3"   "python3 --version"            "REQ"

if python3 -c "import cocotb; print(cocotb.__version__)" >/dev/null 2>&1; then
    ok "cocotb (Python)" "$(python3 -c 'import cocotb; print(cocotb.__version__)')"
else
    warn "cocotb (Python)" "not installed (pip install cocotb)"
fi

echo ""
echo "--- 2.4 GHz RF / EM Solvers & Helper Scripts ---"
check_bin "openEMS"      "openEMS"   "openEMS --version"            "OPT"
check_bin "palace"       "palace"    "palace --version"             "OPT"
check_bin "sak-lvs.sh"   "sak-lvs.sh" "echo available"              "OPT"
check_bin "sak-drc.sh"   "sak-drc.sh" "echo available"              "OPT"
check_bin "sak-pex.sh"   "sak-pex.sh" "echo available"              "OPT"
check_bin "git"          "git"       "git --version"                "REQ"
check_bin "make"         "make"      "make --version | head -n 1"   "REQ"

# Check Python openEMS/CSXCAD bindings
if python3 -c "import openEMS, CSXCAD" >/dev/null 2>&1; then
    ok "py-openEMS / CSXCAD" "importable"
else
    warn "py-openEMS / CSXCAD" "not importable in default python3"
fi

# 4. Exact Available IO Pads & SRAMs in Local PDK
echo ""
echo "--- Available sg13g2_io Cells (CDL/LEF) ---"
grep -E "^(MACRO|\.SUBCKT) sg13g2_" \
    "$PDK_DIR/libs.ref/sg13g2_io/lef/"*.lef \
    "$PDK_DIR/libs.ref/sg13g2_io/cdl/"*.cdl 2>/dev/null \
    | awk '{print $2}' | sort -u | tr '\n' ' '; echo ""

echo ""
echo "--- Available sg13g2_sram Macros ---"
ls "$PDK_DIR/libs.ref/sg13g2_sram/lef/" 2>/dev/null || echo "(none found)"

echo ""
echo "--- Repo Root Contents ---"
ls -1

echo ""
echo "============================================================"
echo "  SUMMARY: PASS=$PASS | WARN=$WARN | FAIL=$FAIL"
echo "============================================================"
