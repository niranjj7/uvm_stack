// No imports - this file is included inside stack_pkg
class stack_txn extends uvm_sequence_item;
 
  rand logic       push;
  rand logic       pop;
  rand logic [7:0] data_in;
       logic [7:0] data_out;
       logic       full;
       logic       empty;
 
  // Only one operation at a time
  constraint valid_op_c {
    !(push && pop);
    (push || pop);
  }
 
  `uvm_object_utils_begin(stack_txn)
    `uvm_field_int(push,     UVM_ALL_ON)
    `uvm_field_int(pop,      UVM_ALL_ON)
    `uvm_field_int(data_in,  UVM_ALL_ON)
    `uvm_field_int(data_out, UVM_ALL_ON)
    `uvm_field_int(full,     UVM_ALL_ON)
    `uvm_field_int(empty,    UVM_ALL_ON)
  `uvm_object_utils_end
 
  function new(string name = "stack_txn");
    super.new(name);
  endfunction
 
endclass