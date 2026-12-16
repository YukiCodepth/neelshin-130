# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Inspect LA/LB/LC pin layers of layout/neelshin_ind_2g4.gds and add a clean differential OpenEMS port.

import json
import pya

layout = pya.Layout()
layout.read("layout/neelshin_ind_2g4.gds")
top = layout.top_cell()
dbu = layout.dbu

# Print exact pin shapes on TopMetal2.pin (134/2), TopMetal1.pin (126/2), and IND.pin (27/2)
print("=== PIN SHAPE INSPECTION ===")
for (l, dt, name) in ((134, 2, "TopMetal2.pin"), (126, 2, "TopMetal1.pin"), (27, 2, "IND.pin")):
    li = layout.find_layer(l, dt)
    if li is None:
        continue
    boxes = [s.bbox() for s in top.shapes(li).each() if not s.is_text()]
    for b in boxes:
        print(f"  {name:14s} ({l}/{dt}): ({b.left*dbu:.2f}, {b.bottom*dbu:.2f}) .. ({b.right*dbu:.2f}, {b.top*dbu:.2f}) um")

# Detect which metal drawing layer carries the LA (-22.46, 0) and LB (+22.46, 0) leads
li_txt = layout.find_layer(27, 25)
pin_xy = {}
for s in top.shapes(li_txt).each():
    if s.is_text():
        pin_xy[s.text.string.strip()] = (s.text.x, s.text.y)
assert "LA" in pin_xy and "LB" in pin_xy, f"Missing LA/LB labels: {pin_xy}"

la_x, la_y = pin_xy["LA"]
lb_x, lb_y = pin_xy["LB"]

target_layer = None
la_box = None
lb_box = None
for (l, dt, lname) in ((134, 0, "TopMetal2"), (126, 0, "TopMetal1")):
    li = layout.find_layer(l, dt)
    if li is None:
        continue
    found_la, found_lb = None, None
    probe_la = pya.Box(la_x - 500, la_y - 500, la_x + 500, la_y + 2000)
    probe_lb = pya.Box(lb_x - 500, lb_y - 500, lb_x + 500, lb_y + 2000)
    for s in top.shapes(li).each_overlapping(probe_la):
        if not s.is_text():
            found_la = s.bbox()
    for s in top.shapes(li).each_overlapping(probe_lb):
        if not s.is_text():
            found_lb = s.bbox()
    if found_la is not None and found_lb is not None:
        target_layer = (l, dt, lname)
        la_box, lb_box = found_la, found_lb
        break

if target_layer is None:
    raise RuntimeError("Could not detect metal layer carrying LA and LB leads.")

l_num, l_dt, target_name = target_layer
print(f"[PASS] Detected LA/LB feed layer: {target_name} ({l_num}/{l_dt})")

# Extend LA and LB downward by 12 um (y = -12 .. +1 um) so the differential port clears LC at y = 0
w_half = int(round(4.0 / dbu))  # 8 um feed width -> +/- 4 um around LA/LB centers
y_bot = int(round(-12.0 / dbu))
y_port_top = int(round(-4.0 / dbu))
y_ovl = int(round(1.0 / dbu))

li_metal = layout.layer(l_num, l_dt)
la_stub = pya.Box(la_x - w_half, y_bot, la_x + w_half, y_ovl)
lb_stub = pya.Box(lb_x - w_half, y_bot, lb_x + w_half, y_ovl)
top.shapes(li_metal).insert(la_stub)
top.shapes(li_metal).insert(lb_stub)

# Differential port 201/0 flush between inner edges of LA and LB stubs, 4 um clear of LC
port_box = pya.Box(la_stub.right, y_bot, lb_stub.left, y_port_top)
assert port_box.width() > 0 and port_box.height() > 0
li_port = layout.layer(201, 0)
top.shapes(li_port).insert(port_box)

em_gds = "verification/em/neelshin_ind_2g4_em.gds"
layout.write(em_gds)

meta = {
    "target_layername": target_name,
    "port_box_um": [port_box.left*dbu, port_box.bottom*dbu, port_box.right*dbu, port_box.top*dbu],
}
with open("verification/em/port_meta.json", "w") as jf:
    json.dump(meta, jf, indent=2)

print(f"[PASS] Wrote {em_gds} | target={target_name} | port_201={meta['port_box_um']} um (clear of LC)")
