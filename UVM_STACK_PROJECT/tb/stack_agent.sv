// No imports - this file is included inside stack_pkg
class stack_agent extends uvm_agent;

  stack_driver               drv;
  stack_monitor              mon;
  uvm_sequencer #(stack_txn) seqr;

  `uvm_component_utils(stack_agent)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv  = stack_driver::type_id::create("drv",  this);
    mon  = stack_monitor::type_id::create("mon",  this);
    seqr = uvm_sequencer #(stack_txn)::type_id::create("seqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction

endclass