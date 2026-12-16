import pya

ly = pya.Layout()
ly.read(gds_tm2)
top = ly.top_cell()
dbu = ly.dbu

li = ly.find_layer(134, 0)
if li is None or li < 0:
    li = ly.layer(134, 0)

ly.flatten(top.cell_index(), -1, True)
reg = pya.Region(top.begin_shapes_rec(li))
# Enforce >= 2.5 um clearance to all existing TopMetal2 (> 2.0 um TM2.b rule)
reg.size(int(round(2.5 / dbu)))
# Keep logo metal completely off neelshin_rf_tx_top (852.48..1245.60, 453.60..1236.96) + halo
reg.insert(pya.Box(
    int(round(840.0 / dbu)), int(round(440.0 / dbu)),
    int(round(1260.0 / dbu)), int(round(1250.0 / dbu))
))
reg.merge()
top.clear(li)
top.shapes(li).insert(reg)
ly.write(gds_tm2)
print(f"[PASS] Bloated TM2 (+2.5 um) + added i_rf_tx keepout in {gds_tm2}")
