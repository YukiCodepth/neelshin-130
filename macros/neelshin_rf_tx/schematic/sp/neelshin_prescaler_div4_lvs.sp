* NEELSHIN V1 - LVS Reference Netlist for neelshin_prescaler_div4 (IHP SG13G2)
.SUBCKT neelshin_tspc_div2_2x clk out vdd vss
M_p1 p1_m q    vdd  vdd sg13_lv_pmos w=3.2u l=0.13u
M_p2 x    clk  p1_m vdd sg13_lv_pmos w=3.2u l=0.13u
M_n1 x    q    vss  vss sg13_lv_nmos w=1.6u l=0.13u
M_p3 y    clk  vdd  vdd sg13_lv_pmos w=3.2u l=0.13u
M_n2 y    clk  n2_m vss sg13_lv_nmos w=2.4u l=0.13u
M_n3 n2_m x    vss  vss sg13_lv_nmos w=2.4u l=0.13u
M_p4 q    y    vdd  vdd sg13_lv_pmos w=3.2u l=0.13u
M_n4 q    clk  n3_m vss sg13_lv_nmos w=2.4u l=0.13u
M_n5 n3_m y    vss  vss sg13_lv_nmos w=2.4u l=0.13u
M_bp out  q    vdd  vdd sg13_lv_pmos w=4.8u l=0.13u
M_bn out  q    vss  vss sg13_lv_nmos w=2.4u l=0.13u
.ENDS neelshin_tspc_div2_2x

.SUBCKT neelshin_tspc_div2 clk out vdd vss
M_p1 p1_m q    vdd  vdd sg13_lv_pmos w=1.6u l=0.13u
M_p2 x    clk  p1_m vdd sg13_lv_pmos w=1.6u l=0.13u
M_n1 x    q    vss  vss sg13_lv_nmos w=0.8u l=0.13u
M_p3 y    clk  vdd  vdd sg13_lv_pmos w=1.6u l=0.13u
M_n2 y    clk  n2_m vss sg13_lv_nmos w=1.2u l=0.13u
M_n3 n2_m x    vss  vss sg13_lv_nmos w=1.2u l=0.13u
M_p4 q    y    vdd  vdd sg13_lv_pmos w=1.6u l=0.13u
M_n4 q    clk  n3_m vss sg13_lv_nmos w=1.2u l=0.13u
M_n5 n3_m y    vss  vss sg13_lv_nmos w=1.2u l=0.13u
M_bp out  q    vdd  vdd sg13_lv_pmos w=2.4u l=0.13u
M_bn out  q    vss  vss sg13_lv_nmos w=1.2u l=0.13u
.ENDS neelshin_tspc_div2

.SUBCKT neelshin_prescaler_div4 CLK_IN CLK_DIV4 VDD_DCO VSS
X_DIV2A CLK_IN   clk_div2 VDD_DCO VSS neelshin_tspc_div2_2x
X_DIV2B clk_div2 CLK_DIV4 VDD_DCO VSS neelshin_tspc_div2
.ENDS neelshin_prescaler_div4
