###############################################################################
# Created by write_sdc
###############################################################################
current_design neelshin_ams_dig
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name clk_div4 -period 1.5000 [get_ports {clk_div4_i}]
set_clock_transition 0.0800 [get_clocks {clk_div4}]
set_clock_uncertainty 0.0500 clk_div4
set_propagated_clock [get_clocks {clk_div4}]
create_clock -name clk_ref -period 62.5000 [get_ports {clk_ref_i}]
set_clock_transition 0.0800 [get_clocks {clk_ref}]
set_clock_uncertainty 0.0500 clk_ref
set_propagated_clock [get_clocks {clk_ref}]
create_clock -name rosc_raw -period 20.0000 [get_ports {rosc_raw_i}]
set_clock_transition 0.0800 [get_clocks {rosc_raw}]
set_clock_uncertainty 0.0500 rosc_raw
set_propagated_clock [get_clocks {rosc_raw}]
set_clock_groups -name group1 -asynchronous \
 -group [get_clocks {clk_div4}]\
 -group [get_clocks {clk_ref}]\
 -group [get_clocks {rosc_raw}]
set_input_delay 2.0000 -clock [get_clocks {rosc_raw}] -add_delay [get_ports {ams_rosc_en_i}]
set_input_delay 5.0000 -clock [get_clocks {clk_ref}] -add_delay [get_ports {ams_tdc_en_i}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[0]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[1]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[2]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[3]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[4]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[5]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[6]}]
set_output_delay 0.3500 -clock [get_clocks {clk_div4}] -add_delay [get_ports {dco_cnt_gray_o[7]}]
set_output_delay 2.0000 -clock [get_clocks {rosc_raw}] -add_delay [get_ports {rosc_clk_o}]
set_output_delay 5.0000 -clock [get_clocks {clk_ref}] -add_delay [get_ports {tdc_code_o[0]}]
set_output_delay 5.0000 -clock [get_clocks {clk_ref}] -add_delay [get_ports {tdc_code_o[1]}]
set_output_delay 5.0000 -clock [get_clocks {clk_ref}] -add_delay [get_ports {tdc_code_o[2]}]
set_output_delay 5.0000 -clock [get_clocks {clk_ref}] -add_delay [get_ports {tdc_code_o[3]}]
set_output_delay 5.0000 -clock [get_clocks {clk_ref}] -add_delay [get_ports {tdc_code_o[4]}]
set_disable_timing -from {A} -to {X} [get_cells {u_tdc_gate}]
set_false_path\
    -from [get_ports {rst_n_i}]
###############################################################################
# Environment
###############################################################################
set_load -pin_load 0.0200 [get_ports {rosc_clk_o}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[7]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[6]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[5]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[4]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[3]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[2]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[1]}]
set_load -pin_load 0.0200 [get_ports {dco_cnt_gray_o[0]}]
set_load -pin_load 0.0200 [get_ports {tdc_code_o[4]}]
set_load -pin_load 0.0200 [get_ports {tdc_code_o[3]}]
set_load -pin_load 0.0200 [get_ports {tdc_code_o[2]}]
set_load -pin_load 0.0200 [get_ports {tdc_code_o[1]}]
set_load -pin_load 0.0200 [get_ports {tdc_code_o[0]}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {ams_rosc_en_i}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {ams_tdc_en_i}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {clk_div4_i}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {clk_ref_i}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {rosc_raw_i}]
set_driving_cell -lib_cell sg13g2_buf_4 -pin {X} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {rst_n_i}]
###############################################################################
# Design Rules
###############################################################################
set_max_fanout 8.0000 [current_design]
