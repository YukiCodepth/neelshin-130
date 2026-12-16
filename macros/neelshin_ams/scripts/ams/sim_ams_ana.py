import os, re, subprocess, tempfile

PDK_MOD = "/foss/pdks/ihp-sg13g2/libs.tech/ngspice/models"
NETLIST = os.path.abspath("schematic/sp/neelshin_ams_ana_lvs.sp")

def run_ngspice(deck):
    with tempfile.NamedTemporaryFile("w", suffix=".sp", delete=False) as f:
        f.write(deck)
        path = f.name
    try:
        p = subprocess.run(["ngspice", "-b", path], capture_output=True, text=True, timeout=120)
        return p.stdout + "\n" + p.stderr
    finally:
        os.unlink(path)

def libs(corner):
    m = {"TT": ("mos_tt", "hbt_typ", "res_typ", "cap_typ"),
         "SS": ("mos_ss", "hbt_wcs", "res_wcs", "cap_wcs"),
         "FF": ("mos_ff", "hbt_bcs", "res_bcs", "cap_bcs")}[corner]
    return f"""
.lib {PDK_MOD}/cornerMOSlv.lib {m[0]}
.lib {PDK_MOD}/cornerMOShv.lib {m[0]}
.lib {PDK_MOD}/cornerHBT.lib   {m[1]}
.lib {PDK_MOD}/cornerRES.lib   {m[2]}
.lib {PDK_MOD}/cornerCAP.lib   {m[3]}
.include {NETLIST}
"""

print("=== 1. BANDGAP & LDO PVT + LOAD/LINE REGULATION ===")
print(f"{'Corner':<6} {'T(C)':>4} {'VDDA':>5} {'Iload':>6} | {'VREF(V)':>8} {'VREG(V)':>8} {'Ivdda(mA)':>9} {'Status'}")
print("-" * 68)

bg_tt_vals = []
cases = [
    ("TT", -40, 1.8, 15.0),
    ("TT",  27, 1.8,  0.5),
    ("TT",  27, 1.8, 15.0),
    ("TT",  27, 1.5, 15.0),
    ("TT", 125, 1.8, 15.0),
    ("SS", 125, 1.5, 15.0),
    ("FF", -40, 1.8, 15.0),
    ("TT",  27, 1.8,  0.0),  # Shutdown check (EN=0)
]

for corner, temp, vdda, iload in cases:
    en = 0.0 if iload == 0.0 else 1.2
    rload = 1.2 / (iload * 1e-3) if iload > 0 else 1e7
    deck = f"""
{libs(corner)}
.temp {temp}
Vdd   VDD      0 1.2
Vvdda VDDA_1V8 0 {vdda}
Vlen  LDO_EN   0 PWL(0 0 10n 0 20n {en})
Vren  ROSC_EN  0 0
Vsmux SENS_MUX 0 0
Vsain SENS_AIN 0 0.7
Xdut  VDD VDDA_1V8 0 LDO_EN ROSC_EN SENS_MUX SENS_AIN VREG VREF ROSC neelshin_ams_ana
Rload VREG 0 {rload}
Cload VREG 0 100p
.control
set noaskquit
tran 20n 8u uic
meas tran vref_v FIND v(VREF) AT=7.8u
meas tran vreg_v FIND v(VREG) AT=7.8u
meas tran ivdda  FIND i(Vvdda) AT=7.8u
meas tran sudrv  FIND v(Xdut.X_bg.SU_DRV) AT=7.8u
echo "RES vref=$&vref_v vreg=$&vreg_v ivdda=$&ivdda sudrv=$&sudrv"
quit
.endc
.end
"""
    out = run_ngspice(deck)
    m = re.search(r"RES vref=([\deE.+-]+) vreg=([\deE.+-]+) ivdda=([\deE.+-]+) sudrv=([\deE.+-]+)", out)
    if not m:
        print(f"{corner:<6} {temp:>4} {vdda:>5.2f} {iload:>5.1f}m | SIM FAILED")
        print(out[-500:])
        continue
    vref, vreg, ivdda, sudrv = float(m.group(1)), float(m.group(2)), -float(m.group(3)) * 1e3, float(m.group(4))
    if corner == "TT" and vdda == 1.8 and iload == 15.0:
        bg_tt_vals.append(vref)
    if iload == 0.0:
        ok = "PASS (OFF)" if (vreg < 0.05 and ivdda < 0.005) else "FAIL"
        lbl = "OFF"
    else:
        ok = "PASS" if (0.54 <= vref <= 0.66 and 1.10 <= vreg <= 1.28) else "CHECK"
        lbl = f"{iload:4.1f}m"
    print(f"{corner:<6} {temp:>4} {vdda:>5.2f} {lbl:>6} | {vref:8.4f} {vreg:8.4f} {ivdda:9.3f} {ok} (SU_DRV={sudrv:.3f}V)")

if len(bg_tt_vals) == 3:
    tc_ppm = (max(bg_tt_vals) - min(bg_tt_vals)) / (sum(bg_tt_vals)/3.0) / 165.0 * 1e6
    print(f"[BG TT TC] -40..125C spread = {(max(bg_tt_vals)-min(bg_tt_vals))*1e3:.2f} mV ({tc_ppm:.1f} ppm/C)")

print("\n=== 2. LDO TRANSIENT LOAD STEP (0.5mA -> 15mA -> 0.5mA, C_ext=1uF ESR=0.2R) ===")
deck_step = f"""
{libs("TT")}
.temp 27
Vdd   VDD      0 1.2
Vvdda VDDA_1V8 0 1.8
Vlen  LDO_EN   0 1.2
Vren  ROSC_EN  0 0
Vsmux SENS_MUX 0 0
Vsain SENS_AIN 0 0.7
Xdut  VDD VDDA_1V8 0 LDO_EN ROSC_EN SENS_MUX SENS_AIN VREG VREF ROSC neelshin_ams_ana
Iload VREG 0 PULSE(0.5m 15m 5u 50n 50n 5u 20u)
Resr  VREG C_INT 0.2
Cext  C_INT 0 1u IC=1.2
.control
set noaskquit
tran 20n 15u uic
meas tran v_pre  FIND v(VREG) AT=4.9u
meas tran v_min  MIN  v(VREG) FROM=5u TO=10u
meas tran v_mid  FIND v(VREG) AT=9.9u
meas tran v_max  MAX  v(VREG) FROM=10u TO=15u
echo "STEP pre=$&v_pre min=$&v_min mid=$&v_mid max=$&v_max"
quit
.endc
.end
"""
out = run_ngspice(deck_step)
m = re.search(r"STEP pre=([\deE.+-]+) min=([\deE.+-]+) mid=([\deE.+-]+) max=([\deE.+-]+)", out)
if m:
    pre, mn, mid, mx = map(float, m.groups())
    print(f"VREG pre={pre:.4f}V | droop_min={mn:.4f}V ({(mn-pre)*1e3:+.1f}mV) | steady_15mA={mid:.4f}V | over_max={mx:.4f}V ({(mx-pre)*1e3:+.1f}mV)")
else:
    print("LOAD STEP FAILED:", out[-400:])

print("\n=== 3. DUAL-MODE ROSC (TEMP MODE & SENS_AIN MODE) ===")
print(f"{'Mode':<14} {'Param':>8} | {'f_raw(MHz)':>10} {'f_div8(MHz)':>11} {'Cnt(512cyc)':>11}")
print("-" * 62)

rosc_cases = [
    ("TEMP (MUX=0)", 0, -40, 0.7),
    ("TEMP (MUX=0)", 0,  27, 0.7),
    ("TEMP (MUX=0)", 0, 125, 0.7),
    ("EXT  (MUX=1)", 1,  27, 0.50),
    ("EXT  (MUX=1)", 1,  27, 0.75),
    ("EXT  (MUX=1)", 1,  27, 1.00),
]
for label, smux, temp, sain in rosc_cases:
    deck_r = f"""
{libs("TT")}
.temp {temp}
Vdd   VDD      0 1.2
Vvdda VDDA_1V8 0 1.8
Vlen  LDO_EN   0 0
Vren  ROSC_EN  0 PWL(0 0 10n 0 20n 1.2)
Vsmux SENS_MUX 0 {1.2 if smux else 0.0}
Vsain SENS_AIN 0 {sain}
Xdut  VDD VDDA_1V8 0 LDO_EN ROSC_EN SENS_MUX SENS_AIN VREG VREF ROSC neelshin_ams_ana
Cload ROSC 0 20f
.control
set noaskquit
tran 2n 6u uic
meas tran t1 WHEN v(ROSC)=0.6 RISE=15
meas tran t2 WHEN v(ROSC)=0.6 RISE=25
let fraw = 10.0 / (t2 - t1)
echo "ROSC fraw=$&fraw"
quit
.endc
.end
"""
    out = run_ngspice(deck_r)
    m = re.search(r"ROSC fraw=([\deE.+-]+)", out)
    pstr = f"{temp}C" if smux == 0 else f"{sain:.2f}V"
    if m:
        fraw = float(m.group(1)) / 1e6
        fdiv8 = fraw / 8.0
        cnt = fdiv8 / 16.0 * 512.0
        print(f"{label:<14} {pstr:>8} | {fraw:10.3f} {fdiv8:11.3f} {cnt:11.1f}")
    else:
        print(f"{label:<14} {pstr:>8} | NO OSC / TOO SLOW")
