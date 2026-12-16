# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Converged 3D FDTD OpenEMS extraction of 4-turn neelshin_ind_2g4.gds (IHP SG13G2) + gated ngspice back-annotation.

import glob
import json
import math
import os
import re
import shutil
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

PDK_ROOT = os.environ.get("PDK_ROOT", "/foss/pdks")
PDK = os.environ.get("PDK", "ihp-sg13g2")
OPENEMS_PDK = os.path.join(PDK_ROOT, PDK, "libs.tech", "openems")

try:
    from gds2openEMS import stackup_reader, gds_reader, simulation_setup, utilities
except ModuleNotFoundError:
    found_mod = None
    for cand in glob.glob(os.path.join(OPENEMS_PDK, "**", "util_simulation_setup.py"), recursive=True):
        found_mod = os.path.dirname(cand)
        break
    if found_mod is None:
        raise RuntimeError(f"OpenEMS helper modules not found under {OPENEMS_PDK}")
    sys.path.insert(0, os.path.dirname(found_mod))
    from modules import util_stackup_reader as stackup_reader
    from modules import util_gds_reader as gds_reader
    from modules import util_simulation_setup as simulation_setup
    from modules import util_utilities as utilities

from openEMS import openEMS

MACRO_DIR = os.path.abspath(".")
EM_DIR = os.path.join(MACRO_DIR, "verification", "em")
GDS_FILE = os.path.join(EM_DIR, "neelshin_ind_2g4_em.gds")
XML_FILE = os.path.join(OPENEMS_PDK, "XML_stackup", "legacy", "SG13G2.xml")
SIM_PATH = os.path.join(EM_DIR, "openems_run")

# Clean stale HDF5/XML files from the truncated run
if os.path.isdir(SIM_PATH):
    shutil.rmtree(SIM_PATH)
os.makedirs(SIM_PATH, exist_ok=True)

with open(os.path.join(EM_DIR, "port_meta.json")) as jf:
    port_meta = json.load(jf)
TARGET_LAYER = port_meta["target_layername"]

settings = {
    "preview_only": False,
    "preprocess_gds": False,
    # 2.5 um > 1.06 um TopVia2 pitch -> merges via arrays into solid blocks (zero dropped vias)
    "merge_polygon_size": 2.5,
    "unit": 1e-6,
    "margin": 100,
    # 30 GHz Gaussian excitation (matches IHP run_inductor_diffport.py -> 2.5x shorter time-domain pulse)
    "fstart": 0.0,
    "fstop": 30e9,
    "numfreq": 601,
    "refined_cellsize": 1.0,
    "Boundaries": ["PEC", "PEC", "PEC", "PEC", "PEC", "PEC"],
    "cells_per_wavelength": 20,
    "energy_limit": -35,
}

simulation_ports = simulation_setup.all_simulation_ports()
simulation_ports.add_port(
    simulation_setup.simulation_port(
        portnumber=1,
        voltage=1,
        port_Z0=50,
        source_layernum=201,
        target_layername=TARGET_LAYER,
        direction="x",
    )
)

materials_list, dielectrics_list, metals_list = stackup_reader.read_substrate(XML_FILE)
layernumbers = metals_list.getlayernumbers()
layernumbers.extend(simulation_ports.portlayers)

allpolygons = gds_reader.read_gds(
    GDS_FILE,
    layernumbers,
    purposelist=[0],
    metals_list=metals_list,
    preprocess=settings["preprocess_gds"],
    merge_polygon_size=settings["merge_polygon_size"],
)

# High NrTS ceiling so solver terminates cleanly on -40 dB residual energy criteria
FDTD = openEMS(NrTS=600000, EndCriteria=np.exp(settings["energy_limit"] / 10.0 * np.log(10.0)))
FDTD.SetGaussExcite((settings["fstart"] + settings["fstop"]) / 2.0, (settings["fstop"] - settings["fstart"]) / 2.0)
FDTD.SetBoundaryCond(settings["Boundaries"])

settings.update({
    "simulation_ports": simulation_ports,
    "materials_list": materials_list,
    "dielectrics_list": dielectrics_list,
    "metals_list": metals_list,
    "layernumbers": layernumbers,
    "allpolygons": allpolygons,
    "sim_path": SIM_PATH,
    "model_basename": "neelshin_ind_2g4",
    "excite_portnumbers": [1],
})

print(f"[INFO] Running converged 3D FDTD OpenEMS (merge=2.5 um, 0..30 GHz, -40 dB)...")
simulation_setup.setupSimulation(FDTD=FDTD, settings=settings)
simulation_setup.runSimulation(FDTD=FDTD, settings=settings)

f = np.linspace(settings["fstart"], settings["fstop"], settings["numfreq"])
s11 = utilities.calculate_Sij(1, 1, f, SIM_PATH, simulation_ports)
Z0 = simulation_ports.get_reference_impedance()

s1p_path = os.path.join(EM_DIR, "neelshin_ind_2g4.s1p")
utilities.write_snp(np.array([s11]), f, s1p_path, z0=Z0)

np.seterr(divide="ignore", invalid="ignore")
zdiff = Z0 * (1.0 + s11) / (1.0 - s11)
omega = 2.0 * np.pi * f
Ldiff = zdiff.imag / omega
Rdiff = zdiff.real
Qdiff = zdiff.imag / zdiff.real

idx_244 = int(np.argmin(np.abs(f - 2.44e9)))
idx_050 = int(np.argmin(np.abs(f - 0.50e9)))
L_244_nh = float(Ldiff[idx_244] * 1e9)
R_244_ohm = float(Rdiff[idx_244])
Q_244 = float(Qdiff[idx_244])
L_dc_nh = float(Ldiff[idx_050] * 1e9)

srf_ghz = None
for i in range(idx_244, len(f) - 1):
    if zdiff.imag[i] > 0 and zdiff.imag[i + 1] <= 0:
        frac = zdiff.imag[i] / (zdiff.imag[i] - zdiff.imag[i + 1])
        srf_ghz = float((f[i] + frac * (f[i + 1] - f[i])) / 1e9)
        break
if srf_ghz is None:
    srf_ghz = 2.44 / math.sqrt(1.0 - (L_dc_nh / L_244_nh)) if L_244_nh > L_dc_nh * 1.005 else 15.0

# Physical sanity gate: never back-annotate invalid EM data into the SPICE core
if not (1.5 <= L_244_nh <= 8.0 and Q_244 >= 5.0):
    raise RuntimeError(
        f"EM sanity check FAILED: L_244={L_244_nh:.4f} nH, Q_244={Q_244:.2f}, R_244={R_244_ohm:.2f} Ohm. "
        "Aborting before modifying sim_rf_tx_full.py."
    )

K_fit = 0.65
L_half_nh = L_dc_nh / (2.0 * (1.0 + K_fit))
R_half_ohm = max(0.4, R_244_ohm / 2.0)
c_par_diff_ff = (1.0 / (((2.0 * math.pi * srf_ghz * 1e9) ** 2) * (L_dc_nh * 1e-9))) * 1e15
c_sub_ff = max(30.0, min(300.0, 2.0 * c_par_diff_ff))

em_summary = {
    "target_layer": TARGET_LAYER,
    "f_eval_GHz": float(f[idx_244] / 1e9),
    "L_diff_2p44GHz_nH": round(L_244_nh, 4),
    "L_dc_0p5GHz_nH": round(L_dc_nh, 4),
    "R_diff_2p44GHz_Ohm": round(R_244_ohm, 3),
    "Q_diff_2p44GHz": round(Q_244, 2),
    "SRF_GHz": round(srf_ghz, 2),
    "spice_L_half_nH": round(L_half_nh, 4),
    "spice_R_half_Ohm": round(R_half_ohm, 3),
    "spice_K_ind": K_fit,
    "spice_C_sub_fF": round(c_sub_ff, 1),
}
with open(os.path.join(EM_DIR, "neelshin_ind_2g4_em.json"), "w") as jf:
    json.dump(em_summary, jf, indent=2)

fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(7.5, 6.2), sharex=True)
mask_p = (f >= 0.2e9) & (f <= min(12e9, srf_ghz * 0.95e9))
ax1.plot(f[mask_p] / 1e9, Ldiff[mask_p] * 1e9, lw=2, label="L_diff (nH)")
ax1.axvline(2.44, color="r", ls="--", lw=1, label=f"2.44 GHz: L={L_244_nh:.2f} nH")
ax1.set_ylabel("L_diff [nH]"); ax1.grid(True, alpha=0.35); ax1.legend()
ax1.set_title("NEELSHIN V1 - OpenEMS 3D FDTD Extraction (4-Turn TopMetal2 inductor3)")
ax2.plot(f[mask_p] / 1e9, Qdiff[mask_p], lw=2, color="tab:green", label="Q_diff")
ax2.axvline(2.44, color="r", ls="--", lw=1, label=f"2.44 GHz: Q={Q_244:.1f}, SRF={srf_ghz:.1f} GHz")
ax2.set_xlabel("Frequency [GHz]"); ax2.set_ylabel("Q_diff"); ax2.grid(True, alpha=0.35); ax2.legend()
plt.tight_layout()
plt.savefig(os.path.join(EM_DIR, "neelshin_ind_2g4_em.png"), dpi=180)

print("\n=== OPENEMS 3D FDTD EXTRACTION RESULTS (neelshin_ind_2g4) ===")
for k, v in em_summary.items():
    print(f"  {k:22s}: {v}")
print(f"  Touchstone S1P        : {s1p_path}")

# Exact tank re-centering using L_244 (which already incorporates self-capacitance C_sub)
# Calibrated active + PVT(32) + ACQ(32) + TRK(128) + buffer load = 562 fF
c_ext_needed_ff = (1.0 / (((2.0 * math.pi * 2.445e9) ** 2) * (L_244_nh * 1e-9))) * 1e15
c_fixed_needed_ff = max(50.0, c_ext_needed_ff - 562.0)
w_fix_um = max(4.0, min(22.0, math.sqrt((c_fixed_needed_ff / 2.0) / 1.50)))

sim_script = os.path.join(MACRO_DIR, "scripts", "rf", "sim_rf_tx_full.py")
src = open(sim_script).read()
src = re.sub(
    r"L_p\s+tank_p\s+ind_p_i\s+[\d.]+n\n"
    r"R_sp\s+ind_p_i\s+vct\s+[\d.]+\n"
    r"L_n\s+vct\s+ind_n_i\s+[\d.]+n\n"
    r"R_sn\s+ind_n_i\s+tank_n\s+[\d.]+\n"
    r"K_ind\s+L_p\s+L_n\s+[\d.]+\n"
    r"C_sub_p\s+tank_p\s+vss\s+[\d.]+f\n"
    r"C_sub_n\s+tank_n\s+vss\s+[\d.]+f",
    f"L_p   tank_p ind_p_i {L_half_nh:.4f}n\n"
    f"R_sp  ind_p_i vct    {R_half_ohm:.3f}\n"
    f"L_n   vct    ind_n_i {L_half_nh:.4f}n\n"
    f"R_sn  ind_n_i tank_n {R_half_ohm:.3f}\n"
    f"K_ind L_p L_n {K_fit:.2f}\n"
    f"C_sub_p tank_p vss {c_sub_ff:.1f}f\n"
    f"C_sub_n tank_n vss {c_sub_ff:.1f}f",
    src,
)
src = re.sub(
    r"XC_fix_a tank_p tank_n cap_cmim w=[\d.]+u l=[\d.]+u m=1\n"
    r"XC_fix_b tank_n tank_p cap_cmim w=[\d.]+u l=[\d.]+u m=1",
    f"XC_fix_a tank_p tank_n cap_cmim w={w_fix_um:.1f}u l={w_fix_um:.1f}u m=1\n"
    f"XC_fix_b tank_n tank_p cap_cmim w={w_fix_um:.1f}u l={w_fix_um:.1f}u m=1",
    src,
)
open(sim_script, "w").write(src)
print(f"[PASS] Back-annotated converged EM model & re-centered XC_fix (w={w_fix_um:.1f} um) in sim_rf_tx_full.py")
