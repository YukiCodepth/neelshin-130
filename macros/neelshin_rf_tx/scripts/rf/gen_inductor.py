# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Generate DRC-clean 2.4 GHz center-tapped octagonal TopMetal2 inductor (IHP inductor3 PCell).

import os
import xml.etree.ElementTree as ET
import pya

pdk_root = os.environ.get("PDK_ROOT", "/foss/pdks")
pdk = os.environ.get("PDK", "ihp-sg13g2")
klayout_tech = os.path.join(pdk_root, pdk, "libs.tech", "klayout")

# Locate technology-bound SG13_dev library (register via autorun.lym if batch mode skipped it)
lib = pya.Library.library_by_name("SG13_dev", "sg13g2")
if lib is None or not list(lib.layout().pcell_names()):
    autorun_lym = os.path.join(klayout_tech, "tech", "pymacros", "autorun.lym")
    tree = ET.parse(autorun_lym)
    exec(compile(tree.getroot().find("text").text, autorun_lym, "exec"),
         {"__name__": "__main__", "__file__": autorun_lym})
    lib = pya.Library.library_by_name("SG13_dev", "sg13g2")

if lib is None or "inductor3" not in list(lib.layout().pcell_names()):
    names = list(lib.layout().pcell_names()) if lib else []
    raise RuntimeError(f"SG13_dev(sg13g2) missing inductor3. Found: {names}")

pcell_decl = lib.layout().pcell_declaration("inductor3")
print("[PASS] Loaded SG13_dev(sg13g2) :: inductor3")
param_defaults = {}
for p in pcell_decl.get_parameters():
    param_defaults[p.name] = p.default
    print(f"  {p.name:12s} = {p.default!r}  ({p.description})")

# 2.44 GHz high-Q target: 3-turn TopMetal2 center-tapped octagon, w=10 um, s=3 um, d=150 um
pcell_args = {}
for k, default in param_defaults.items():
    is_um = isinstance(default, (int, float)) and default > 1e-2
    is_str = isinstance(default, str)
    kl = k.lower()
    if kl == "w":
        pcell_args[k] = "10u" if is_str else (10.0 if is_um else 10e-6)
    elif kl == "s":
        pcell_args[k] = "3u" if is_str else (3.0 if is_um else 3e-6)
    elif kl == "d":
        pcell_args[k] = "150u" if is_str else (150.0 if is_um else 150e-6)
    elif kl in ("turns", "nr_r", "n"):
        pcell_args[k] = 3

layout = pya.Layout()
layout.dbu = 0.001
top = layout.create_cell("neelshin_ind_2g4")
pcell_id = layout.add_pcell_variant(lib, pcell_decl.id(), pcell_args)
top.insert(pya.CellInstArray(pcell_id, pya.Trans(0, 0)))

# Flatten PCell into clean static GDS geometry for OpenEMS & KLayout signoff
top.flatten(True)
bbox = top.dbbox()
print(f"[PASS] neelshin_ind_2g4 footprint = {bbox.width():.2f} um x {bbox.height():.2f} um")
print(f"       bbox = ({bbox.left:.2f}, {bbox.bottom:.2f}) .. ({bbox.right:.2f}, {bbox.top:.2f}) um")

# Report layers & pin labels for exact OpenEMS port placement
print("[INFO] Non-empty GDS layers & pin labels:")
for li in layout.layer_indices():
    info = layout.get_info(li)
    shapes = top.shapes(li)
    if shapes.size() > 0:
        texts = [f"{s.text.string}@({s.text.x*layout.dbu:.2f},{s.text.y*layout.dbu:.2f})"
                 for s in shapes.each() if s.is_text()]
        extra = f" texts={texts}" if texts else ""
        print(f"  layer {info.layer:3d}/{info.datatype:<2d} : {shapes.size():4d} shapes{extra}")

out_gds = "layout/neelshin_ind_2g4.gds"
layout.write(out_gds)
print(f"[PASS] Wrote {out_gds}")
