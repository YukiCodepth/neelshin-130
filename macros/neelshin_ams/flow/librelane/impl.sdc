create_clock [get_ports clk_div4_i] -name clk_div4 -period 1.50
create_clock [get_ports clk_ref_i]  -name clk_ref  -period 62.50
create_clock [get_ports rosc_raw_i] -name rosc_raw -period 20.00

set_clock_groups -asynchronous \
    -group [get_clocks clk_div4] \
    -group [get_clocks clk_ref] \
    -group [get_clocks rosc_raw]

# Prevent CTS/STA from treating TDC delay-line taps as clk_div4 clock branches
set_disable_timing -from A -to X [get_cells u_tdc_gate]
set_false_path -from [get_ports rst_n_i]

set_input_delay  5.00 -clock [get_clocks clk_ref]  [get_ports ams_tdc_en_i]
set_output_delay 5.00 -clock [get_clocks clk_ref]  [get_ports {tdc_code_o[*]}]
set_output_delay 0.35 -clock [get_clocks clk_div4] [get_ports {dco_cnt_gray_o[*]}]
set_input_delay  2.00 -clock [get_clocks rosc_raw] [get_ports ams_rosc_en_i]
set_output_delay 2.00 -clock [get_clocks rosc_raw] [get_ports rosc_clk_o]

set_driving_cell -lib_cell sg13g2_buf_4 -pin X [all_inputs]
set_load 0.02 [all_outputs]
set_clock_uncertainty 0.05 [all_clocks]
set_clock_transition  0.08 [all_clocks]
set_max_fanout 8 [current_design]
