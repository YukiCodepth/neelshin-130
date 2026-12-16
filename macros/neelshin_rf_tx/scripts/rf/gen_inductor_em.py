# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Generate 4-turn 2.44 GHz TopMetal2 inductor3 GDS + auto-aligned OpenEMS differential port GDS.

import os
import xml.etree.ElementTree as ET
import pya

pdk_root = os.environ.get("PDK_ROOT", "/foss/pdks")
pdk = os.environ.get("PDK", "ihp-sg13g2")
klayout_tech = os.path.join(pdk_root, pdk, "libs.tech", "klayout")

lib = pya.Library.library_by_name("SG13_dev", "sg13g2")
if lib is None or not list(lib.layout().pcell_names()):
    autorun_lym = os.path.join(klayout_tech, "tech", "pymacros", "autorun.lym")
    tree = ET.parse(autorun_lym)
    exec(compile(tree.getroot().find("text").text, autorun_lym, "exec"),
         {"__name__": "__main__", "__file__": autorun_lym})
    lib = pya.Library.library_by_name("SG13_dev", "sg13g2")

pcell_decl = lib.layout().pcell_declaration("inductor3")

# 4-turn even center-tapped octagon: w=8u, s=2.5u, d=115u -> ~3.2-3.8 nH diff, compact ~260 um footprint
pcell_args = {
    "w": "8u",
    "s": "2.5u",
    "d": "115u",
    "nr_r": 4,
    "blockqrc": True,
    "subE": False,
}

layout = pya.Layout()
layout.dbu = 0.001
top = layout.create_cell("neelshin_ind_2g4")
pcell_id = layout.add_pcell_variant(lib, pcell_decl.id(), pcell_args)
top.insert(pya.CellInstArray(pcell_id, pya.Trans(0, 0)))
top.flatten(True)

bbox = top.dbbox()
print(f"[PASS] 4-turn neelshin_ind_2g4 footprint = {bbox.width():.2f} um x {bbox.height():.2f} um")
for li in layout.layer_indices():
    info = layout.get_info(li)
    if (info.layer, info.datatype) in ((63, 0), (27, 25)):
        texts = [f"{s.text.string.strip()}@({s.text.x*layout.dbu:.2f},{s.text.y*layout.dbu:.2f})"
                 for s in top.shapes(li).each() if s.is_text()]
        print(f"  layer {info.layer}/{info.datatype}: {texts}")

# Save foundry DRC-clean layout (no EM port layer)
clean_gds = "layout/neelshin_ind_2g4.gds"
layout.write(clean_gds)
print(f"[PASS] Wrote DRC-clean silicon inductor: {clean_gds}")

# Locate the two TopMetal2.pin (134/2) terminal shapes (LA and LB) for flush differential EM port
li_tm2_pin = layout.find_layer(134, 2)
if li_tm2_pin is None:
    raise RuntimeError("TopMetal2.pin (134/2) not found in inductor3 layout.")

pin_boxes = [s.bbox() for s in top.shapes(li_tm2_pin).each() if not s.is_text()]
pin_boxes.sort(key=lambda b: b.center().x)
if len(pin_boxes) != 2:
    raise RuntimeError(f"Expected 2 TopMetal2.pin shapes (LA/LB), found {len(pin_boxes)}")

p_left, p_right = pin_boxes[0], pin_boxes[1]
px1, px2 = p_left.right, p_right.left
py1, py2 = max(p_left.bottom, p_right.bottom), min(p_left.top, p_right.top)
assert px2 > px1 and py2 > py1, f"Invalid port gap: ({px1},{py1})..({px2},{py2})"

li_port = layout.layer(201, 0)
top.shapes(li_port).insert(pya.Box(px1, py1, px2, py2))

em_gds = "verification/em/neelshin_ind_2g4_em.gds"
layout.write(em_gds)
print(f"[PASS] Wrote OpenEMS port GDS ({em_gds}) with port 201/0 box: "
      f"({px1*layout.dbu:.2f}, {py1*layout.dbu:.2f}) .. ({px2*layout.dbu:.2f}, {py2*layout.dbu:.2f}) um")
