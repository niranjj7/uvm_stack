module top;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import stack_pkg::*;

  bit clk;
  always #5 clk = ~clk;

  stack_if sif(clk);

  stack_dut dut(
    .clk     (clk),
    .reset   (sif.reset),
    .push    (sif.push),
    .pop     (sif.pop),
    .data_in (sif.data_in),
    .data_out(sif.data_out),
    .full    (sif.full),
    .empty   (sif.empty)
  );

  initial begin
    sif.reset   = 1;
    sif.push    = 0;
    sif.pop     = 0;
    sif.data_in = 0;
    #20;
    sif.reset = 0;
  end

  initial begin
    uvm_config_db #(virtual stack_if)::set(null, "*", "vif", sif);
    run_test("stack_test");
  end

endmodule