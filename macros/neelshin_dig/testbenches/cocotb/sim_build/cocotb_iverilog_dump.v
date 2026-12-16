module cocotb_iverilog_dump();
initial begin
    string dumpfile_path;    if ($value$plusargs("dumpfile_path=%s", dumpfile_path)) begin
        $dumpfile(dumpfile_path);
    end else begin
        $dumpfile("/foss/designs/neelshin-130/macros/neelshin_dig/testbenches/cocotb/sim_build/neelshin_dig_top.fst");
    end
    $dumpvars(0, neelshin_dig_top);
end
endmodule
