`include "uvm_macros.svh"
import uvm_pkg::*;
 
interface stack_if(input logic clk);
  logic reset, push, pop;
  logic [7:0] data_in, data_out;
  logic full, empty;
endinterface
 